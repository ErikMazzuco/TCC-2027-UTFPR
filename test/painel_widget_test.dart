import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/sincronizacao_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/interface/painel/tela_painel.dart';

import 'nuvem_falsa.dart';

/// Espera o banco e o hash da senha, que rodam fora do relógio do teste.
Future<void> esperar(WidgetTester tester, Finder alvo) async {
  for (var i = 0; i < 500 && alvo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  expect(alvo, findsWidgets);
}

final totalDeLicoes = [for (final m in trilhaInicial) ...m.licoes].length;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('datas do painel', () {
    final agora = DateTime(2026, 12, 16, 15);
    expect(dataCurta(DateTime(2026, 3, 7)), '07/03/2026');
    expect(quando(DateTime(2026, 12, 16, 8), agora: agora), 'hoje');
    expect(quando(DateTime(2026, 12, 17), agora: agora), 'hoje');
    expect(quando(DateTime(2026, 12, 15, 23), agora: agora), 'ontem');
    expect(quando(DateTime(2026, 12, 12), agora: agora), 'há 4 dias');
    expect(quando(DateTime(2026, 11, 30), agora: agora), '30/11/2026');
  });

  testWidgets('admin vê a turma, busca e abre o detalhe de um aluno', (
    tester,
  ) async {
    // Alta o bastante para o detalhe do aluno caber inteiro: a lista só monta
    // o que está perto da tela.
    tester.view.physicalSize = const Size(900, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final servidor = ServidorFalso();
    final aluno = Banco(NativeDatabase.memory());
    final admin = Banco(NativeDatabase.memory());
    addTearDown(() async {
      await aluno.close();
      await admin.close();
    });
    final nuvemAluno = servidor.aparelho();
    final contasAdmin = ContasRepositorio(admin, nuvem: servidor.aparelho());

    await tester.runAsync(() async {
      final contasAluno = ContasRepositorio(aluno, nuvem: nuvemAluno);
      final ana = await contasAluno.criar(
        nome: 'Ana Lima',
        email: 'ana@email.com',
        senha: 'senha-a1',
      );
      await ProgressoRepositorio(aluno)
          .concluir(ana.id, trilhaInicial.first.licoes.first);
      final sinc = SincronizacaoRepositorio(
        aluno,
        nuvemAluno,
        esperaAposMudanca: const Duration(days: 1),
      );
      await sinc.sincronizar();
      sinc.dispose();
      await contasAluno.criar(
        nome: 'Carla Souza',
        email: 'carla@email.com',
        senha: 'senha-c1',
      );
      final professor = await contasAdmin.criar(
        nome: 'Bruno Professor',
        email: 'bruno@email.com',
        senha: 'senha-b1',
      );
      servidor.admins.add(professor.idNuvem!);
    });

    await tester.pumpWidget(MaterialApp(home: TelaPainel(contas: contasAdmin)));
    await esperar(tester, find.text('Ana Lima'));

    // Ordem alfabética, sem ranking.
    expect(find.text('Bruno Professor'), findsNothing, reason: 'é o admin');
    final nomes = ['Ana Lima', 'Carla Souza'];
    final posicoes = [
      for (final nome in nomes) tester.getTopLeft(find.text(nome)).dy,
    ];
    expect(posicoes, [...posicoes]..sort());
    expect(find.text('Lições 1/$totalDeLicoes'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'carla');
    await tester.pumpAndSettle();
    expect(find.text('Ana Lima'), findsNothing);
    expect(find.text('Carla Souza'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana Lima'));
    await tester.pumpAndSettle();
    expect(find.text(trilhaInicial.first.licoes.first.titulo), findsOneWidget);
    expect(find.textContaining('Concluída em'), findsOneWidget);
    // Um quiz por módulo lançado.
    expect(
      find.text('Ainda não respondido'),
      findsNWidgets(trilhaInicial.where((m) => m.disponivel).length),
    );
  });

  testWidgets('sem internet mostra o aviso e deixa tentar de novo', (
    tester,
  ) async {
    final servidor = ServidorFalso();
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    final nuvem = servidor.aparelho();
    final contas = ContasRepositorio(banco, nuvem: nuvem);
    await tester.runAsync(() async {
      final professor = await contas.criar(
        nome: 'Bruno Professor',
        email: 'bruno@email.com',
        senha: 'senha-b1',
      );
      servidor.admins.add(professor.idNuvem!);
    });
    nuvem.online = false;

    await tester.pumpWidget(MaterialApp(home: TelaPainel(contas: contas)));
    await esperar(tester, find.text('Não foi possível abrir o painel'));
    expect(find.textContaining('precisa de internet'), findsOneWidget);

    nuvem.online = true;
    await tester.tap(find.text('Tentar de novo'));
    await esperar(tester, find.text('Nenhum aluno ainda'));
  });
}
