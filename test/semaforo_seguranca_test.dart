import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';
import 'package:plataforma_fitness/dominio/semaforo_seguranca.dart';
import 'package:plataforma_fitness/interface/desafio/pecas_desafio.dart';
import 'package:plataforma_fitness/interface/desafio/tela_semaforo.dart';
import 'package:plataforma_fitness/interface/tema.dart';

final modulo = trilhaInicial[3];
final desafio = modulo.desafio! as DesafioSemaforo;

/// Uma luz ainda acesa que não é a certa.
Sinal luzErrada(PartidaSemaforo p) => Sinal.values.firstWhere(
  (s) => s != p.situacao.sinal && !p.apagadas.contains(s),
);

void main() {
  group('conteúdo do módulo 4', () {
    test('lições, quiz e jogo se referem uns aos outros', () {
      expect(modulo.numero, 4);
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

    test('cada fase tem as três luzes, e toda lição aparece no jogo', () {
      final todas = [for (final f in desafio.fases) ...f.situacoes];
      expect(todas.map((s) => s.texto).toSet(), hasLength(todas.length));
      expect(
        todas.map((s) => s.licaoId).toSet(),
        modulo.licoes.map((l) => l.id).toSet(),
      );
      for (final fase in desafio.fases) {
        expect(
          fase.situacoes.map((s) => s.sinal).toSet(),
          Sinal.values.toSet(),
        );
        expect(
          fase.situacoes.length,
          greaterThan(fase.situacoesPorPartida),
          reason: 'sobra situação para a próxima partida ser diferente',
        );
      }
    });

    test('a dica não diz qual é a luz certa', () {
      final resposta = RegExp(
        r'\b(pare|parar|ajuste|ajustar|siga|seguir)\b',
        caseSensitive: false,
      );
      for (final fase in desafio.fases) {
        for (final situacao in fase.situacoes) {
          expect(situacao.dica, isNot(matches(resposta)));
        }
      }
    });

    test('dor no peito com sinais de infarto leva ao 192 em toda a trilha', () {
      String textoDa(int modulo, String licao) => [
        for (final p in trilhaInicial[modulo].buscarLicao(licao)!.paginas)
          p.texto,
      ].join(' ');
      expect(textoDa(2, 'm3-dor'), contains('ligue 192'));
      expect(textoDa(3, 'm4-sinais'), contains('Ligue 192'));
    });
  });

  group('partida', () {
    test('a luz certa explica o cuidado e libera a próxima', () {
      final p = PartidaSemaforo(desafio, sorteio: Random(1));
      expect(p.avancar, throwsStateError);
      expect(p.escolher(p.situacao.sinal), isTrue);
      expect((p.respondida, p.respondidas, p.erros), (true, 1, 0));
      expect(p.feedbackDoErro, isNull);
      final anterior = p.situacao;
      p.avancar();
      expect(p.situacao, isNot(anterior));
      expect(p.respondida, isFalse);
    });

    test('a luz errada apaga, diz para que serve e não entrega a certa', () {
      final p = PartidaSemaforo(desafio, sorteio: Random(1));
      final certa = p.situacao.sinal;
      final errada = luzErrada(p);

      expect(p.escolher(errada), isFalse);
      expect(p.apagadas, {errada});
      expect(p.feedbackDoErro, endsWith(p.situacao.dica));
      expect(p.feedbackDoErro, contains(errada.quando.substring(1)));
      expect(p.feedbackDoErro, isNot(contains(certa.quando.substring(1))));
      expect(p.licoesParaRevisar, {p.situacao.licaoId});

      // Escolher de novo a luz apagada não conta outro erro.
      p.escolher(errada);
      expect(p.erros, 1);

      expect(p.escolher(certa), isTrue);
      expect(p.feedbackDoErro, isNull);
      p.avancar();
      expect(p.apagadas, isEmpty);
    });

    test('toda partida mostra as três luzes em cada fase, até o fim', () {
      final ordens = <String>{};
      for (var semente = 0; semente < 20; semente++) {
        final p = PartidaSemaforo(desafio, sorteio: Random(semente));
        final porFase = <int, List<SituacaoSeguranca>>{};
        while (true) {
          porFase.putIfAbsent(p.indiceFase, () => []).add(p.situacao);
          p.escolher(p.situacao.sinal);
          if (p.ultimaSituacao) break;
          p.avancar();
        }
        expect(p.concluida, isTrue);
        expect(p.respondidas, p.total);
        expect(p.avancar, throwsStateError);
        expect(porFase, hasLength(desafio.fases.length));
        for (final (i, fase) in desafio.fases.indexed) {
          final vistas = porFase[i]!;
          expect(vistas.toSet(), hasLength(fase.situacoesPorPartida));
          expect(vistas.map((s) => s.sinal).toSet(), Sinal.values.toSet());
        }
        ordens.add(porFase[0]!.map((s) => s.sinal.index).join());
      }
      expect(ordens.length, greaterThan(5), reason: 'a ordem das luzes varia');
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
          home: TelaSemaforo(
            modulo: modulo,
            desafio: desafio,
            sorteio: Random(5),
            aoConcluir: (e) async => erros.add(e),
          ),
        ),
      );
      return erros;
    }

    Future<void> acender(WidgetTester tester, Sinal sinal) async {
      final luz = find.byKey(ValueKey(sinal));
      await tester.ensureVisible(luz);
      await tester.pumpAndSettle();
      await tester.tap(luz);
      await tester.pumpAndSettle();
    }

    testWidgets('partida inteira em celular pequeno, com um erro', (
      tester,
    ) async {
      final erros = await abrir(tester, const Size(360, 640));
      // A tela usa a mesma sequência de sorteio: repete para saber as luzes.
      final espelho = PartidaSemaforo(desafio, sorteio: Random(5));

      final licaoDoErro = modulo.buscarLicao(espelho.situacao.licaoId)!;
      await acender(tester, luzErrada(espelho));
      expect(find.text('Ainda não'), findsOneWidget);
      expect(find.text('Próxima situação'), findsNothing);

      while (true) {
        final situacao = espelho.situacao;
        expect(find.text(situacao.texto), findsOneWidget);
        await acender(tester, situacao.sinal);
        expect(find.text('Isso! ${situacao.sinal.rotulo}'), findsOneWidget);
        expect(find.text(situacao.explicacao), findsOneWidget);
        expect(
          tester.getRect(find.byKey(ValueKey(situacao.sinal))).bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(AvisoDesafio)).top),
          reason: 'o aviso não cobre a luz que acendeu',
        );
        espelho.escolher(situacao.sinal);
        if (espelho.ultimaSituacao) break;
        await tester.tap(find.text('Próxima situação'));
        await tester.pumpAndSettle();
        espelho.avancar();
      }
      await tester.tap(find.text('Ver resultado'));
      await tester.pumpAndSettle();
      expect(find.text('Desafio concluído!'), findsOneWidget);
      expect(
        find.text('Você avaliou 12 situações com 1 tentativa errada.'),
        findsOneWidget,
      );
      expect(find.text(licaoDoErro.titulo), findsOneWidget);
      expect(erros, [1]);
    });

    testWidgets('o leitor de tela sabe o que cada luz é e como ela está', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      await abrir(tester, const Size(420, 900));
      final espelho = PartidaSemaforo(desafio, sorteio: Random(5));
      final certa = espelho.situacao.sinal;
      final errada = luzErrada(espelho);
      String luz(Sinal s) => '${s.rotulo}. ${s.quando}';

      for (final sinal in Sinal.values) {
        expect(find.bySemanticsLabel(luz(sinal)), findsOneWidget);
      }
      await acender(tester, errada);
      expect(
        find.bySemanticsLabel('${luz(errada)}. Já tentada'),
        findsOneWidget,
      );
      await acender(tester, certa);
      expect(find.bySemanticsLabel('${luz(certa)}. Luz certa'), findsOneWidget);
      semantica.dispose();
    });

    testWidgets('dá para jogar só com o teclado', (tester) async {
      await abrir(tester, const Size(420, 900));
      final situacao = PartidaSemaforo(desafio, sorteio: Random(5)).situacao;
      // O primeiro Tab para no botão de fechar; os seguintes, nas luzes.
      for (var i = 0; i < 2 + situacao.sinal.index; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Isso! ${situacao.sinal.rotulo}'), findsOneWidget);
    });

    testWidgets('cabe em celular pequeno com letra grande', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester, const Size(320, 568));
      final espelho = PartidaSemaforo(desafio, sorteio: Random(5));
      await acender(tester, luzErrada(espelho));
      await acender(tester, espelho.situacao.sinal);
      expect(find.textContaining('Isso!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
