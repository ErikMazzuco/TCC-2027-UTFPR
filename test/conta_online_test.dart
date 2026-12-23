import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/conquistas_repositorio.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/sincronizacao_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/conquista.dart';
import 'package:plataforma_fitness/dominio/conta.dart';
import 'package:plataforma_fitness/dominio/nuvem.dart';
import 'package:plataforma_fitness/dominio/painel.dart';
import 'package:plataforma_fitness/dominio/progresso.dart';
import 'package:plataforma_fitness/dominio/quiz.dart';
import 'package:plataforma_fitness/dominio/rede_social.dart';

import 'nuvem_falsa.dart';

/// Um aparelho: banco próprio, ligado ao mesmo servidor falso.
class Aparelho {
  Aparelho(ServidorFalso servidor) : nuvem = servidor.aparelho() {
    banco = Banco(NativeDatabase.memory());
    contas = ContasRepositorio(banco, nuvem: nuvem);
    progresso = ProgressoRepositorio(banco);
    conquistas = ConquistasRepositorio(banco);
    // Sem espera: os testes chamam sincronizar() quando querem.
    sincronizacao = SincronizacaoRepositorio(
      banco,
      nuvem,
      esperaAposMudanca: const Duration(days: 1),
    );
  }

  final NuvemFalsa nuvem;
  late final Banco banco;
  late final ContasRepositorio contas;
  late final ProgressoRepositorio progresso;
  late final ConquistasRepositorio conquistas;
  late final SincronizacaoRepositorio sincronizacao;

  Future<void> fechar() async {
    sincronizacao.dispose();
    await banco.close();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final modulo = trilhaInicial.first;
  final quiz = modulo.quiz!;
  late ServidorFalso servidor;
  late Aparelho celular;
  late Aparelho computador;

  setUp(() {
    servidor = ServidorFalso();
    celular = Aparelho(servidor);
    computador = Aparelho(servidor);
  });
  tearDown(() async {
    await celular.fechar();
    await computador.fechar();
  });

  Future<Conta> criarAna(Aparelho aparelho) => aparelho.contas.criar(
    nome: 'Ana Lima',
    email: 'ana@email.com',
    senha: 'senha-a1',
  );

  Matcher falhaCom(Pattern mensagem) => throwsA(
    isA<ErroConta>().having((e) => e.mensagem, 'mensagem', contains(mensagem)),
  );

  group('criar conta', () {
    test(
      'cria na nuvem e no aparelho, e o perfil sobe ao sincronizar',
      () async {
        final ana = await criarAna(celular);
        expect(ana.online, isTrue);

        await celular.sincronizacao.sincronizar();

        expect(
          celular.sincronizacao.estado.value,
          EstadoSincronizacao.sincronizada,
        );
        final perfil = servidor.perfis[ana.idNuvem]!;
        expect(perfil.nome, 'Ana Lima');
        expect(perfil.consentimentoLgpdEm, isNotNull);
      },
    );

    test('sem internet não cria nada', () async {
      celular.nuvem.online = false;
      await expectLater(criarAna(celular), falhaCom('internet'));
      expect(await celular.contas.contaAtual(), isNull);
    });

    test('e-mail já usado online é recusado', () async {
      await criarAna(computador);
      await expectLater(criarAna(celular), falhaCom('Já existe uma conta'));
    });
  });

  group('entrar', () {
    test('em outro aparelho traz perfil e progresso', () async {
      final ana = await criarAna(celular);
      await celular.contas.atualizarPerfil(
        ana.id,
        nome: 'Ana Lima',
        email: ana.email,
        foto: null,
        redes: {RedeSocial.strava: 'https://strava.com/ana'},
      );
      await celular.progresso.concluir(ana.id, modulo.licoes.first);
      await celular.conquistas.conceder(ana.id, Conquista.pontoDePartida);
      await celular.progresso.registrarQuiz(ana.id, quiz: quiz, acertos: 4);
      await celular.sincronizacao.sincronizar();

      final noComputador = await computador.contas.entrar(
        email: 'ana@email.com',
        senha: 'senha-a1',
      );
      expect(noComputador.nome, 'Ana Lima');
      expect(noComputador.redes, {RedeSocial.strava: 'https://strava.com/ana'});
      expect(noComputador.consentimentoLgpdEm, isNotNull);

      final recebidosAntes = computador.sincronizacao.dadosRecebidos.value;
      await computador.sincronizacao.sincronizar();
      expect(
        computador.sincronizacao.dadosRecebidos.value,
        greaterThan(recebidosAntes),
      );
      expect(await computador.progresso.concluidas(noComputador.id), {
        modulo.licoes.first.id,
      });
      expect(
        (await computador.conquistas.obtidas(noComputador.id)).keys,
        contains(Conquista.pontoDePartida),
      );
      final resultado = (await computador.progresso.resultadosQuiz(
        noComputador.id,
      ))[quiz.id]!;
      expect(resultado.melhorAcertos, 4);
    });

    test('sem internet, entra em conta já usada no aparelho', () async {
      await criarAna(celular);
      await celular.contas.sair();
      celular.nuvem.online = false;

      final ana = await celular.contas.entrar(
        email: 'ana@email.com',
        senha: 'senha-a1',
      );
      expect(ana.nome, 'Ana Lima');
      await expectLater(
        celular.contas.entrar(email: 'ana@email.com', senha: 'errada-1'),
        falhaCom('Senha incorreta'),
      );
    });

    test('sem internet, conta nunca usada no aparelho é recusada', () async {
      await criarAna(computador);
      celular.nuvem.online = false;
      await expectLater(
        celular.contas.entrar(email: 'ana@email.com', senha: 'senha-a1'),
        falhaCom('Sem internet'),
      );
    });

    test('senha errada online é recusada', () async {
      await criarAna(computador);
      await expectLater(
        celular.contas.entrar(email: 'ana@email.com', senha: 'errada-1'),
        falhaCom('E-mail ou senha incorretos'),
      );
    });

    test('conta criada antes da conta online vai para a nuvem com o '
        'progresso', () async {
      // Mesmo banco, primeiro sem nuvem (app antigo) e depois com ela.
      final antiga = ContasRepositorio(celular.banco);
      final ana = await antiga.criar(
        nome: 'Ana Lima',
        email: 'ana@email.com',
        senha: 'senha-a1',
      );
      expect(ana.online, isFalse);
      await celular.progresso.concluir(ana.id, modulo.licoes.first);
      await antiga.sair();

      final migrada = await celular.contas.entrar(
        email: 'ana@email.com',
        senha: 'senha-a1',
      );
      expect(migrada.id, ana.id);
      expect(migrada.online, isTrue);

      await celular.sincronizacao.sincronizar();
      expect(servidor.perfis[migrada.idNuvem]?.nome, 'Ana Lima');
      expect(servidor.progresso[migrada.idNuvem]?.licoes.keys, [
        modulo.licoes.first.id,
      ]);
    });

    test(
      'o e-mail de conta online não pode ser trocado por enquanto',
      () async {
        final ana = await criarAna(celular);
        await expectLater(
          celular.contas.atualizarPerfil(
            ana.id,
            nome: ana.nome,
            email: 'outro@email.com',
            foto: null,
            redes: const {},
          ),
          falhaCom('não pode ser trocado'),
        );
      },
    );
  });

  group('sincronizar', () {
    test('sem internet nada se perde e sobe quando a conexão volta', () async {
      final ana = await criarAna(celular);
      celular.nuvem.online = false;
      await celular.progresso.concluir(ana.id, modulo.licoes.first);

      await celular.sincronizacao.sincronizar();
      expect(
        celular.sincronizacao.estado.value,
        EstadoSincronizacao.semInternet,
      );
      expect(await celular.progresso.concluidas(ana.id), hasLength(1));

      celular.nuvem.online = true;
      await celular.sincronizacao.sincronizar();
      expect(servidor.progresso[ana.idNuvem]?.licoes, hasLength(1));
    });

    test(
      'dois aparelhos: o progresso se soma e o quiz fica com o melhor',
      () async {
        final noCelular = await criarAna(celular);
        // O aceite do Aviso de Privacidade chega ao outro aparelho no perfil.
        await celular.sincronizacao.sincronizar();
        final noComputador = await computador.contas.entrar(
          email: 'ana@email.com',
          senha: 'senha-a1',
        );
        final [primeira, segunda, ...] = modulo.licoes;

        await celular.progresso.concluir(noCelular.id, primeira);
        await celular.progresso.registrarQuiz(
          noCelular.id,
          quiz: quiz,
          acertos: 5,
        );
        await computador.progresso.concluir(noComputador.id, segunda);
        await computador.progresso.registrarQuiz(
          noComputador.id,
          quiz: quiz,
          acertos: 2,
        );

        await celular.sincronizacao.sincronizar();
        await computador.sincronizacao.sincronizar();
        await celular.sincronizacao.sincronizar();

        for (final (aparelho, conta) in [
          (celular, noCelular),
          (computador, noComputador),
        ]) {
          expect(await aparelho.progresso.concluidas(conta.id), {
            primeira.id,
            segunda.id,
          });
          final r = (await aparelho.progresso.resultadosQuiz(
            conta.id,
          ))[quiz.id]!;
          expect(r.melhorAcertos, 5);
          expect(r.aprovado, isTrue);
        }
      },
    );

    test('no perfil vale a edição mais recente', () async {
      await criarAna(celular);
      await celular.sincronizacao.sincronizar();
      final noComputador = await computador.contas.entrar(
        email: 'ana@email.com',
        senha: 'senha-a1',
      );
      // O banco guarda datas em segundos: espera para a edição ser mais nova.
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await computador.contas.atualizarPerfil(
        noComputador.id,
        nome: 'Ana L. Souza',
        email: noComputador.email,
        foto: null,
        redes: const {},
      );
      await computador.sincronizacao.sincronizar();

      await celular.sincronizacao.sincronizar();
      expect((await celular.contas.contaAtual())?.nome, 'Ana L. Souza');
    });

    test('sessão online de outra pessoa pede para entrar de novo', () async {
      await criarAna(celular);
      celular.nuvem.usuarioConectado = null;
      await celular.sincronizacao.sincronizar();
      expect(
        celular.sincronizacao.estado.value,
        EstadoSincronizacao.entrarDeNovo,
      );
    });
  });

  group('excluir conta (LGPD)', () {
    test('apaga na nuvem e no aparelho', () async {
      final ana = await criarAna(celular);
      await celular.progresso.concluir(ana.id, modulo.licoes.first);
      await celular.sincronizacao.sincronizar();

      await celular.contas.excluirConta(ana.id);

      expect(servidor.contaExiste(ana.idNuvem!), isFalse);
      expect(servidor.perfis, isEmpty);
      expect(servidor.progresso, isEmpty);
      expect(await celular.contas.contaAtual(), isNull);
    });

    test('sem internet não apaga nada, para não sobrar cópia online', () async {
      final ana = await criarAna(celular);
      celular.nuvem.online = false;

      await expectLater(
        celular.contas.excluirConta(ana.id),
        falhaCom('internet'),
      );
      expect(await celular.contas.contaAtual(), isNotNull);
      expect(servidor.contaExiste(ana.idNuvem!), isTrue);
    });
  });

  group('painel do administrador', () {
    test('aluno comum não vê a opção e o servidor recusa os dados', () async {
      await criarAna(celular);
      expect(celular.contas.administrador, isFalse);
      await expectLater(
        celular.contas.alunosDoPainel(),
        falhaCom('restrito ao administrador'),
      );
    });

    test(
      'admin vê os alunos (sem as contas de admin) com o progresso',
      () async {
        final ana = await criarAna(celular);
        await celular.progresso.concluir(ana.id, modulo.licoes.first);
        await celular.progresso.registrarQuiz(ana.id, quiz: quiz, acertos: 5);
        await celular.sincronizacao.sincronizar();

        final professor = await computador.contas.criar(
          nome: 'Bruno Professor',
          email: 'bruno@email.com',
          senha: 'senha-b1',
        );
        servidor.admins.add(professor.idNuvem!);
        expect(computador.contas.administrador, isTrue);

        final alunos = await computador.contas.alunosDoPainel();
        expect(alunos.map((a) => a.nome), ['Ana Lima']);

        final resumo = alunos.first.resumo(trilhaInicial);
        expect(resumo.licoesConcluidas, 1);
        expect(resumo.quizzesAprovados, 1);
        expect(
          resumo.pontos,
          ResumoProgresso.pontosPorLicao +
              ResumoProgresso.pontosPorQuizAprovado +
              ResumoProgresso.bonusQuizGabaritado,
        );

        final turma = ResumoTurma.calcular(alunos, trilhaInicial);
        expect(turma.alunos, 1);
        expect(turma.comecaram, 1);
        expect(turma.aprovadosNoQuiz, 1);
        expect(turma.concluiramLicoes, 0);
      },
    );

    test(
      'sem internet o painel avisa em vez de mostrar dados velhos',
      () async {
        final professor = await criarAna(computador);
        servidor.admins.add(professor.idNuvem!);
        computador.nuvem.online = false;
        await expectLater(
          computador.contas.alunosDoPainel(),
          falhaCom('precisa de internet'),
        );
      },
    );

    test('busca por nome ou e-mail e última atividade', () {
      final aluno = AlunoPainel(
        idNuvem: 'x',
        nome: 'Ana Lima',
        email: 'ana@email.com',
        criadoEm: DateTime(2026, 12, 1),
        ultimoAcesso: DateTime(2026, 12, 3),
        progresso: ProgressoNuvem(licoes: {'l1': DateTime(2026, 12, 5)}),
      );
      expect(aluno.combina('lima'), isTrue);
      expect(aluno.combina('ANA@'), isTrue);
      expect(aluno.combina('  '), isTrue);
      expect(aluno.combina('bruno'), isFalse);
      expect(aluno.ultimaAtividade, DateTime(2026, 12, 5));
    });
  });

  group('regras de junção', () {
    final cedo = DateTime(2026, 12, 1);
    final tarde = DateTime(2026, 12, 2);
    ResultadoQuiz resultado(int acertos, int tentativas, {bool ok = false}) =>
        ResultadoQuiz(
          quizId: 'q',
          melhorAcertos: acertos,
          totalPerguntas: 5,
          tentativas: tentativas,
          aprovado: ok,
          atualizadoEm: tarde,
        );

    test('lição e troféu ficam com a primeira data; quiz nunca regride', () {
      final a = ProgressoNuvem(
        licoes: {'l1': tarde},
        conquistas: {Conquista.pontoDePartida: cedo},
        quizzes: {'q': resultado(5, 1, ok: true)},
      );
      final b = ProgressoNuvem(
        licoes: {'l1': cedo, 'l2': tarde},
        quizzes: {'q': resultado(2, 3)},
      );

      final junto = a.juntar(b);
      expect(junto.licoes, {'l1': cedo, 'l2': tarde});
      expect(junto.conquistas, {Conquista.pontoDePartida: cedo});
      expect(junto.quizzes['q']!.melhorAcertos, 5);
      expect(junto.quizzes['q']!.tentativas, 3);
      expect(junto.quizzes['q']!.aprovado, isTrue);
      expect(b.juntar(a).licoes, junto.licoes, reason: 'a ordem não importa');
    });

    test('a diferença é só o que falta do outro lado', () {
      final local = ProgressoNuvem(licoes: {'l1': cedo, 'l2': tarde});
      final remoto = ProgressoNuvem(licoes: {'l1': cedo});
      expect(local.diferencaPara(remoto).licoes, {'l2': tarde});
      expect(remoto.diferencaPara(local).vazio, isTrue);
    });
  });
}
