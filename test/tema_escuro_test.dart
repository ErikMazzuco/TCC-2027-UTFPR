import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/app.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/conquistas_repositorio.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dominio/preferencia_tema.dart';
import 'package:plataforma_fitness/interface/tema.dart';

/// Abre o arquivo como se fosse o banco da versão 6, sem migrar nada.
class _BancoVersao6 implements QueryExecutorUser {
  @override
  int get schemaVersion => 6;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails detalhes) =>
      Future.value();
}

double _contraste(Color a, Color b) {
  final (claro, escuro) = a.computeLuminance() > b.computeLuminance()
      ? (a.computeLuminance(), b.computeLuminance())
      : (b.computeLuminance(), a.computeLuminance());
  return (claro + 0.05) / (escuro + 0.05);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('preferência de tema no banco', () {
    late Banco banco;
    late ContasRepositorio contas;

    setUp(() {
      banco = Banco(NativeDatabase.memory());
      contas = ContasRepositorio(banco);
    });
    tearDown(() => banco.close());

    test('começa no automático e guarda a escolha', () async {
      expect(await contas.preferenciaTema(), PreferenciaTema.automatico);
      await contas.salvarPreferenciaTema(PreferenciaTema.escuro);
      expect(await contas.preferenciaTema(), PreferenciaTema.escuro);
    });

    test('escolher o tema não desfaz a apresentação concluída', () async {
      await contas.concluirOnboarding();
      await contas.salvarPreferenciaTema(PreferenciaTema.claro);
      expect(await contas.onboardingConcluido(), isTrue);
      expect(await contas.preferenciaTema(), PreferenciaTema.claro);
    });
  });

  test('banco da versão 6 ganha o tema e mantém a apresentação', () async {
    final pasta = Directory.systemTemp.createTempSync('fittrilha-tema');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = File('${pasta.path}/v6.sqlite');

    final antigo = NativeDatabase(arquivo);
    await antigo.ensureOpen(_BancoVersao6());
    await antigo.runCustom(
      'CREATE TABLE configuracoes_app ('
      'id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1), '
      'onboarding_concluido INTEGER NOT NULL DEFAULT 0 '
      'CHECK (onboarding_concluido IN (0, 1)))',
    );
    await antigo.runInsert(
      'INSERT INTO configuracoes_app (id, onboarding_concluido) VALUES (1, 1)',
      const [],
    );
    await antigo.close();

    final banco = Banco(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final contas = ContasRepositorio(banco);
    expect(await contas.preferenciaTema(), PreferenciaTema.automatico);
    expect(await contas.onboardingConcluido(), isTrue);
    await contas.salvarPreferenciaTema(PreferenciaTema.escuro);
    expect(await contas.preferenciaTema(), PreferenciaTema.escuro);
  });

  test('cores do tema escuro têm contraste de texto (4,5:1 ou mais)', () {
    const c = Cores.escuro;
    final pares = <String, (Color, Color)>{
      'texto no fundo': (c.tinta, c.fundo),
      'texto suave no cartão': (c.tintaSuave, c.cartao),
      'destaque no fundo': (c.destaque, c.fundo),
      'destaque no cartão': (c.destaque, c.cartao),
      'destaque no verde suave': (c.destaque, c.verdeSuave),
      'dourado no dourado suave': (c.trofeuTexto, c.trofeuSuave),
      'revisão no fundo de revisão': (c.revisaoTinta, c.revisaoFundo),
      'texto suave no bloqueado': (c.tintaSuave, c.bloqueado),
      'branco no verde da marca': (Cores.sobreVerde, Cores.verde),
      'texto no troféu': (Cores.sobreTrofeu, Cores.trofeu),
      'botão cheio do escuro': (Cores.sobreTrofeu, c.destaque),
    };
    for (final MapEntry(key: nome, value: (frente, fundo)) in pares.entries) {
      expect(
        _contraste(frente, fundo),
        greaterThanOrEqualTo(4.5),
        reason: nome,
      );
    }
  });

  testWidgets('o tema escolhido no Perfil vale na hora e ao reabrir', (
    tester,
  ) async {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    final contas = ContasRepositorio(banco);
    final conquistas = ConquistasRepositorio(banco);
    final progresso = ProgressoRepositorio(banco);

    Future<void> esperar(Finder alvo) async {
      for (var i = 0; i < 500 && alvo.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      expect(alvo, findsWidgets);
    }

    Future<void> abrir() async {
      await tester.pumpWidget(
        App(
          key: UniqueKey(),
          contas: contas,
          conquistas: conquistas,
          progresso: progresso,
        ),
      );
    }

    Brightness brilho() =>
        Theme.of(tester.element(find.byType(NavigationBar))).brightness;

    await tester.runAsync(
      () => contas.criar(
        nome: 'Ana Lima',
        email: 'ana@email.com',
        senha: 'senha-a1',
      ),
    );
    await abrir();
    await esperar(find.byType(NavigationBar));
    expect(brilho(), Brightness.light);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Perfil'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Escuro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();
    expect(brilho(), Brightness.dark);
    expect(
      Theme.of(tester.element(find.byType(NavigationBar)))
          .extension<Cores>()
          ?.fundo,
      Cores.escuro.fundo,
    );

    // Fecha e abre o app de novo: a escolha veio do banco.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await abrir();
    await esperar(find.byType(NavigationBar));
    expect(brilho(), Brightness.dark);
  });
}
