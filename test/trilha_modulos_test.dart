import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/conquista.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';
import 'package:plataforma_fitness/dominio/progresso.dart';
import 'package:plataforma_fitness/dominio/quiz.dart';

ResultadoQuiz resultado(QuizModulo quiz, {required bool aprovado}) =>
    ResultadoQuiz(
      quizId: quiz.id,
      melhorAcertos: aprovado ? quiz.totalPerguntas : 0,
      totalPerguntas: quiz.totalPerguntas,
      tentativas: 1,
      aprovado: aprovado,
      atualizadoEm: DateTime(2026, 12, 17),
    );

void main() {
  final modulo1 = trilhaInicial[0];
  final modulo2 = trilhaInicial[1];

  group('liberação dos módulos (#24)', () {
    test('o módulo 1 começa aberto e o 2 espera o quiz do 1', () {
      expect(trilhaInicial.liberado(modulo1, const {}), isTrue);
      expect(trilhaInicial.liberado(modulo2, const {}), isFalse);
      expect(
        trilhaInicial.liberado(modulo2, {
          modulo1.quiz!.id: resultado(modulo1.quiz!, aprovado: false),
        }),
        isFalse,
        reason: 'responder sem aprovação não abre',
      );
      expect(
        trilhaInicial.liberado(modulo2, {
          modulo1.quiz!.id: resultado(modulo1.quiz!, aprovado: true),
        }),
        isTrue,
      );
      expect(trilhaInicial.anteriorA(modulo2), modulo1);
    });

    test('o módulo da vez passa para o 2 depois da aprovação no 1', () {
      final todasDoModulo1 = {for (final l in modulo1.licoes) l.id};
      expect(trilhaInicial.moduloDaVez(const {}, const {}), modulo1);
      expect(
        trilhaInicial.moduloDaVez(todasDoModulo1, {
          modulo1.quiz!.id: resultado(modulo1.quiz!, aprovado: true),
        }),
        modulo2,
      );
    });
  });

  group('conteúdo do módulo 2', () {
    test('tem lições com fonte, objetivo e síntese, e quiz ligado a elas', () {
      expect(modulo2.disponivel, isTrue);
      expect(modulo2.licoes, isNotEmpty);
      for (final licao in modulo2.licoes) {
        expect(licao.id, startsWith('m2-'));
        expect(licao.fonte, contains('OpenStax'));
        expect(licao.objetivo, isNotNull);
        expect(licao.pontoChave, isNotNull);
        expect(licao.paginas, isNotEmpty);
      }
      final quiz = modulo2.quiz!;
      expect(quiz.minimoAcertos, lessThanOrEqualTo(quiz.totalPerguntas));
      for (final pergunta in quiz.perguntas) {
        expect(modulo2.buscarLicao(pergunta.licaoRelacionadaId), isNotNull);
        expect(pergunta.indiceCorreta, lessThan(pergunta.alternativas.length));
        expect(pergunta.fonte, contains('OpenStax'));
      }
    });

    test('os identificadores não repetem os do módulo 1', () {
      final ids = [
        for (final modulo in trilhaInicial) ...[
          for (final licao in modulo.licoes) licao.id,
          ?modulo.quiz?.id,
        ],
      ];
      expect(ids.toSet().length, ids.length);
    });
  });

  group('fim da trilha', () {
    final tudoFeito = {
      for (final m in trilhaInicial) ...[
        for (final l in m.licoes) l.id,
        ?m.desafio?.id,
      ],
    };
    final aprovados = {
      for (final m in trilhaInicial)
        if (m.quiz case final quiz?) quiz.id: resultado(quiz, aprovado: true),
    };

    test('são quatro módulos completos, abertos um a um (#60)', () {
      expect([for (final m in trilhaInicial) m.numero], [1, 2, 3, 4]);
      for (final modulo in trilhaInicial) {
        expect(modulo.disponivel, isTrue);
        expect(modulo.licoes, isNotEmpty);
        expect(modulo.desafio, isNotNull);
        expect(modulo.quiz, isNotNull);
      }
      final modulo4 = trilhaInicial.last;
      final semOQuiz3 = {...aprovados}..remove(trilhaInicial[2].quiz!.id);
      expect(trilhaInicial.liberado(modulo4, semOQuiz3), isFalse);
      expect(trilhaInicial.liberado(modulo4, aprovados), isTrue);
    });

    test('com tudo feito, a trilha está completa, no último nível', () {
      expect(
        trilhaInicial.moduloDaVez(tudoFeito, aprovados),
        trilhaInicial.last,
      );
      final resumo = ResumoProgresso.calcular(
        trilha: trilhaInicial,
        licoesConcluidas: tudoFeito,
        resultadosQuiz: aprovados,
        conquistas: const {},
      );
      expect(resumo.proximoPasso, startsWith('Trilha completa!'));
      expect(resumo.nivel, NivelAprendizagem.values.last);
      expect(resumo.pontos, 700);
    });

    test('cada módulo traz níveis novos até o fim', () {
      final niveis = <int>[];
      final feitas = <String>{};
      final quizzes = <String, ResultadoQuiz>{};
      for (final modulo in trilhaInicial) {
        feitas.addAll([
          for (final l in modulo.licoes) l.id,
          modulo.desafio!.id,
        ]);
        final quiz = modulo.quiz!;
        // No mínimo para passar, sem o bônus de acertar tudo.
        quizzes[quiz.id] = ResultadoQuiz(
          quizId: quiz.id,
          melhorAcertos: quiz.minimoAcertos,
          totalPerguntas: quiz.totalPerguntas,
          tentativas: 1,
          aprovado: true,
          atualizadoEm: DateTime(2026, 12, 23),
        );
        niveis.add(
          ResumoProgresso.calcular(
            trilha: trilhaInicial,
            licoesConcluidas: feitas,
            resultadosQuiz: quizzes,
            conquistas: const {},
          ).nivel.numero,
        );
      }
      expect(niveis, [4, 6, 7, 8]);
    });

    test('um módulo anunciado aparece, mas não abre nem conta (#58)', () {
      const anunciado = Modulo(
        numero: 5,
        titulo: 'Novo tema',
        objetivo: 'Continuar a trilha com um novo tema.',
        status: StatusModulo.emBreve,
      );
      final trilha = [...trilhaInicial, anunciado];
      expect(trilha.liberado(anunciado, aprovados), isFalse);
      expect(trilha.moduloDaVez(tudoFeito, aprovados), trilhaInicial.last);
    });
  });

  group('troféus em fileiras (#54)', () {
    test('quatro fileiras de quatro, sem o troféu aposentado', () {
      expect(Conquista.visiveis, hasLength(16));
      for (final categoria in CategoriaConquista.values) {
        expect(Conquista.daCategoria(categoria), hasLength(4));
      }
      expect(Conquista.visiveis, isNot(contains(Conquista.naPontaDaLingua)));
      expect(
        [for (final modulo in trilhaInicial) modulo.desafio!.conquista],
        Conquista.daCategoria(CategoriaConquista.jogos),
        reason: 'um troféu por jogo, na ordem da trilha',
      );
    });

    test('cada módulo tem troféu de chegada e de conclusão', () {
      expect(Conquista.chegadaAo(1), Conquista.pontoDePartida);
      expect(Conquista.chegadaAo(2), Conquista.chegadaModulo2);
      expect(Conquista.conclusaoDo(1), Conquista.baseFormada);
      expect(Conquista.conclusaoDo(2), Conquista.moduloConcluido2);
      expect(Conquista.chegadaAo(5), isNull);
    });

    test('quizzes de módulos diferentes liberam os troféus em ordem', () {
      expect(Conquista.porQuizzesRespondidos(0), isEmpty);
      expect(Conquista.porQuizzesRespondidos(1), [Conquista.primeiraResposta]);
      expect(Conquista.porQuizzesRespondidos(2), [
        Conquista.primeiraResposta,
        Conquista.doisQuizzes,
      ]);
      expect(Conquista.porQuizzesRespondidos(4), hasLength(4));
    });
  });
}
