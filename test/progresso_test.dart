import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final modulo = trilhaInicial.first;
  final [primeira, segunda, terceira, ...] = modulo.licoes;

  test('as lições são liberadas uma a uma', () {
    expect(modulo.situacao(primeira, {}), SituacaoLicao.atual);
    expect(modulo.situacao(segunda, {}), SituacaoLicao.bloqueada);

    final concluidas = {primeira.id};
    expect(modulo.situacao(primeira, concluidas), SituacaoLicao.concluida);
    expect(modulo.situacao(segunda, concluidas), SituacaoLicao.atual);
    expect(modulo.situacao(terceira, concluidas), SituacaoLicao.bloqueada);

    final todas = {for (final licao in modulo.licoes) licao.id};
    expect(modulo.licaoAtual(todas), isNull);
  });

  test('toda lição tem identificador único, páginas e fonte', () {
    final licoes = [for (final modulo in trilhaInicial) ...modulo.licoes];
    expect({for (final licao in licoes) licao.id}, hasLength(licoes.length));
    for (final licao in licoes) {
      expect(licao.paginas, isNotEmpty, reason: licao.id);
      expect(licao.fonte, isNotEmpty, reason: licao.id);
    }
  });

  test('o progresso é de cada conta e não se repete', () async {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    final contas = ContasRepositorio(banco);
    final progresso = ProgressoRepositorio(banco);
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

    await progresso.concluir(ana.id, primeira);
    await progresso.concluir(ana.id, primeira);

    expect(await progresso.concluidas(ana.id), {primeira.id});
    expect(await progresso.concluidas(bia.id), isEmpty);
  });

  test('atualizar da versão 2 mantém a conta e aceita progresso', () async {
    final pasta = Directory.systemTemp.createTempSync('fittrilha');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = File('${pasta.path}/teste.sqlite');

    // A versão 3 só acrescentou uma tabela: sem ela, é a versão 2.
    final antes = Banco(NativeDatabase(arquivo));
    await ContasRepositorio(antes)
        .criar(nome: 'Ana', email: 'ana@email.com', senha: 'senha-a1');
    await antes.customStatement('DROP TABLE licoes_concluidas');
    await antes.customStatement('PRAGMA user_version = 2');
    await antes.close();

    final depois = Banco(NativeDatabase(arquivo));
    final ana = (await ContasRepositorio(depois).contaAtual())!;
    final progresso = ProgressoRepositorio(depois);
    await progresso.concluir(ana.id, primeira);
    final concluidas = await progresso.concluidas(ana.id);
    await depois.close();

    expect(ana.nome, 'Ana');
    expect(concluidas, {primeira.id});
  });
}
