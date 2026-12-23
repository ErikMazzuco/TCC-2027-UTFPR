import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/app.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/conquistas_repositorio.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/sincronizacao_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/conta.dart';
import 'package:plataforma_fitness/dominio/privacidade.dart';
import 'package:plataforma_fitness/interface/acesso/botao_google.dart';
import 'package:plataforma_fitness/interface/acesso/tela_login.dart';

import 'nuvem_falsa.dart';

/// Um aparelho: banco próprio, ligado ao mesmo servidor falso.
class Aparelho {
  Aparelho(ServidorFalso servidor) : nuvem = servidor.aparelho();

  final NuvemFalsa nuvem;
  final banco = Banco(NativeDatabase.memory());
  late final contas = ContasRepositorio(banco, nuvem: nuvem);
  late final progresso = ProgressoRepositorio(banco);
  late final conquistas = ConquistasRepositorio(banco);

  /// Sem espera: os testes chamam sincronizar() quando querem.
  late final sincronizacao = SincronizacaoRepositorio(
    banco,
    nuvem,
    esperaAposMudanca: const Duration(days: 1),
  );
}

/// Entrada com o Google (#61).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const email = 'ana@email.com';
  const senha = 'senha-a1';
  final licao = trilhaInicial.first.licoes.first;
  late ServidorFalso servidor;
  late Aparelho celular;
  late Aparelho computador;

  setUp(() {
    servidor = ServidorFalso();
    celular = Aparelho(servidor);
    computador = Aparelho(servidor);
  });
  tearDown(() async {
    for (final aparelho in [celular, computador]) {
      aparelho.sincronizacao.dispose();
      await aparelho.banco.close();
    }
  });

  Future<Conta> criarComSenha(Aparelho aparelho) =>
      aparelho.contas.criar(nome: 'Ana Lima', email: email, senha: senha);

  Future<Conta?> entrarComGoogle(Aparelho aparelho, {String comEmail = email}) {
    aparelho.nuvem.voltarDoGoogle(email: comEmail);
    return aparelho.contas.concluirGoogle();
  }

  Matcher falhaCom(Pattern mensagem) => throwsA(
    isA<ErroConta>().having((e) => e.mensagem, 'mensagem', contains(mensagem)),
  );

  group('conta', () {
    test('primeira vez: vem com o nome e nada sai antes do aceite', () async {
      final ana = (await entrarComGoogle(celular))!;
      expect(ana.nome, 'Ana Lima');
      expect(ana.email, email);
      expect(ana.consentimentoPendente, isTrue);
      expect((await celular.contas.contaAtual())?.id, ana.id);

      await celular.sincronizacao.sincronizar();
      expect(servidor.perfis, isEmpty);
      expect(servidor.progresso, isEmpty);

      await celular.contas.registrarConsentimento(ana.id);
      await celular.sincronizacao.sincronizar();
      final perfil = servidor.perfis[ana.idNuvem]!;
      expect(perfil.nome, 'Ana Lima');
      expect(perfil.versaoPrivacidade, versaoAvisoPrivacidade);
    });

    test('quem já tinha conta com senha continua nela', () async {
      final ana = await criarComSenha(celular);
      await celular.progresso.concluir(ana.id, licao);
      await celular.sincronizacao.sincronizar();
      await celular.contas.sair();

      final deVolta = (await entrarComGoogle(
        celular,
        comEmail: 'Ana@Email.com',
      ))!;
      expect(deVolta.id, ana.id);
      expect(deVolta.consentimentoPendente, isFalse);
      expect(await celular.progresso.concluidas(deVolta.id), {licao.id});

      // A senha de antes continua valendo, até sem internet.
      await celular.contas.sair();
      celular.nuvem.online = false;
      final comSenha = await celular.contas.entrar(email: email, senha: senha);
      expect(comSenha.id, ana.id);
    });

    test('em outro aparelho traz o perfil, o aceite e o progresso', () async {
      final ana = await criarComSenha(celular);
      await celular.progresso.concluir(ana.id, licao);
      await celular.sincronizacao.sincronizar();

      final noComputador = (await entrarComGoogle(computador))!;
      expect(noComputador.idNuvem, ana.idNuvem);
      expect(noComputador.consentimentoPendente, isFalse);
      await computador.sincronizacao.sincronizar();
      expect(await computador.progresso.concluidas(noComputador.id), {
        licao.id,
      });
    });

    test('conta antiga, só do aparelho, vai para a nuvem', () async {
      final soAqui = ContasRepositorio(celular.banco);
      final ana = await soAqui.criar(
        nome: 'Ana Lima',
        email: email,
        senha: senha,
      );
      await celular.progresso.concluir(ana.id, licao);
      await soAqui.sair();

      final online = (await entrarComGoogle(celular))!;
      expect(online.id, ana.id);
      expect(online.online, isTrue);
      await celular.sincronizacao.sincronizar();
      expect(servidor.progresso[online.idNuvem]!.licoes.keys, [licao.id]);
    });

    test('tentar com senha explica que a conta é do Google', () async {
      await entrarComGoogle(celular);
      await celular.contas.sair();
      await expectLater(
        celular.contas.entrar(email: email, senha: senha),
        falhaCom('Continuar com o Google'),
      );
      celular.nuvem.online = false;
      await expectLater(
        celular.contas.entrar(email: email, senha: senha),
        falhaCom('precisa de internet'),
      );
      await expectLater(celular.contas.abrirGoogle(), falhaCom('internet'));
    });

    test('"Esqueci minha senha" cria uma senha para a conta', () async {
      final ana = (await entrarComGoogle(celular))!;
      await celular.contas.sair();

      await celular.contas.enviarCodigoSenha(email);
      await celular.contas.confirmarCodigoSenha(
        email: email,
        codigo: servidor.codigos[email]!,
      );
      await celular.contas.redefinirSenha(email: email, senha: senha);
      await celular.contas.sair();
      celular.nuvem.online = false;
      final comSenha = await celular.contas.entrar(email: email, senha: senha);
      expect(comSenha.id, ana.id);
    });

    test('desistir avisa uma vez e não entra em conta nenhuma', () async {
      expect(await celular.contas.concluirGoogle(), isNull);
      celular.nuvem.desistirDoGoogle();
      await expectLater(
        celular.contas.concluirGoogle(),
        falhaCom('não foi concluída'),
      );
      expect(await celular.contas.concluirGoogle(), isNull);
      expect(await celular.contas.contaAtual(), isNull);
    });
  });

  group('telas', () {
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

    void tela(WidgetTester tester, Size tamanho) {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<List<Conta>> abrirLogin(WidgetTester tester) async {
      tela(tester, const Size(420, 1100));
      final entradas = <Conta>[];
      await tester.pumpWidget(
        MaterialApp(
          home: TelaLogin(contas: celular.contas, aoEntrar: entradas.add),
        ),
      );
      await tester.pumpAndSettle();
      return entradas;
    }

    Future<void> abrirApp(WidgetTester tester) => tester.pumpWidget(
      App(
        key: UniqueKey(),
        contas: celular.contas,
        conquistas: celular.conquistas,
        progresso: celular.progresso,
      ),
    );

    final botao = find.byType(BotaoGoogle);

    testWidgets('o botão só aparece com o Google ligado', (tester) async {
      servidor.google = false;
      await abrirLogin(tester);
      expect(botao, findsNothing);

      // Ligado no painel (ou de volta à internet): aparece ao voltar ao app.
      servidor.google = true;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(botao, findsOneWidget);
    });

    testWidgets('abre a página do Google e entra na volta', (tester) async {
      final entradas = await abrirLogin(tester);
      await tester.tap(botao);
      await tester.pumpAndSettle();
      expect(celular.nuvem.paginasDoGoogle, 1);
      expect(
        find.text('Digite seu e-mail'),
        findsNothing,
        reason: 'não depende dos campos',
      );

      // No celular, a volta pode encontrar outra tela aberta.
      await tester.tap(find.widgetWithText(OutlinedButton, 'Criar conta'));
      await tester.pumpAndSettle();
      expect(find.text('Primeira vez aqui?'), findsNothing);
      celular.nuvem.voltarDoGoogle(email: email);
      await esperar(tester, find.text('Primeira vez aqui?'));
      expect(entradas.single.email, email);
    });

    testWidgets('erros aparecem e deixam tentar de novo', (tester) async {
      final entradas = await abrirLogin(tester);
      celular.nuvem.online = false;
      await tester.tap(botao);
      await tester.pumpAndSettle();
      expect(find.textContaining('conectado à internet'), findsOneWidget);

      celular.nuvem.online = true;
      celular.nuvem.desistirDoGoogle();
      await tester.pumpAndSettle();
      expect(find.textContaining('não foi concluída'), findsOneWidget);
      expect(entradas, isEmpty);

      await tester.tap(botao);
      await tester.pumpAndSettle();
      expect(find.textContaining('não foi concluída'), findsNothing);
      expect(celular.nuvem.paginasDoGoogle, 1);
    });

    testWidgets('no navegador, a volta abre o app já na conta', (tester) async {
      tela(tester, const Size(420, 1100));
      celular.nuvem.voltarDoGoogle(email: email);
      await abrirApp(tester);
      await esperar(tester, find.text('Antes de continuar'));
      expect(find.textContaining('continuam como estão'), findsNothing);

      await tester.tap(find.byType(Checkbox));
      await tester.tap(find.text('Continuar'));
      await esperar(tester, find.text('Olá, Ana!'));
    });

    testWidgets('no navegador, a desistência volta para o login', (
      tester,
    ) async {
      tela(tester, const Size(420, 1100));
      await tester.runAsync(celular.contas.concluirOnboarding);
      celular.nuvem.desistirDoGoogle();
      await abrirApp(tester);
      await esperar(tester, find.textContaining('não foi concluída'));
      expect(botao, findsOneWidget);
    });

    testWidgets('quem já está na conta não vê a desistência antiga', (
      tester,
    ) async {
      tela(tester, const Size(420, 1100));
      await tester.runAsync(() => criarComSenha(celular));
      celular.nuvem.desistirDoGoogle();
      await abrirApp(tester);
      await esperar(tester, find.text('Olá, Ana!'));

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sair da conta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sair da conta'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Sair'));
      await esperar(tester, botao);
      expect(find.textContaining('não foi concluída'), findsNothing);
    });

    testWidgets('login com o botão cabe em celular pequeno e letra grande', (
      tester,
    ) async {
      tela(tester, const Size(320, 480));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          home: TelaLogin(contas: celular.contas, aoEntrar: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(botao);
      expect(tester.takeException(), isNull);
    });
  });
}
