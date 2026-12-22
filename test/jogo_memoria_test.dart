import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/jogo_memoria.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';
import 'package:plataforma_fitness/interface/desafio/tela_jogo_memoria.dart';
import 'package:plataforma_fitness/interface/tema.dart';

final modulo = trilhaInicial[2];
final desafio = modulo.desafio! as DesafioMemoria;

/// Posições das duas cartas do par: conceito e descrição.
(int, int) posicoes(PartidaMemoria p, int par) => (
  p.cartas.indexWhere((c) => c.par == par && c.ehConceito),
  p.cartas.indexWhere((c) => c.par == par && !c.ehConceito),
);

void resolverFase(PartidaMemoria p) {
  for (var par = 0; par < p.fase.pares.length; par++) {
    final (conceito, descricao) = posicoes(p, par);
    p.virar(conceito);
    p.virar(descricao);
  }
}

void main() {
  group('conteúdo do módulo 3', () {
    test('lições, quiz e jogo se referem uns aos outros', () {
      expect(modulo.numero, 3);
      expect(modulo.licoes, hasLength(4));
      for (final licao in modulo.licoes) {
        expect(licao.objetivo, isNotEmpty);
        expect(licao.pontoChave, isNotEmpty);
        expect(licao.fonte, isNotEmpty);
      }
      final quiz = modulo.quiz!;
      expect(quiz.perguntas, hasLength(5));
      for (final pergunta in quiz.perguntas) {
        expect(modulo.buscarLicao(pergunta.licaoRelacionadaId), isNotNull);
        expect(pergunta.indiceCorreta, lessThan(pergunta.alternativas.length));
        for (final (i, a) in pergunta.alternativas.indexed) {
          expect(a.feedback, i == pergunta.indiceCorreta ? isNull : isNotNull);
        }
      }
      // A resposta certa não fica sempre na mesma posição.
      expect(quiz.perguntas.map((p) => p.indiceCorreta).toSet(), hasLength(3));
    });

    test('nenhum texto se repete no jogo, e toda lição aparece', () {
      final pares = [for (final f in desafio.fases) ...f.pares];
      final textos = [
        for (final p in pares) ...[p.conceito, p.descricao],
      ];
      expect(textos.toSet(), hasLength(textos.length));
      expect(
        pares.map((p) => p.licaoId).toSet(),
        modulo.licoes.map((l) => l.id).toSet(),
      );
      expect(desafio.totalPares, pares.length);
    });
  });

  group('partida', () {
    test('par certo fica aberto e explica o conceito', () {
      final p = PartidaMemoria(desafio, sorteio: Random(1));
      final (conceito, descricao) = posicoes(p, 0);
      expect(p.virar(conceito), Virada.abriu);
      expect(p.virar(conceito), Virada.nada);
      expect(p.virar(descricao), Virada.achouPar);
      expect(p.achados, {0});
      expect(p.ultimoPar, p.fase.pares.first);
      expect(p.virar(conceito), Virada.nada);
      expect(p.erros, 0);
    });

    test('par errado espera a pessoa; o próximo toque desvira', () {
      final p = PartidaMemoria(desafio, sorteio: Random(1));
      final (conceito, _) = posicoes(p, 0);
      final (outroConceito, outraDescricao) = posicoes(p, 1);

      p.virar(conceito);
      expect(p.virar(outraDescricao), Virada.naoCombina);
      expect(p.aberta(conceito) && p.aberta(outraDescricao), isTrue);
      expect(p.feedbackDoErro, contains(p.fase.pares.first.conceito));

      // Tocar numa terceira carta desvira as duas e já abre a nova.
      expect(p.virar(outroConceito), Virada.abriu);
      expect(p.aberta(conceito) || p.aberta(outraDescricao), isFalse);
      expect(p.feedbackDoErro, isNull);

      // Dois conceitos juntos: explica a regra do jogo.
      p.virar(conceito);
      expect(p.feedbackDoErro, startsWith('São dois conceitos'));
      // Tocar numa das duas só desvira.
      expect(p.virar(conceito), Virada.desvirou);
      expect(p.aberta(conceito), isFalse);
      expect(p.erros, 2);
    });

    test('só pede revisão de quem erra com cartas que já conhecia', () {
      final p = PartidaMemoria(desafio, sorteio: Random(1));
      final (conceito, _) = posicoes(p, 0);
      final (_, outraDescricao) = posicoes(p, 1);
      p.virar(conceito);
      p.virar(outraDescricao);
      expect(p.licoesParaRevisar, isEmpty, reason: 'carta nova: foi azar');
      p.virar(conceito);
      p.virar(conceito);
      p.virar(outraDescricao);
      expect(p.licoesParaRevisar, {p.fase.pares.first.licaoId});
    });

    test('as fases seguem em ordem até o fim', () {
      final p = PartidaMemoria(desafio, sorteio: Random(4));
      expect(p.avancar, throwsStateError);
      while (true) {
        expect(p.cartas, hasLength(p.fase.pares.length * 2));
        resolverFase(p);
        expect(p.faseConcluida, isTrue);
        if (p.ultimaFase) break;
        p.avancar();
      }
      expect(p.concluida, isTrue);
      expect(p.paresAchados, desafio.totalPares);
      expect(p.erros, 0);
      expect(p.avancar, throwsStateError);
    });
  });

  test('libera com as lições e não bloqueia o quiz', () {
    final licoes = {for (final l in modulo.licoes) l.id};
    expect(modulo.situacaoDesafio({}), SituacaoLicao.bloqueada);
    expect(modulo.situacaoDesafio(licoes), SituacaoLicao.atual);
    expect(modulo.situacaoQuiz(licoes, null), SituacaoLicao.atual);
  });

  group('tela', () {
    Future<List<int>> abrir(WidgetTester tester, Size tela) async {
      tester.view.physicalSize = tela;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final erros = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: criarTema(),
          home: TelaJogoMemoria(
            modulo: modulo,
            desafio: desafio,
            sorteio: Random(5),
            aoConcluir: (e) async => erros.add(e),
          ),
        ),
      );
      return erros;
    }

    Future<void> virar(WidgetTester tester, PartidaMemoria p, int i) async {
      final carta = find.byKey(ValueKey('carta-${p.indiceFase}-$i'));
      await tester.ensureVisible(carta);
      await tester.pumpAndSettle();
      await tester.tap(carta);
      await tester.pumpAndSettle();
      p.virar(i);
    }

    testWidgets('partida inteira em celular pequeno, com um erro', (
      tester,
    ) async {
      final erros = await abrir(tester, const Size(360, 640));
      // A tela usa a mesma sequência de sorteio: repete para saber os pares.
      final espelho = PartidaMemoria(desafio, sorteio: Random(5));

      await virar(tester, espelho, posicoes(espelho, 1).$1);
      await virar(tester, espelho, posicoes(espelho, 2).$2);
      expect(find.text('Não formam par'), findsOneWidget);

      while (true) {
        for (var par = 0; par < espelho.fase.pares.length; par++) {
          final (conceito, descricao) = posicoes(espelho, par);
          await virar(tester, espelho, conceito);
          await virar(tester, espelho, descricao);
          expect(
            find.text('Par certo! ${espelho.fase.pares[par].conceito}'),
            findsOneWidget,
          );
        }
        if (espelho.ultimaFase) break;
        await tester.tap(find.text('Próxima fase'));
        await tester.pumpAndSettle();
        espelho.avancar();
      }
      await tester.tap(find.text('Ver resultado'));
      await tester.pumpAndSettle();
      expect(find.text('Desafio concluído!'), findsOneWidget);
      expect(find.textContaining('errou 1 vez.'), findsOneWidget);
      expect(erros, [1]);
    });

    testWidgets('o leitor de tela não lê a carta fechada', (tester) async {
      final semantica = tester.ensureSemantics();
      await abrir(tester, const Size(420, 900));
      final espelho = PartidaMemoria(desafio, sorteio: Random(5));
      final texto = espelho.cartas.first.texto;
      expect(find.bySemanticsLabel('Carta 1, virada para baixo'), findsOne);
      expect(find.bySemanticsLabel(RegExp(RegExp.escape(texto))), findsNothing);
      await virar(tester, espelho, 0);
      expect(find.bySemanticsLabel('Carta 1: $texto'), findsOne);
      semantica.dispose();
    });

    testWidgets('cabe em celular pequeno com letra grande', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester, const Size(320, 568));
      final espelho = PartidaMemoria(desafio, sorteio: Random(5));
      final (conceito, descricao) = posicoes(espelho, 0);
      await virar(tester, espelho, conceito);
      await virar(tester, espelho, descricao);
      expect(find.textContaining('Par certo!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
