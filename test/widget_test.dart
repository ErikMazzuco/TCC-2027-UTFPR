import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/app.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';

late ContasRepositorio contas;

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
  await tester.pumpWidget(App(key: UniqueKey(), contas: contas));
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
  await tester.tap(find.text('Sair'));
  await esperar(tester, find.text('Primeira vez aqui?'));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    contas = ContasRepositorio(banco);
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

    await tester.enterText(campo('E-mail'), 'ana@email.com');
    await tester.enterText(campo('Senha'), 'errada');
    await tocar(tester, find.widgetWithText(FilledButton, 'Entrar'));
    await esperar(tester, find.text('E-mail ou senha incorretos.'));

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
}
