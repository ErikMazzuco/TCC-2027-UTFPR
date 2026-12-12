import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/app.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/conquistas_repositorio.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dominio/rede_social.dart';
import 'package:plataforma_fitness/interface/perfil/foto.dart';
import 'package:plataforma_fitness/interface/perfil/tela_editar_perfil.dart';

late ContasRepositorio contas;
late ConquistasRepositorio conquistas;
late ProgressoRepositorio progresso;

Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

/// Espera o banco e o hash da senha, que rodam fora do relógio do teste.
Future<void> esperar(WidgetTester tester, Finder alvo) async {
  for (var i = 0; i < 500 && alvo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  expect(alvo, findsOneWidget);
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pumpAndSettle();
  await tester.tap(alvo);
  await tester.pump();
}

Future<void> abrir(WidgetTester tester) async {
  await tester.pumpWidget(
    App(
      key: UniqueKey(),
      contas: contas,
      conquistas: conquistas,
      progresso: progresso,
    ),
  );
}

Future<void> abrirCriarConta(WidgetTester tester) async {
  await abrir(tester);
  await esperar(tester, find.text('Primeira vez aqui?'));
  await tocar(tester, find.widgetWithText(OutlinedButton, 'Criar conta'));
  await tester.pumpAndSettle();
}

Future<void> criarAna(
  WidgetTester tester, {
  String repetir = 'senha-a1',
}) async {
  await abrirCriarConta(tester);
  await tester.enterText(campo('Nome'), 'Ana Lima');
  await tester.enterText(campo('E-mail'), 'ana@email.com');
  await tester.enterText(campo('Senha'), 'senha-a1');
  await tester.enterText(campo('Repita a senha'), repetir);
  await tocar(tester, find.widgetWithText(FilledButton, 'Criar conta'));
}

Future<void> sair(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Perfil'));
  await tester.pumpAndSettle();
  await tocar(tester, find.text('Sair da conta'));
  await esperar(tester, find.text('Primeira vez aqui?'));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    contas = ContasRepositorio(banco);
    conquistas = ConquistasRepositorio(banco);
    progresso = ProgressoRepositorio(banco);
  });

  testWidgets('criar conta leva à trilha com os dois módulos', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));

    expect(find.text('Módulo 1'), findsOneWidget);
    expect(find.text('Módulo 2'), findsOneWidget);
    expect(find.text('Lança em breve'), findsOneWidget);
  });

  testWidgets('criar conta aponta os campos com problema', (tester) async {
    await abrirCriarConta(tester);
    await tester.enterText(campo('E-mail'), 'ana');
    await tester.enterText(campo('Senha'), 'curta');
    await tocar(tester, find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('Digite seu nome'), findsOneWidget);
    expect(find.textContaining('Confira o e-mail'), findsOneWidget);
    expect(find.text('Use pelo menos 8 caracteres'), findsOneWidget);
    expect(find.text('As senhas não são iguais'), findsOneWidget);
  });

  testWidgets('sair, errar a senha e entrar de novo', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await sair(tester);

    // O e-mail já vem preenchido depois de sair.
    expect(find.text('ana@email.com'), findsOneWidget);
    await tester.enterText(campo('Senha'), 'errada');
    await tocar(tester, find.widgetWithText(FilledButton, 'Entrar'));
    await esperar(tester, find.text('Senha incorreta.'));

    await tester.enterText(campo('Senha'), 'senha-a1');
    await tocar(tester, find.widgetWithText(FilledButton, 'Entrar'));
    await esperar(tester, find.text('Olá, Ana!'));
  });

  testWidgets('quem já entrou não vê o login ao reabrir', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));

    await abrir(tester);
    await esperar(tester, find.text('Olá, Ana!'));
  });

  testWidgets('módulo 1 abre e módulo 2 está bloqueado', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));

    await tocar(tester, find.text('Grupos musculares'));
    await tester.pumpAndSettle();
    expect(find.text('Objetivo'), findsNothing);

    await tocar(tester, find.text('Módulo 1'));
    await tester.pumpAndSettle();
    expect(find.text('Objetivo'), findsOneWidget);
  });

  testWidgets('telas de acesso cabem em celular pequeno', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await criarAna(tester, repetir: 'diferente');
    await tester.pumpAndSettle();
    expect(find.text('As senhas não são iguais'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editar o perfil atualiza o perfil e a trilha', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Adicionar redes'));
    await tester.pumpAndSettle();

    await tester.enterText(campo('Nome'), 'Bia Souza');
    await tester.enterText(campo('GitHub'), 'instagram.com/bia');
    await tocar(tester, find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cole o link completo'), findsOneWidget);

    await tester.enterText(campo('GitHub'), 'github.com/bia');
    await tocar(tester, find.text('Salvar'));
    await esperar(tester, find.text('Bia Souza'));
    expect(find.text('github.com/bia'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Olá, Bia!'), findsOneWidget);
  });

  testWidgets('voltar com alterações pede confirmação', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar perfil'));
    await tester.pumpAndSettle();

    await tester.enterText(campo('Nome'), 'Outra');
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();

    expect(find.text('Ana Lima'), findsOneWidget);
  });

  testWidgets('abrir o módulo 1 dá o troféu, e só uma vez', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Troféus'));
    await esperar(tester, find.text('0 de 4 conquistados'));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tocar(tester, find.text('Módulo 1'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    final aviso = find.text('Troféu conquistado: Ponto de partida');
    await esperar(tester, aviso);
    await tester.tap(find.text('Ver'));
    await esperar(tester, find.text('1 de 4 conquistados'));
    expect(find.textContaining('Conquistado em'), findsOneWidget);
    expect(aviso, findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tocar(tester, find.text('Módulo 1'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(aviso, findsNothing);
  });

  testWidgets('o aviso de troféu some sozinho', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await tocar(tester, find.text('Módulo 1'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    final aviso = find.text('Troféu conquistado: Ponto de partida');
    await esperar(tester, aviso);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(aviso, findsNothing);
  });

  testWidgets('foto escolhida é cortada, reduzida e salva', (tester) async {
    final (conta, grande) = (await tester.runAsync(() async {
      final gravador = ui.PictureRecorder();
      ui.Canvas(gravador).drawColor(Colors.red, BlendMode.src);
      final imagem = await gravador.endRecording().toImage(1200, 700);
      final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
      return (
        await contas.criar(
          nome: 'Ana',
          email: 'ana@email.com',
          senha: 'senha-a1',
        ),
        png!.buffer.asUint8List(),
      );
    }))!;

    await tester.pumpWidget(
      MaterialApp(
        home: TelaEditarPerfil(
          conta: conta,
          contas: contas,
          escolherFoto: () async => grande,
        ),
      ),
    );
    await tester.tap(find.text('Escolher foto'));
    await esperar(tester, find.text('Remover foto'));
    await tocar(tester, find.text('Salvar'));

    await tester.runAsync(() async {
      Uint8List? foto;
      for (var i = 0; i < 100 && foto == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        foto = (await contas.contaAtual())?.foto;
      }
      final codec = await ui.instantiateImageCodec(foto!);
      final salva = (await codec.getNextFrame()).image;
      expect((salva.width, salva.height), (320, 320));

      await expectLater(
        prepararFoto(Uint8List.fromList([1, 2, 3])),
        throwsA(anything),
      );
    });
  });

  testWidgets('perfil cabe em celular pequeno', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Troféus'));
    await esperar(tester, find.text('0 de 4 conquistados'));
    await tester.tap(find.byTooltip('Editar perfil'));
    await tester.pumpAndSettle();
    expect(campo(RedeSocial.site.nome), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  /// Passa por todas as páginas da lição aberta e conclui.
  Future<void> concluirLicao(WidgetTester tester) async {
    while (find.text('Continuar').evaluate().isNotEmpty) {
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Concluir lição'));
  }

  testWidgets('concluir uma lição libera a próxima e fica salvo', (
    tester,
  ) async {
    await criarAna(tester);
    await esperar(tester, find.text('Comece aqui'));

    await tocar(tester, find.text('Onde ela acontece'));
    await tester.pumpAndSettle();
    expect(
      find.text('Conclua "O que é atividade física" para abrir esta lição.'),
      findsOneWidget,
    );

    await tocar(tester, find.text('O que é atividade física'));
    await tester.pumpAndSettle();
    expect(find.text('Corpo em movimento'), findsOneWidget);
    await concluirLicao(tester);
    await esperar(tester, find.text('1 de 5 lições concluídas'));
    expect(find.text('Concluída'), findsOneWidget);
    expect(find.text('Continue aqui'), findsOneWidget);

    await tocar(tester, find.text('Onde ela acontece'));
    await tester.pumpAndSettle();
    expect(find.text('No tempo livre'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar lição'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 5 lições concluídas'), findsOneWidget);

    await abrir(tester);
    await esperar(tester, find.text('1 de 5 lições concluídas'));
  });

  testWidgets('dá para terminar todas as lições do módulo', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Comece aqui'));
    for (final (i, titulo) in [
      'O que é atividade física',
      'Onde ela acontece',
      'Leve, moderada ou vigorosa',
      'O que é exercício físico',
      'As capacidades físicas',
    ].indexed) {
      await tocar(tester, find.text(titulo));
      await tester.pumpAndSettle();
      await concluirLicao(tester);
      await esperar(tester, find.text('${i + 1} de 5 lições concluídas'));
    }

    expect(find.text('Concluída'), findsNWidgets(5));
    await tocar(tester, find.text('Quiz do módulo'));
    await esperar(tester, find.text('O quiz deste módulo chega em breve.'));
  });

  testWidgets('trilha e lição cabem em celular pequeno com letra grande', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await criarAna(tester);
    await esperar(tester, find.text('Comece aqui'));
    await tocar(tester, find.text('Comece aqui'));
    await tester.pumpAndSettle();
    await concluirLicao(tester);
    await esperar(tester, find.text('Continue aqui'));
    expect(tester.takeException(), isNull);
  });
}
