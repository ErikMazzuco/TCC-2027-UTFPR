import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/conquista.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';
import 'package:plataforma_fitness/dominio/privacidade.dart';
import 'package:plataforma_fitness/dominio/progresso.dart';

/// Estrutura real da versão 2 do banco (antes de lições, quiz, onboarding e LGPD).
const _versao2 = '''
CREATE TABLE "usuarios" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "nome" TEXT NOT NULL, "email" TEXT NOT NULL UNIQUE, "hash_senha" BLOB NOT NULL, "sal_senha" BLOB NOT NULL, "esquema_senha" TEXT NOT NULL, "criado_em" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), "foto" BLOB NULL);
CREATE TABLE "sessoes" ("id" INTEGER NOT NULL CHECK(id = 1), "usuario_id" INTEGER NOT NULL REFERENCES usuarios (id) ON DELETE CASCADE, PRIMARY KEY ("id"));
CREATE TABLE "redes_sociais" ("usuario_id" INTEGER NOT NULL REFERENCES usuarios (id) ON DELETE CASCADE, "rede" TEXT NOT NULL, "link" TEXT NOT NULL, PRIMARY KEY ("usuario_id", "rede"));
CREATE TABLE "conquistas_obtidas" ("usuario_id" INTEGER NOT NULL REFERENCES usuarios (id) ON DELETE CASCADE, "conquista" TEXT NOT NULL, "obtida_em" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), PRIMARY KEY ("usuario_id", "conquista"));
INSERT INTO usuarios (nome, email, hash_senha, sal_senha, esquema_senha) VALUES ('Ana', 'ana@email.com', x'01', x'02', 'pbkdf2');
INSERT INTO sessoes VALUES (1, 1);
PRAGMA user_version = 2;
''';

/// Estrutura real da versão 4 do banco (antes de onboarding e colunas LGPD).
const _versao4 =
    '''
$_versao2
CREATE TABLE "licoes_concluidas" ("usuario_id" INTEGER NOT NULL REFERENCES usuarios (id) ON DELETE CASCADE, "licao" TEXT NOT NULL, "concluida_em" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), PRIMARY KEY ("usuario_id", "licao"));
CREATE TABLE "resultados_quiz" ("usuario_id" INTEGER NOT NULL REFERENCES usuarios (id) ON DELETE CASCADE, "quiz" TEXT NOT NULL, "melhor_acertos" INTEGER NOT NULL, "total_perguntas" INTEGER NOT NULL, "tentativas" INTEGER NOT NULL, "aprovado" INTEGER NOT NULL, "atualizado_em" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), PRIMARY KEY ("usuario_id", "quiz"));
INSERT INTO licoes_concluidas (usuario_id, licao) VALUES (1, 'm1-atividade-fisica');
PRAGMA user_version = 4;
''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final modulo = trilhaInicial.first;
  final [primeira, segunda, terceira, ...] = modulo.licoes;

  test('as lições são liberadas uma a uma', () {
    expect(modulo.situacao(primeira, {}), SituacaoLicao.atual);
    expect(modulo.situacao(segunda, {}), SituacaoLicao.bloqueada);

    final concluidas = {primeira.id};
    expect(modulo.situacao(primeira, concluidas), SituacaoLicao.concluida);
    expect(modulo.situacao(segunda, concluidas), SituacaoLicao.atual);
    expect(modulo.situacao(terceira, concluidas), SituacaoLicao.bloqueada);

    final todas = {for (final licao in modulo.licoes) licao.id};
    expect(modulo.licaoAtual(todas), isNull);
    expect(modulo.situacaoQuiz(concluidas, null), SituacaoLicao.bloqueada);
    expect(modulo.situacaoQuiz(todas, null), SituacaoLicao.atual);
  });

  test('toda lição e pergunta têm identificador único, pedagógico e fonte', () {
    final licoes = [for (final m in trilhaInicial) ...m.licoes];
    expect({for (final licao in licoes) licao.id}, hasLength(licoes.length));
    for (final licao in licoes) {
      expect(licao.paginas, isNotEmpty, reason: licao.id);
      expect(licao.fonte, isNotEmpty, reason: licao.id);
      expect(licao.objetivo, isNotNull, reason: licao.id);
      expect(licao.pontoChave, isNotNull, reason: licao.id);
    }

    for (final m in trilhaInicial) {
      final quiz = m.quiz;
      if (quiz == null) continue;
      expect(quiz.perguntas, isNotEmpty, reason: quiz.id);
      expect(quiz.minimoAcertos, lessThanOrEqualTo(quiz.totalPerguntas));
      expect({
        for (final p in quiz.perguntas) p.id,
      }, hasLength(quiz.perguntas.length));
      for (final p in quiz.perguntas) {
        expect(p.alternativas.length, greaterThanOrEqualTo(2), reason: p.id);
        expect(
          p.indiceCorreta,
          inInclusiveRange(0, p.alternativas.length - 1),
          reason: p.id,
        );
        expect(p.explicacao, isNotEmpty, reason: p.id);
        expect(p.fonte, isNotEmpty, reason: p.id);
        expect(m.buscarLicao(p.licaoRelacionadaId), isNotNull, reason: p.id);
      }
    }
  });

  test('o progresso é de cada conta e não se repete', () async {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    final contas = ContasRepositorio(banco);
    final progresso = ProgressoRepositorio(banco);
    final ana = await contas.criar(
      nome: 'Ana',
      email: 'ana@email.com',
      senha: 'senha-a1',
    );
    final bia = await contas.criar(
      nome: 'Bia',
      email: 'bia@email.com',
      senha: 'senha-b2',
    );

    await progresso.concluir(ana.id, primeira);
    await progresso.concluir(ana.id, primeira);

    expect(await progresso.concluidas(ana.id), {primeira.id});
    expect(await progresso.concluidas(bia.id), isEmpty);
  });

  test(
    'registrar quiz não duplica linhas e preserva melhor marca e aprovação',
    () async {
      final banco = Banco(NativeDatabase.memory());
      addTearDown(banco.close);
      final contas = ContasRepositorio(banco);
      final progresso = ProgressoRepositorio(banco);
      final quiz = modulo.quiz!;

      final ana = await contas.criar(
        nome: 'Ana',
        email: 'ana@email.com',
        senha: 'senha-a1',
      );

      final tentativa1 = await progresso.registrarQuiz(
        ana.id,
        quiz: quiz,
        acertos: 3,
      );
      expect(tentativa1.aprovado, isFalse);
      expect(tentativa1.melhorAcertos, 3);
      expect(tentativa1.tentativas, 1);

      final tentativa2 = await progresso.registrarQuiz(
        ana.id,
        quiz: quiz,
        acertos: 5,
      );
      expect(tentativa2.aprovado, isTrue);
      expect(tentativa2.melhorAcertos, 5);
      expect(tentativa2.gabaritou, isTrue);
      expect(tentativa2.tentativas, 2);

      // Refazer com nota menor não regressa a melhor marca nem perde aprovação.
      final tentativa3 = await progresso.registrarQuiz(
        ana.id,
        quiz: quiz,
        acertos: 2,
      );
      expect(tentativa3.aprovado, isTrue);
      expect(tentativa3.melhorAcertos, 5);
      expect(tentativa3.tentativas, 3);

      // Garante ausência de registros duplicados no banco (TCC, Seção 3.2.6).
      expect(await banco.select(banco.resultadosQuiz).get(), hasLength(1));
    },
  );

  test('resumo de progresso evolui níveis conforme marcos reais', () async {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    final contas = ContasRepositorio(banco);
    final progresso = ProgressoRepositorio(banco);
    final ana = await contas.criar(
      nome: 'Ana',
      email: 'ana@email.com',
      senha: 'senha-a1',
    );

    final inicial = ResumoProgresso.calcular(
      trilha: trilhaInicial,
      licoesConcluidas: const {},
      resultadosQuiz: const {},
      conquistas: const {},
    );
    expect(inicial.nivel, NivelAprendizagem.iniciante);
    expect(inicial.pontos, 0);

    final todasLicoes = {for (final l in modulo.licoes) l.id};
    final aposLicoes = ResumoProgresso.calcular(
      trilha: trilhaInicial,
      licoesConcluidas: todasLicoes,
      resultadosQuiz: const {},
      conquistas: {Conquista.pontoDePartida: DateTime.now()},
    );
    expect(aposLicoes.nivel, NivelAprendizagem.consciente);
    expect(aposLicoes.pontos, 100);

    final resultadoQuiz = await progresso.registrarQuiz(
      ana.id,
      quiz: modulo.quiz!,
      acertos: 5,
    );
    final completo = ResumoProgresso.calcular(
      trilha: trilhaInicial,
      licoesConcluidas: todasLicoes,
      resultadosQuiz: {modulo.quiz!.id: resultadoQuiz},
      conquistas: {for (final c in Conquista.values) c: DateTime.now()},
    );
    expect(completo.nivel, NivelAprendizagem.baseConsolidada);
    expect(completo.pontos, 170);
    // O módulo 2 trouxe os níveis 5 e 6.
    expect(completo.pontosFaltantesProximoNivel, 60);
    // O troféu aposentado não conta.
    expect(completo.trofeusConquistados, Conquista.visiveis.length);
    expect(completo.totalTrofeus, 16);
    // Aprovado no quiz do 1, o próximo passo já é o módulo 2.
    expect(completo.proximoPasso, 'Próxima lição: Três tipos de músculo');
  });

  test('atualizar da versão 2 mantém a conta e aceita progresso', () async {
    final banco = Banco(
      NativeDatabase.memory(setup: (bruto) => bruto.execute(_versao2)),
    );
    addTearDown(banco.close);

    final contas = ContasRepositorio(banco);
    final progresso = ProgressoRepositorio(banco);
    final ana = (await contas.contaAtual())!;
    await progresso.concluir(ana.id, primeira);
    final concluidas = await progresso.concluidas(ana.id);

    expect(ana.nome, 'Ana');
    expect(concluidas, {primeira.id});
    // Contas legadas já pulam o onboarding e podem registrar consentimento LGPD.
    expect(await contas.onboardingConcluido(), isTrue);
    expect(ana.consentimentoLgpdEm, isNull);
    final atualizada = await contas.registrarConsentimento(ana.id);
    expect(atualizada.consentimentoLgpdEm, isNotNull);
    expect(atualizada.versaoPrivacidade, versaoAvisoPrivacidade);
  });

  test('atualizar da versão 4 mantém lições e aceita quiz e LGPD', () async {
    final pasta = Directory.systemTemp.createTempSync('fittrilha');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = File('${pasta.path}/teste_v4.sqlite');

    final migrado = Banco(
      NativeDatabase(arquivo, setup: (bruto) => bruto.execute(_versao4)),
    );
    final contas = ContasRepositorio(migrado);
    final progresso = ProgressoRepositorio(migrado);
    final ana = (await contas.contaAtual())!;
    expect(await progresso.concluidas(ana.id), {primeira.id});
    final res = await progresso.registrarQuiz(
      ana.id,
      quiz: modulo.quiz!,
      acertos: 4,
    );
    expect(res.aprovado, isTrue);
    await migrado.close();
  });

  test('o próximo passo não repete o título do cartão', () {
    final modulo = trilhaInicial.first;
    final textos = [
      for (final feitas in [0, 2, modulo.licoes.length])
        ResumoProgresso.calcular(
          trilha: trilhaInicial,
          licoesConcluidas: {
            for (final licao in modulo.licoes.take(feitas)) licao.id,
          },
          resultadosQuiz: const {},
          conquistas: const {},
        ).proximoPasso,
    ];

    expect(textos.last, 'Fazer o desafio "Ligue os pares"');
    for (final texto in textos) {
      expect(texto, isNot(startsWith('Próximo passo')));
    }
  });
}
