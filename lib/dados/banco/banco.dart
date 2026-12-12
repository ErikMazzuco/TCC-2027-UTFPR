import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../dominio/conquista.dart';
import '../../dominio/rede_social.dart';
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

  /// PNG quadrado já reduzido. Nulo quando a pessoa não escolheu foto.
  BlobColumn get foto => blob().nullable()();
}

@DataClassName('LinhaRede')
class RedesSociais extends Table {
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  TextColumn get rede => textEnum<RedeSocial>()();
  TextColumn get link => text()();

  @override
  Set<Column<Object>> get primaryKey => {usuarioId, rede};
}

@DataClassName('LinhaConquista')
class ConquistasObtidas extends Table {
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  TextColumn get conquista => textEnum<Conquista>()();
  DateTimeColumn get obtidaEm => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {usuarioId, conquista};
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

@DataClassName('LinhaLicaoConcluida')
class LicoesConcluidas extends Table {
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  TextColumn get licao => text()();
  DateTimeColumn get concluidaEm =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {usuarioId, licao};
}

@DriftDatabase(
  tables: [
    Usuarios,
    Sessoes,
    RedesSociais,
    ConquistasObtidas,
    LicoesConcluidas,
  ],
)
class Banco extends _$Banco {
  Banco([QueryExecutor? conexao]) : super(conexao ?? _abrir());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrador, de, para) async {
      // Versão 2: perfil com foto e redes sociais, e troféus.
      if (de < 2) {
        await migrador.addColumn(usuarios, usuarios.foto);
        await migrador.createTable(redesSociais);
        await migrador.createTable(conquistasObtidas);
      }
      // Versão 3: progresso nas lições.
      if (de < 3) await migrador.createTable(licoesConcluidas);
    },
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
