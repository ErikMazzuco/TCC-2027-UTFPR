import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dominio/conta.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Banco banco;
  late ContasRepositorio contas;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    contas = ContasRepositorio(banco);
  });
  tearDown(() => banco.close());

  Future<Conta> criarAna() => contas.criar(
    nome: ' Ana Lima ',
    email: 'Ana@Email.com ',
    senha: 'senha-a1',
  );

  Matcher falhaCom(String mensagem) =>
      throwsA(isA<ErroConta>().having((e) => e.mensagem, 'mensagem', mensagem));

  test('criar conta já deixa a pessoa conectada', () async {
    await criarAna();

    final atual = await contas.contaAtual();
    expect(atual?.nome, 'Ana Lima');
    expect(atual?.email, 'ana@email.com');
  });

  test(
    'a senha não é gravada, e senhas iguais geram hashes diferentes',
    () async {
      await criarAna();
      await contas.criar(
        nome: 'Bia',
        email: 'bia@email.com',
        senha: 'senha-a1',
      );

      final [ana, bia] = await banco.select(banco.usuarios).get();
      expect(String.fromCharCodes(ana.hashSenha), isNot(contains('senha-a1')));
      expect(ana.hashSenha, isNot(bia.hashSenha));
    },
  );

  test('não repete e-mail, mesmo com maiúsculas diferentes', () async {
    await criarAna();

    await expectLater(
      contas.criar(nome: 'Outra', email: 'ANA@email.com', senha: 'senha-b2'),
      falhaCom('Já existe uma conta com este e-mail.'),
    );
    expect(await banco.select(banco.usuarios).get(), hasLength(1));
  });

  test('entra com a senha certa e recusa a errada', () async {
    await criarAna();
    await contas.sair();

    await expectLater(
      contas.entrar(email: 'ana@email.com', senha: 'errada'),
      falhaCom('Senha incorreta.'),
    );
    await expectLater(
      contas.entrar(email: 'ninguem@email.com', senha: 'senha-a1'),
      throwsA(
        isA<ErroConta>().having(
          (e) => e.mensagem,
          'mensagem',
          contains('Não há conta com este e-mail'),
        ),
      ),
    );
    expect(await contas.contaAtual(), isNull);

    await contas.entrar(email: 'ANA@email.com', senha: 'senha-a1');
    expect((await contas.contaAtual())?.nome, 'Ana Lima');
  });

  test('trocar de conta substitui a sessão', () async {
    await criarAna();
    await contas.criar(nome: 'Bia', email: 'bia@email.com', senha: 'senha-b2');

    expect((await contas.contaAtual())?.nome, 'Bia');
    expect(await banco.select(banco.sessoes).get(), hasLength(1));
  });

  test('conta e sessão continuam depois de fechar e reabrir o app', () async {
    final pasta = Directory.systemTemp.createTempSync('fittrilha');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = File('${pasta.path}/teste.sqlite');

    final antes = Banco(NativeDatabase(arquivo));
    await ContasRepositorio(antes)
        .criar(nome: 'Ana', email: 'ana@email.com', senha: 'senha-a1');
    await antes.close();

    final depois = Banco(NativeDatabase(arquivo));
    final atual = await ContasRepositorio(depois).contaAtual();
    await depois.close();
    expect(atual?.nome, 'Ana');
  });
}
