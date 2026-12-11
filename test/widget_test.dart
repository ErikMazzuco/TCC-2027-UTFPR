import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/app.dart';

Future<void> entrar(WidgetTester tester) async {
  await tester.pumpWidget(const App());
  await tester.enterText(find.byType(TextFormField), 'Ana');
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('não entra com o nome vazio', (tester) async {
    await tester.pumpWidget(const App());
    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Digite seu nome para entrar'), findsOneWidget);
    expect(find.text('Sua trilha de aprendizagem'), findsNothing);
  });

  testWidgets('login leva à trilha com os dois módulos', (tester) async {
    await entrar(tester);

    expect(find.text('Olá, Ana!'), findsOneWidget);
    expect(find.text('Módulo 1'), findsOneWidget);
    expect(find.text('Módulo 2'), findsOneWidget);
    expect(find.text('Lança em breve'), findsOneWidget);
  });

  testWidgets('módulo 1 abre e módulo 2 está bloqueado', (tester) async {
    await entrar(tester);

    await tester.ensureVisible(find.text('Grupos musculares'));
    await tester.tap(find.text('Grupos musculares'));
    await tester.pumpAndSettle();
    expect(find.text('Objetivo'), findsNothing);

    await tester.ensureVisible(find.text('Módulo 1'));
    await tester.tap(find.text('Módulo 1'));
    await tester.pumpAndSettle();
    expect(find.text('Objetivo'), findsOneWidget);
  });

  testWidgets('sair pelo perfil volta ao login', (tester) async {
    await entrar(tester);

    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
  });
}
