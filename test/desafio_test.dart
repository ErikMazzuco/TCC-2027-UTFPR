import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/desafio.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';
import 'package:plataforma_fitness/dominio/progresso.dart';
import 'package:plataforma_fitness/interface/desafio/tela_ligue_os_pares.dart';

final modulo = trilhaInicial.first;
final desafio = modulo.desafio! as DesafioPares;

/// Posição, na coluna da direita, do conceito certo para o item [esquerda].
int certo(PartidaPares p, int esquerda) =>
    p.direita.indexOf(p.esquerda[esquerda].conceito);

/// Posição de um conceito errado para o item [esquerda].
int errado(PartidaPares p, int esquerda) =>
    p.direita.indexWhere((c) => c != p.esquerda[esquerda].conceito);

void resolverFase(PartidaPares p) {
  for (var i = 0; i < p.esquerda.length; i++) {
    p.tocarEsquerda(i);
    p.tocarDireita(certo(p, i));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('conteúdo do desafio', () {
    test(
      'cada fase tem uma resposta certa por item e aponta para uma lição',
      () {
        final idsDaTrilha = {for (final l in modulo.licoes) l.id};
        expect(idsDaTrilha, isNot(contains(desafio.id)));
        expect(desafio.fases, isNotEmpty);
        for (final fase in desafio.fases) {
          expect(fase.conceitos.length, inInclusiveRange(3, 5));
          final nomes = fase.conceitos.map((c) => c.nome).toSet();
          expect(nomes, hasLength(fase.conceitos.length), reason: fase.titulo);
          final exemplos = [for (final c in fase.conceitos) ...c.exemplos];
          expect(exemplos.toSet(), hasLength(exemplos.length));
          for (final conceito in fase.conceitos) {
            expect(conceito.exemplos, isNotEmpty, reason: conceito.nome);
            expect(conceito.explicacao, matches(RegExp(r'^[A-ZÁÉÍÓÚ].*\.$')));
          }
          expect(modulo.buscarLicao(fase.licaoId), isNotNull);
        }
      },
    );
  });

  group('partida', () {
    test('par certo trava os dois itens; fase e partida terminam', () {
      final p = PartidaPares(desafio, sorteio: Random(7));
      expect(p.tocarEsquerda(0), isA<Selecionou>());
      final jogada = p.tocarDireita(certo(p, 0));
      expect(jogada, isA<Acertou>());
      expect(p.ligados, {p.esquerda[0].conceito});
      expect(p.escolhaEsquerda, isNull);
      // Item já ligado não pode ser escolhido de novo.
      expect(p.tocarEsquerda(0), isA<Selecionou>());
      expect(p.escolhaEsquerda, isNull);

      for (var fase = 0; fase < desafio.fases.length; fase++) {
        resolverFase(p);
        expect(p.faseConcluida, isTrue);
        if (!p.ultimaFase) p.avancar();
      }
      expect(p.concluida, isTrue);
      expect(p.erros, 0);
      expect(() => p.avancar(), throwsStateError);
    });

    test('par errado conta erro e explica o conceito escolhido', () {
      final p = PartidaPares(desafio, sorteio: Random(3));
      final conceito = p.fase.conceitos[p.direita[errado(p, 0)]];
      p.tocarDireita(errado(p, 0));
      final jogada = p.tocarEsquerda(0);

      expect(jogada, isA<Errou>());
      final erro = jogada as Errou;
      expect(erro.feedback, contains('não combina com "${conceito.nome}"'));
      expect(erro.feedback, contains(conceito.explicacao));
      expect(p.erros, 1);
      expect(p.errosPorFase, [1]);
      expect(p.ligados, isEmpty);
      expect((p.escolhaEsquerda, p.escolhaDireita), (null, null));
    });

    test('tocar de novo no mesmo item desmarca', () {
      final p = PartidaPares(desafio, sorteio: Random(1));
      p.tocarEsquerda(1);
      expect(p.escolhaEsquerda, 1);
      p.tocarEsquerda(1);
      expect(p.escolhaEsquerda, isNull);
      p.tocarEsquerda(0);
      p.tocarEsquerda(2);
      expect(p.escolhaEsquerda, 2, reason: 'troca a escolha do mesmo lado');
    });

    test('não avança com a fase pela metade', () {
      final p = PartidaPares(desafio, sorteio: Random(1));
      expect(() => p.avancar(), throwsStateError);
    });

    test('o tabuleiro não começa com pares lado a lado', () {
      for (var semente = 0; semente < 50; semente++) {
        final p = PartidaPares(desafio, sorteio: Random(semente));
        for (var i = 0; i < p.esquerda.length; i++) {
          expect(p.esquerda[i].conceito, isNot(p.direita[i]));
        }
      }
    });
  });

  group('progresso', () {
    ResumoProgresso resumo(Set<String> etapas) => ResumoProgresso.calcular(
      trilha: trilhaInicial,
      licoesConcluidas: etapas,
      resultadosQuiz: const {},
      conquistas: const {},
    );
    final licoes = {for (final l in modulo.licoes) l.id};

    test('o desafio vale pontos uma vez e não conta como lição', () {
      final sem = resumo(licoes);
      final com = resumo({...licoes, desafio.id});
      expect(com.pontos - sem.pontos, ResumoProgresso.pontosPorDesafio);
      expect(com.licoesConcluidas, sem.licoesConcluidas);
      expect(com.desafiosConcluidos, 1);
      expect(com.totalDesafiosDisponiveis, trilhaInicial.length);
    });

    test('depois das lições o próximo passo é o desafio, e depois o quiz', () {
      expect(resumo(licoes).proximoPasso, 'Fazer o desafio "Ligue os pares"');
      expect(
        resumo({...licoes, desafio.id}).proximoPasso,
        'Responder o quiz do módulo 1',
      );
    });

    test('o desafio libera com as lições e não bloqueia o quiz', () {
      expect(modulo.situacaoDesafio({}), SituacaoLicao.bloqueada);
      expect(modulo.situacaoDesafio(licoes), SituacaoLicao.atual);
      expect(
        modulo.situacaoDesafio({...licoes, desafio.id}),
        SituacaoLicao.concluida,
      );
      expect(modulo.situacaoQuiz(licoes, null), SituacaoLicao.atual);
    });

    test('fica salvo como etapa concluída, uma vez só', () async {
      final banco = Banco(NativeDatabase.memory());
      addTearDown(banco.close);
      final ana = await ContasRepositorio(banco)
          .criar(nome: 'Ana Lima', email: 'ana@email.com', senha: 'senha-a1');
      final progresso = ProgressoRepositorio(banco);

      await progresso.concluirDesafio(ana.id, desafio);
      await progresso.concluirDesafio(ana.id, desafio);

      expect(await progresso.concluidas(ana.id), {desafio.id});
    });
  });

  testWidgets('jogar a partida inteira pela tela, com um erro', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final errosRecebidos = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: TelaLigueOsPares(
          modulo: modulo,
          desafio: desafio,
          sorteio: Random(5),
          aoConcluir: (erros) async => errosRecebidos.add(erros),
        ),
      ),
    );

    // A tela usa a mesma sequência de sorteio: repete para saber as respostas.
    final espelho = PartidaPares(desafio, sorteio: Random(5));

    Future<void> tocar(String texto) async {
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    // Um erro de propósito na primeira fase.
    final nomeErrado =
        espelho.fase.conceitos[espelho.direita[errado(espelho, 0)]].nome;
    await tocar(espelho.esquerda[0].texto);
    await tocar(nomeErrado);
    expect(find.text('Ainda não'), findsOneWidget);
    expect(
      find.textContaining('não combina com "$nomeErrado"'),
      findsOneWidget,
    );

    for (var f = 0; f < desafio.fases.length; f++) {
      for (final item in espelho.esquerda) {
        await tocar(item.texto);
        await tocar(espelho.fase.conceitos[item.conceito].nome);
      }
      resolverFase(espelho);
      if (!espelho.ultimaFase) {
        expect(find.text('Fase concluída!'), findsOneWidget);
        await tocar('Próxima fase');
        espelho.avancar();
      }
    }

    expect(find.text('Todos os pares ligados!'), findsOneWidget);
    await tocar('Ver resultado');
    expect(find.text('Desafio concluído!'), findsOneWidget);
    expect(errosRecebidos, [1]);
    expect(find.text('Os erros mostram o que vale revisar:'), findsOneWidget);
    expect(
      find.text(modulo.buscarLicao(desafio.fases.first.licaoId)!.titulo),
      findsOneWidget,
    );
  });
}
