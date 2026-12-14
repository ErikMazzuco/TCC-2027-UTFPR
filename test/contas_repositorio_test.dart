import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/conquistas_repositorio.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/conquista.dart';
import 'package:plataforma_fitness/dominio/conta.dart';
import 'package:plataforma_fitness/dominio/privacidade.dart';
import 'package:plataforma_fitness/dominio/rede_social.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Banco banco;
  late ContasRepositorio contas;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    contas = ContasRepositorio(banco);
  });
  tearDown(() => banco.close());

  Future<Conta> criarAna() => contas.criar(
    nome: ' Ana Lima ',
    email: 'Ana@Email.com ',
    senha: 'senha-a1',
  );

  Matcher falhaCom(String mensagem) =>
      throwsA(isA<ErroConta>().having((e) => e.mensagem, 'mensagem', mensagem));

  test('criar conta conecta a pessoa e registra consentimento LGPD', () async {
    await criarAna();

    final atual = await contas.contaAtual();
    expect(atual?.nome, 'Ana Lima');
    expect(atual?.email, 'ana@email.com');
    expect(atual?.consentimentoLgpdEm, isNotNull);
    expect(atual?.versaoPrivacidade, versaoAvisoPrivacidade);
    expect(await contas.onboardingConcluido(), isTrue);
  });

  test(
    'a senha não é gravada, e senhas iguais geram hashes diferentes',
    () async {
      await criarAna();
      await contas.criar(
        nome: 'Bia',
        email: 'bia@email.com',
        senha: 'senha-a1',
      );

      final [ana, bia] = await banco.select(banco.usuarios).get();
      expect(String.fromCharCodes(ana.hashSenha), isNot(contains('senha-a1')));
      expect(ana.hashSenha, isNot(bia.hashSenha));
    },
  );

  test('não repete e-mail, mesmo com maiúsculas diferentes', () async {
    await criarAna();

    await expectLater(
      contas.criar(nome: 'Outra', email: 'ANA@email.com', senha: 'senha-b2'),
      falhaCom('Já existe uma conta com este e-mail.'),
    );
    expect(await banco.select(banco.usuarios).get(), hasLength(1));
  });

  test('entra com a senha certa e recusa a errada', () async {
    await criarAna();
    await contas.sair();

    await expectLater(
      contas.entrar(email: 'ana@email.com', senha: 'errada'),
      falhaCom('Senha incorreta.'),
    );
    await expectLater(
      contas.entrar(email: 'ninguem@email.com', senha: 'senha-a1'),
      throwsA(
        isA<ErroConta>().having(
          (e) => e.mensagem,
          'mensagem',
          contains('Não há conta com este e-mail'),
        ),
      ),
    );
    expect(await contas.contaAtual(), isNull);

    await contas.entrar(email: 'ANA@email.com', senha: 'senha-a1');
    expect((await contas.contaAtual())?.nome, 'Ana Lima');
  });

  test('trocar de conta substitui a sessão', () async {
    await criarAna();
    await contas.criar(nome: 'Bia', email: 'bia@email.com', senha: 'senha-b2');

    expect((await contas.contaAtual())?.nome, 'Bia');
    expect(await banco.select(banco.sessoes).get(), hasLength(1));
  });

  test('onboarding começa pendente e persiste conclusão', () async {
    expect(await contas.onboardingConcluido(), isFalse);
    await contas.concluirOnboarding();
    expect(await contas.onboardingConcluido(), isTrue);
  });

  test(
    'excluir conta elimina em cascata todos os dados pessoais (LGPD)',
    () async {
      final conquistas = ConquistasRepositorio(banco);
      final progresso = ProgressoRepositorio(banco);
      final modulo = trilhaInicial.first;

      final ana = await criarAna();
      final bia = await contas.criar(
        nome: 'Bia',
        email: 'bia@email.com',
        senha: 'senha-b2',
      );
      await contas.atualizarPerfil(
        ana.id,
        nome: 'Ana Lima',
        email: 'ana@email.com',
        foto: Uint8List.fromList([1, 2, 3]),
        redes: {RedeSocial.github: 'https://github.com/ana'},
      );
      await conquistas.conceder(ana.id, Conquista.pontoDePartida);
      await progresso.concluir(ana.id, modulo.licoes.first);
      await progresso.registrarQuiz(ana.id, quiz: modulo.quiz!, acertos: 4);
      await contas.entrar(email: 'ana@email.com', senha: 'senha-a1');

      await contas.excluirConta(ana.id);

      expect(await contas.contaAtual(), isNull);
      expect(await banco.select(banco.usuarios).get(), hasLength(1));
      expect(await banco.select(banco.sessoes).get(), isEmpty);
      expect(await banco.select(banco.redesSociais).get(), isEmpty);
      expect(await banco.select(banco.conquistasObtidas).get(), isEmpty);
      expect(await banco.select(banco.licoesConcluidas).get(), isEmpty);
      expect(await banco.select(banco.resultadosQuiz).get(), isEmpty);

      // A conta de outra pessoa no mesmo aparelho permanece intacta.
      final entrouBia = await contas.entrar(
        email: bia.email,
        senha: 'senha-b2',
      );
      expect(entrouBia.id, bia.id);
    },
  );

  test(
    'exportação LGPD inclui dados do titular e nunca expõe credenciais',
    () async {
      final conquistas = ConquistasRepositorio(banco);
      final progresso = ProgressoRepositorio(banco);
      final modulo = trilhaInicial.first;

      final ana = await criarAna();
      await progresso.concluir(ana.id, modulo.licoes.first);
      final resQuiz = await progresso.registrarQuiz(
        ana.id,
        quiz: modulo.quiz!,
        acertos: 5,
      );
      await conquistas.conceder(ana.id, Conquista.pontoDePartida);

      final texto = gerarExportacaoDadosLgpd(
        conta: ana,
        licoesConcluidas: await progresso.concluidas(ana.id),
        resultadosQuiz: {resQuiz.quizId: resQuiz},
        conquistas: await conquistas.obtidas(ana.id),
      );
      final mapa = jsonDecode(texto) as Map<String, Object?>;
      expect(mapa['aplicativo'], 'FitTrilha');
      expect(texto, contains('ana@email.com'));
      expect(texto, contains(modulo.licoes.first.id));
      expect(texto, isNot(contains('senha-a1')));
      expect(texto, isNot(contains('hashSenha')));
    },
  );

  test('conta e sessão continuam depois de fechar e reabrir o app', () async {
    final pasta = Directory.systemTemp.createTempSync('fittrilha');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = File('${pasta.path}/teste.sqlite');

    final antes = Banco(NativeDatabase(arquivo));
    await ContasRepositorio(antes)
        .criar(nome: 'Ana', email: 'ana@email.com', senha: 'senha-a1');
    await antes.close();

    final depois = Banco(NativeDatabase(arquivo));
    final atual = await ContasRepositorio(depois).contaAtual();
    await depois.close();
    expect(atual?.nome, 'Ana');
  });
}
