import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../dominio/conquista.dart';
import '../../dominio/preferencia_tema.dart';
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

  /// Registro do consentimento informado (LGPD, Art. 8º, § 2º).
  DateTimeColumn get consentimentoLgpdEm => dateTime().nullable()();

  /// Versão do Aviso de Privacidade aceita pela pessoa.
  TextColumn get versaoPrivacidade => text().nullable()();

  /// Usuário da conta online (Supabase). Nulo em conta só deste aparelho.
  TextColumn get idNuvem => text().nullable().unique()();

  /// Última edição do perfil (nome, foto, redes ou consentimento). Na junção
  /// com a nuvem vale a mais recente. Nulo: nunca editado depois de criado.
  DateTimeColumn get perfilAtualizadoEm => dateTime().nullable()();

  /// Valor de [perfilAtualizadoEm] já enviado à nuvem. Diferente dele: falta
  /// enviar.
  DateTimeColumn get perfilEnviadoEm => dateTime().nullable()();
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

/// Etapas concluídas da trilha: lições e desafios (#25), pelo identificador.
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

/// Desempenho consolidado nos quizzes. A chave composta (usuarioId, quiz)
/// impede registros duplicados ao refazer o quiz (Seção 3.2.6 do TCC).
@DataClassName('LinhaResultadoQuiz')
class ResultadosQuiz extends Table {
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  TextColumn get quiz => text()();
  IntColumn get melhorAcertos => integer()();
  IntColumn get totalPerguntas => integer()();
  IntColumn get tentativas => integer()();
  BoolColumn get aprovado => boolean()();
  DateTimeColumn get atualizadoEm =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {usuarioId, quiz};
}

/// Preferências locais do aplicativo neste aparelho (sempre id 1).
@DataClassName('LinhaConfiguracaoApp')
class ConfiguracoesApp extends Table {
  IntColumn get id => integer().check(const CustomExpression<bool>('id = 1'))();
  BoolColumn get onboardingConcluido =>
      boolean().withDefault(const Constant(false))();

  /// Tema escolhido no Perfil (#56).
  TextColumn get tema => textEnum<PreferenciaTema>().withDefault(
    Constant(PreferenciaTema.automatico.name),
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Usuarios,
    Sessoes,
    RedesSociais,
    ConquistasObtidas,
    LicoesConcluidas,
    ResultadosQuiz,
    ConfiguracoesApp,
  ],
)
class Banco extends _$Banco {
  Banco([QueryExecutor? conexao]) : super(conexao ?? _abrir());

  @override
  int get schemaVersion => 7;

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
      // Versão 4: desempenho consolidado nos quizzes.
      if (de < 4) await migrador.createTable(resultadosQuiz);
      // Versão 5: onboarding e registro de consentimento LGPD.
      if (de < 5) {
        await migrador.createTable(configuracoesApp);
        await migrador.addColumn(usuarios, usuarios.consentimentoLgpdEm);
        await migrador.addColumn(usuarios, usuarios.versaoPrivacidade);
      }
      // Versão 6: conta online (Supabase) e controle do envio do perfil.
      if (de < 6) {
        // addColumn não aceita UNIQUE no SQLite: o índice vem à parte.
        await customStatement('ALTER TABLE usuarios ADD COLUMN id_nuvem TEXT');
        await customStatement(
          'CREATE UNIQUE INDEX usuarios_id_nuvem ON usuarios (id_nuvem)',
        );
        await migrador.addColumn(usuarios, usuarios.perfilAtualizadoEm);
        await migrador.addColumn(usuarios, usuarios.perfilEnviadoEm);
      }
      // Versão 7: tema escolhido no Perfil (#56). Quem vem de antes da
      // versão 5 já ganhou a tabela inteira, com a coluna, no passo acima.
      if (de >= 5 && de < 7) {
        await migrador.addColumn(configuracoesApp, configuracoesApp.tema);
      }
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
