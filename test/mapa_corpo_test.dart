import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/conquista.dart';
import 'package:plataforma_fitness/dominio/desafio.dart';
import 'package:plataforma_fitness/dominio/mapa_corpo.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';
import 'package:plataforma_fitness/dominio/progresso.dart';
import 'package:plataforma_fitness/interface/desafio/desenho_corpo.dart';
import 'package:plataforma_fitness/interface/desafio/tela_mapa_corpo.dart';
import 'package:plataforma_fitness/interface/tema.dart';

final modulo = trilhaInicial[1];
final desafio = modulo.desafio! as DesafioMapa;

Musculo errado(PartidaMapa p) =>
    Musculo.values.firstWhere((m) => m != p.pergunta.musculo);

void main() {
  group('conteúdo', () {
    test('todo músculo tem ficha, lugar próprio e lição que o ensina', () {
      expect(desafio.musculos.keys.toSet(), Musculo.values.toSet());
      final fichas = desafio.musculos.values;
      expect(fichas.map((f) => f.lugar).toSet(), hasLength(fichas.length));
      for (final ficha in fichas) {
        final licao = modulo.buscarLicao(ficha.licaoId);
        expect(licao, isNotNull, reason: ficha.nome);
        final texto = licao!.paginas.map((p) => p.texto).join(' ');
        expect(texto.toLowerCase(), contains(ficha.nome));
      }
    });

    test('a explicação de um músculo não cita outro, para não dar a '
        'resposta', () {
      for (final ficha in desafio.musculos.values) {
        for (final outra in desafio.musculos.values) {
          if (outra == ficha) continue;
          // Palavra inteira: "ereto" não é "reto".
          final nome = RegExp('\\b${outra.nome.split(' ').first}\\b');
          expect(ficha.explicacao.toLowerCase(), isNot(contains(nome)));
        }
      }
    });

    test('cada fase tem perguntas de sobra e um músculo por pergunta', () {
      for (final fase in desafio.fases) {
        expect(fase.perguntas.length, greaterThan(fase.perguntasPorPartida));
        final musculos = fase.perguntas.map((p) => p.musculo).toSet();
        expect(musculos, hasLength(fase.perguntas.length));
      }
    });

    test('fora da primeira fase, a pergunta não diz o nome do músculo', () {
      for (final fase in desafio.fases.skip(1)) {
        for (final pergunta in fase.perguntas) {
          final nome = desafio.musculos[pergunta.musculo]!.nome;
          expect(
            pergunta.enunciado.toLowerCase(),
            isNot(contains(nome.split(' ').first)),
          );
        }
      }
    });

    test('cada desafio da trilha tem identificador e troféu próprios', () {
      final desafios = trilhaInicial.map((m) => m.desafio).nonNulls.toList();
      expect(desafios.map((d) => d.id).toSet(), hasLength(desafios.length));
      expect(
        desafios.map((d) => d.conquista).toSet(),
        hasLength(desafios.length),
      );
      for (final Desafio d in desafios) {
        expect(d.conquista.categoria, CategoriaConquista.jogos);
        expect(d.conquista.secreta, isFalse);
      }
    });
  });

  group('partida', () {
    test('sorteia as perguntas de cada fase, na ordem das fases', () {
      final p = PartidaMapa(desafio, sorteio: Random(1));
      expect(p.total, desafio.totalPerguntas);
      final fases = <int>[];
      while (true) {
        fases.add(p.indiceFase);
        expect(p.tocar(p.pergunta.musculo), isTrue);
        if (p.ultimaPergunta) break;
        p.avancar();
      }
      expect(fases, [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2]);
      expect(p.concluida, isTrue);
      expect(p.erros, 0);
      expect(p.licoesParaRevisar, isEmpty);
      expect(p.avancar, throwsStateError);
    });

    test('o erro explica o músculo tocado; a dica só vem no segundo', () {
      final p = PartidaMapa(desafio, sorteio: Random(2));
      final tocado = desafio.musculos[errado(p)]!;
      expect(p.avancar, throwsStateError);

      expect(p.tocar(errado(p)), isFalse);
      expect(p.feedbackDoErro, contains(tocado.nome));
      expect(p.feedbackDoErro, contains(tocado.explicacao));
      expect(p.dica, isNull);

      p.tocar(errado(p));
      expect(p.dica, contains(p.resposta.lugar.toLowerCase()));
      expect(p.erros, 2);
      expect(p.licoesParaRevisar, {p.resposta.licaoId});

      p.tocar(p.pergunta.musculo);
      expect((p.feedbackDoErro, p.dica), (null, null));
      p.tocar(errado(p));
      expect(p.erros, 2, reason: 'depois do acerto, o toque não conta');
    });
  });

  group('desenho', () {
    test('o meio de cada músculo responde por ele, nos dois lados', () {
      for (final musculo in Musculo.values) {
        for (final vista in musculo.vistas) {
          for (final centro in DesenhoCorpo.centros(musculo)) {
            expect(DesenhoCorpo.musculoEm(centro, vista), musculo);
          }
        }
      }
    });

    test('toque perto vale pelo mais próximo; longe do corpo não conta', () {
      const aoLado = Offset(174, 142);
      expect(DesenhoCorpo.musculoEm(aoLado, VistaCorpo.frente), isNull);
      expect(
        DesenhoCorpo.musculoEm(aoLado, VistaCorpo.frente, tolerancia: 16),
        Musculo.biceps,
      );
      expect(
        DesenhoCorpo.musculoEm(
          const Offset(5, 5),
          VistaCorpo.frente,
          tolerancia: 16,
        ),
        isNull,
      );
    });
  });

  test('libera com as lições, vale pontos e não bloqueia o quiz', () {
    final licoes = {for (final l in modulo.licoes) l.id};
    expect(modulo.situacaoDesafio({}), SituacaoLicao.bloqueada);
    expect(modulo.situacaoDesafio(licoes), SituacaoLicao.atual);
    expect(modulo.situacaoQuiz(licoes, null), SituacaoLicao.atual);

    ResumoProgresso resumo(Set<String> etapas) => ResumoProgresso.calcular(
      trilha: trilhaInicial,
      licoesConcluidas: etapas,
      resultadosQuiz: const {},
      conquistas: const {},
    );
    expect(
      resumo({...licoes, desafio.id}).pontos - resumo(licoes).pontos,
      ResumoProgresso.pontosPorDesafio,
    );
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
          home: TelaMapaCorpo(
            modulo: modulo,
            desafio: desafio,
            sorteio: Random(5),
            aoConcluir: (e) async => erros.add(e),
          ),
        ),
      );
      return erros;
    }

    Future<void> tocarNoBoneco(WidgetTester tester, Musculo musculo) async {
      final area = tester.getRect(find.byKey(ValueKey(musculo.vistas.first)));
      final escala = area.width / DesenhoCorpo.tamanho.width;
      await tester.tapAt(
        area.topLeft + DesenhoCorpo.centros(musculo).first * escala,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('partida inteira no boneco, em celular pequeno, com um erro', (
      tester,
    ) async {
      final erros = await abrir(tester, const Size(360, 640));
      // A tela usa a mesma sequência de sorteio: repete para saber a resposta.
      final espelho = PartidaMapa(desafio, sorteio: Random(5));

      await tocarNoBoneco(tester, errado(espelho));
      expect(find.text('Ainda não'), findsOneWidget);
      expect(
        find.textContaining(desafio.musculos[errado(espelho)]!.nome),
        findsOneWidget,
      );
      espelho.tocar(errado(espelho));
      final revisar = espelho.licoesParaRevisar.single;

      while (true) {
        expect(find.text(espelho.pergunta.enunciado), findsOneWidget);
        await tocarNoBoneco(tester, espelho.pergunta.musculo);
        expect(find.textContaining('Isso!'), findsOneWidget);
        espelho.tocar(espelho.pergunta.musculo);
        if (espelho.ultimaPergunta) break;
        await tester.tap(find.text('Próxima pergunta'));
        await tester.pumpAndSettle();
        espelho.avancar();
      }
      await tester.tap(find.text('Ver resultado'));
      await tester.pumpAndSettle();

      expect(find.text('Desafio concluído!'), findsOneWidget);
      expect(erros, [1]);
      expect(find.text(modulo.buscarLicao(revisar)!.titulo), findsOneWidget);
    });

    testWidgets('dá para responder pela lista, sem o boneco', (tester) async {
      await abrir(tester, const Size(420, 900));
      final espelho = PartidaMapa(desafio, sorteio: Random(5));

      await tester.tap(find.text('Responder pela lista'));
      await tester.pumpAndSettle();
      final opcao = find.widgetWithText(ActionChip, espelho.resposta.lugar);
      expect(find.byType(BonecoCorpo), findsNothing);
      await tester.tap(opcao);
      await tester.pumpAndSettle();
      expect(find.textContaining('Isso!'), findsOneWidget);
    });

    testWidgets('cabe em celular pequeno com letra grande', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester, const Size(320, 568));
      final espelho = PartidaMapa(desafio, sorteio: Random(5));
      await tester.ensureVisible(find.byKey(const ValueKey(VistaCorpo.frente)));
      await tester.pumpAndSettle();
      await tocarNoBoneco(tester, espelho.pergunta.musculo);
      expect(find.textContaining('Isso!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
