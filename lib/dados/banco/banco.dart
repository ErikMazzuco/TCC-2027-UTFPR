import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../protetor_senha.dart';

part 'banco.g.dart';

/// Contas criadas neste aparelho. A senha nunca é gravada, só o hash dela.
@DataClassName('LinhaUsuario')
class Usuarios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get email => text().unique()();
  BlobColumn get hashSenha => blob()();
  BlobColumn get salSenha => blob()();
  TextColumn get esquemaSenha => textEnum<EsquemaSenha>()();
  DateTimeColumn get criadoEm => dateTime().withDefault(currentDateAndTime)();
}

/// Quem está conectado. Tem no máximo uma linha, sempre com id 1.
@DataClassName('LinhaSessao')
class Sessoes extends Table {
  IntColumn get id => integer().check(const CustomExpression<bool>('id = 1'))();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Usuarios, Sessoes])
class Banco extends _$Banco {
  Banco([QueryExecutor? conexao]) : super(conexao ?? _abrir());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // O SQLite só respeita as chaves estrangeiras se isto estiver ligado.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  static QueryExecutor _abrir() {
    return driftDatabase(
      name: 'fittrilha',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}
