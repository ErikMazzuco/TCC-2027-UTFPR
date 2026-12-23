import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dominio/conta.dart';
import 'package:plataforma_fitness/dominio/privacidade.dart';
import 'package:plataforma_fitness/interface/acesso/formulario_codigo.dart';
import 'package:plataforma_fitness/interface/acesso/tela_login.dart';

import 'nuvem_falsa.dart';

/// Espera o banco e o hash da senha, que rodam fora do relógio do teste.
Future<void> esperar(WidgetTester tester, bool Function() pronto) async {
  for (var i = 0; i < 500 && !pronto(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  expect(pronto(), isTrue);
}

/// Confirmação do e-mail e senha nova por código (#47).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const email = 'ana@email.com';
  late ServidorFalso servidor;
  late Banco banco;
  late NuvemFalsa nuvem;
  late ContasRepositorio contas;

  setUp(() {
    servidor = ServidorFalso();
    banco = Banco(NativeDatabase.memory());
    nuvem = servidor.aparelho();
    contas = ContasRepositorio(banco, nuvem: nuvem);
  });
  tearDown(() => banco.close());

  Future<Conta> criarAna({String senha = 'senha-a1'}) =>
      contas.criar(nome: 'Ana Lima', email: email, senha: senha);

  Matcher falhaCom(Pattern mensagem) => throwsA(
    isA<ErroConta>().having((e) => e.mensagem, 'mensagem', contains(mensagem)),
  );
  Matcher pedeCodigo({required bool enviado}) => throwsA(
    isA<ConfirmacaoNecessaria>().having(
      (e) => e.codigoEnviado,
      'codigoEnviado',
      enviado,
    ),
  );

  test('formato do código', () {
    expect(validarCodigo('123456'), isNull);
    expect(validarCodigo('12345678'), isNull);
    expect(validarCodigo('12345'), isNotNull);
    expect(validarCodigo('12a456'), isNotNull);
    expect(validarCodigo(null), isNotNull);
  });

  group('confirmar o cadastro', () {
    setUp(() => servidor.exigeConfirmacao = true);

    test('só grava no aparelho depois do código certo', () async {
      await expectLater(criarAna(), pedeCodigo(enviado: true));
      expect(await contas.contaAtual(), isNull);

      await expectLater(
        contas.confirmarCadastro(
          nome: 'Ana Lima',
          email: email,
          senha: 'senha-a1',
          codigo: '000000',
        ),
        falhaCom('Código errado ou vencido'),
      );
      expect(await contas.contaAtual(), isNull);

      final ana = await contas.confirmarCadastro(
        nome: 'Ana Lima',
        email: ' Ana@Email.com ',
        senha: 'senha-a1',
        codigo: servidor.codigos[email]!,
      );
      expect(ana.online, isTrue);
      expect(ana.consentimentoPendente, isFalse);
      expect((await contas.contaAtual())?.nome, 'Ana Lima');
    });

    test('fechou o app antes do código: continua pelo login', () async {
      await expectLater(criarAna(), pedeCodigo(enviado: true));
      await expectLater(
        contas.entrar(email: email, senha: 'senha-a1'),
        pedeCodigo(enviado: false),
      );
      final primeiro = servidor.codigos[email];
      await contas.reenviarConfirmacao(email);
      expect(servidor.codigos[email], isNot(primeiro));

      final ana = await contas.confirmarCadastro(
        email: email,
        senha: 'senha-a1',
        codigo: servidor.codigos[email]!,
      );
      expect(ana.nome, 'Ana Lima', reason: 'nome digitado no cadastro');
      expect(ana.consentimentoPendente, isTrue, reason: 'pede de novo');
    });

    test('refez o cadastro com outra senha: vale a última', () async {
      await expectLater(criarAna(), pedeCodigo(enviado: true));
      await expectLater(criarAna(senha: 'senha-b2'), pedeCodigo(enviado: true));
      await contas.confirmarCadastro(
        nome: 'Ana Lima',
        email: email,
        senha: 'senha-b2',
        codigo: servidor.codigos[email]!,
      );
      await contas.sair();
      expect(
        (await contas.entrar(email: email, senha: 'senha-b2')).nome,
        'Ana Lima',
      );
    });

    test('conta antiga do aparelho confirma sem duplicar', () async {
      final antiga = ContasRepositorio(banco);
      final ana = await antiga.criar(
        nome: 'Ana Lima',
        email: email,
        senha: 'senha-a1',
      );
      await antiga.sair();
      await expectLater(
        contas.entrar(email: email, senha: 'senha-a1'),
        pedeCodigo(enviado: true),
      );
      final confirmada = await contas.confirmarCadastro(
        email: email,
        senha: 'senha-a1',
        codigo: servidor.codigos[email]!,
      );
      expect(confirmada.id, ana.id);
      expect(confirmada.online, isTrue);
    });
  });

  test('ligar a confirmação não atrapalha quem já tem conta', () async {
    await criarAna();
    await contas.sair();
    servidor.exigeConfirmacao = true;
    expect(
      (await contas.entrar(email: email, senha: 'senha-a1')).nome,
      'Ana Lima',
    );
  });

  group('senha nova', () {
    test('troca na nuvem e na entrada sem internet', () async {
      final ana = await criarAna();
      await contas.sair();
      await contas.enviarCodigoSenha(email);
      await contas.confirmarCodigoSenha(
        email: email,
        codigo: servidor.codigos[email]!,
      );
      final conta = await contas.redefinirSenha(
        email: email,
        senha: 'senha-nova',
      );
      expect(conta.id, ana.id);
      expect((await contas.contaAtual())?.id, ana.id);
      await contas.sair();

      await expectLater(
        contas.entrar(email: email, senha: 'senha-a1'),
        falhaCom('incorretos'),
      );
      nuvem.online = false;
      await expectLater(
        contas.entrar(email: email, senha: 'senha-a1'),
        falhaCom('Senha incorreta'),
      );
      expect(
        (await contas.entrar(email: email, senha: 'senha-nova')).id,
        ana.id,
      );
    });

    test('não revela se o e-mail tem conta', () async {
      await contas.enviarCodigoSenha('ninguem@email.com');
      expect(servidor.codigos, isEmpty);
    });

    test('sem o código, não troca nada', () async {
      await criarAna();
      await contas.sair();
      await expectLater(
        contas.redefinirSenha(email: email, senha: 'senha-nova'),
        throwsA(isA<ErroConta>()),
      );
      expect(
        (await contas.entrar(email: email, senha: 'senha-a1')).nome,
        'Ana Lima',
      );
    });

    test('sem internet, explica o motivo', () async {
      nuvem.online = false;
      await expectLater(contas.enviarCodigoSenha(email), falhaCom('internet'));
    });
  });

  group('telas', () {
    Conta? entrou;

    Future<void> abrirLogin(
      WidgetTester tester,
      ContasRepositorio contas,
    ) async {
      entrou = null;
      tester.view.physicalSize = const Size(420, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: TelaLogin(
            contas: contas,
            emailInicial: email,
            aoEntrar: (conta) => entrou = conta,
          ),
        ),
      );
    }

    Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

    testWidgets('esqueci minha senha, do e-mail até entrar', (tester) async {
      await tester.runAsync(() async {
        await criarAna();
        await contas.sair();
      });
      await abrirLogin(tester, contas);

      await tester.tap(find.text('Esqueci minha senha'));
      await tester.pumpAndSettle();
      expect(find.text(email), findsOneWidget, reason: 'veio do login');
      await tester.tap(find.text('Enviar código'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Enviar outro código em'), findsOneWidget);

      // Voltar aqui corrige o e-mail, sem sair da recuperação.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Enviar código'), findsOneWidget);
      await tester.tap(find.text('Já tenho um código'));
      await tester.pumpAndSettle();

      await tester.enterText(campo('Código'), '999999');
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Código errado'), findsOneWidget);

      await tester.enterText(campo('Código'), servidor.codigos[email]!);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      await tester.enterText(campo('Senha nova'), 'senha-nova');
      await tester.enterText(campo('Repita a senha nova'), 'senha-nova');
      await tester.tap(find.text('Salvar e entrar'));
      await esperar(tester, () => entrou != null);
      expect(entrou?.email, email);
    });

    testWidgets('desistir depois do código fecha a sessão online', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await criarAna();
        await contas.sair();
        await contas.enviarCodigoSenha(email);
      });
      await abrirLogin(tester, contas);
      await tester.tap(find.text('Esqueci minha senha'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Já tenho um código'));
      await tester.pumpAndSettle();
      await tester.enterText(campo('Código'), servidor.codigos[email]!);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(nuvem.usuarioConectado, isNotNull);

      await tester.tap(find.byType(BackButton));
      await esperar(tester, () => nuvem.usuarioConectado == null);
      expect(find.text('Primeira vez aqui?'), findsOneWidget);
      expect(entrou, isNull);
    });

    testWidgets('login de conta sem confirmar abre a tela do código', (
      tester,
    ) async {
      servidor.exigeConfirmacao = true;
      await tester.runAsync(
        () => expectLater(criarAna(), pedeCodigo(enviado: true)),
      );
      await abrirLogin(tester, contas);
      await tester.enterText(campo('Senha'), 'senha-a1');
      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await esperar(
        tester,
        () => find.text('Confirme seu e-mail').evaluate().isNotEmpty,
      );

      await tester.tap(find.text('Enviar outro código'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Enviamos outro código'), findsOneWidget);
      await tester.enterText(campo('Código'), servidor.codigos[email]!);
      await tester.tap(find.text('Confirmar'));
      await esperar(tester, () => entrou != null);
      expect(entrou?.nome, 'Ana Lima');
    });

    testWidgets('sem conta online não oferece recuperar a senha', (
      tester,
    ) async {
      await abrirLogin(tester, ContasRepositorio(banco));
      expect(find.text('Esqueci minha senha'), findsNothing);
    });

    testWidgets('erro no reenvio aparece e deixa tentar de novo', (
      tester,
    ) async {
      var falhar = true;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FormularioCodigo(
              espera: Duration.zero,
              aoConfirmar: (_) async {},
              aoReenviar: () async {
                if (falhar) throw const ErroConta('Espere um pouco.');
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Enviar outro código'));
      await tester.pumpAndSettle();
      expect(find.text('Espere um pouco.'), findsOneWidget);
      falhar = false;
      await tester.tap(find.text('Enviar outro código'));
      await tester.pumpAndSettle();
      expect(find.text('Espere um pouco.'), findsNothing);
      expect(find.textContaining('Enviamos outro código'), findsOneWidget);
    });
  });
}
