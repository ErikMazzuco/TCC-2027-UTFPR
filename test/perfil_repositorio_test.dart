import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/conquistas_repositorio.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dominio/conquista.dart';
import 'package:plataforma_fitness/dominio/conta.dart';
import 'package:plataforma_fitness/dominio/rede_social.dart';

/// Estrutura da versão 1 do banco, com uma conta conectada.
const _versao1 = '''
CREATE TABLE "usuarios" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "nome" TEXT NOT NULL, "email" TEXT NOT NULL UNIQUE, "hash_senha" BLOB NOT NULL, "sal_senha" BLOB NOT NULL, "esquema_senha" TEXT NOT NULL, "criado_em" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)));
CREATE TABLE "sessoes" ("id" INTEGER NOT NULL CHECK(id = 1), "usuario_id" INTEGER NOT NULL REFERENCES usuarios (id) ON DELETE CASCADE, PRIMARY KEY ("id"));
INSERT INTO usuarios (nome, email, hash_senha, sal_senha, esquema_senha) VALUES ('Ana', 'ana@email.com', x'01', x'02', 'pbkdf2');
INSERT INTO sessoes VALUES (1, 1);
PRAGMA user_version = 1;
''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Banco banco;
  late ContasRepositorio contas;
  late ConquistasRepositorio conquistas;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    contas = ContasRepositorio(banco);
    conquistas = ConquistasRepositorio(banco);
  });
  tearDown(() => banco.close());

  test('salva foto e redes, e apaga o que a pessoa tirou', () async {
    final ana = await contas.criar(
      nome: 'Ana',
      email: 'ana@email.com',
      senha: 'senha-a1',
    );
    await contas.atualizarPerfil(
      ana.id,
      nome: 'Ana Lima',
      email: 'ana@email.com',
      foto: Uint8List.fromList([1, 2, 3]),
      redes: {
        RedeSocial.github: 'https://github.com/ana',
        RedeSocial.strava: 'https://strava.com/ana',
      },
    );
    final salva = (await contas.contaAtual())!;
    expect(salva.nome, 'Ana Lima');
    expect(salva.foto, [1, 2, 3]);
    expect(salva.redes, hasLength(2));

    await contas.atualizarPerfil(
      ana.id,
      nome: 'Ana Lima',
      email: 'ana@email.com',
      foto: null,
      redes: {RedeSocial.github: 'https://github.com/outra'},
    );
    final depois = (await contas.contaAtual())!;
    expect(depois.foto, isNull);
    expect(depois.redes, {RedeSocial.github: 'https://github.com/outra'});
  });

  test(
    'corrigir o e-mail muda o login, sem repetir o de outra conta',
    () async {
      await contas.criar(
        nome: 'Bia',
        email: 'bia@email.com',
        senha: 'senha-b2',
      );
      final ana = await contas.criar(
        nome: 'Ana',
        email: 'anna@email.com',
        senha: 'senha-a1',
      );
      Future<void> mudarPara(String email) => contas.atualizarPerfil(
        ana.id,
        nome: 'Ana',
        email: email,
        foto: null,
        redes: {},
      );

      await expectLater(mudarPara('BIA@email.com'), throwsA(isA<ErroConta>()));
      await mudarPara('ana@email.com');
      await contas.sair();
      final entrou = await contas.entrar(
        email: 'ana@email.com',
        senha: 'senha-a1',
      );
      expect(entrou.id, ana.id);
    },
  );

  test('troféu é ganho uma vez só e pertence a uma conta', () async {
    final ana = await contas.criar(
      nome: 'Ana',
      email: 'ana@email.com',
      senha: 'senha-a1',
    );
    final bia = await contas.criar(
      nome: 'Bia',
      email: 'bia@email.com',
      senha: 'senha-b2',
    );
    const trofeu = Conquista.pontoDePartida;

    expect(await conquistas.conceder(ana.id, trofeu), isTrue);
    expect(await conquistas.conceder(ana.id, trofeu), isFalse);
    expect((await conquistas.obtidas(ana.id)).keys, [trofeu]);
    expect(await conquistas.obtidas(bia.id), isEmpty);
  });

  test('atualizar da versão 1 mantém a conta e a sessão', () async {
    final antigo = Banco(
      NativeDatabase.memory(setup: (bruto) => bruto.execute(_versao1)),
    );
    addTearDown(antigo.close);
    final repositorio = ContasRepositorio(antigo);

    final ana = (await repositorio.contaAtual())!;
    expect(ana.nome, 'Ana');
    expect(ana.foto, isNull);

    final alterada = await repositorio.atualizarPerfil(
      ana.id,
      nome: 'Ana',
      email: 'ana@email.com',
      foto: Uint8List.fromList([9]),
      redes: {RedeSocial.site: 'https://ana.dev'},
    );
    expect(alterada.redes, hasLength(1));
    expect(
      await ConquistasRepositorio(antigo)
          .conceder(ana.id, Conquista.pontoDePartida),
      isTrue,
    );
  });
}
