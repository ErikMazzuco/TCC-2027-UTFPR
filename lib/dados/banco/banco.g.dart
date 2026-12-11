// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $UsuariosTable extends Usuarios
    with TableInfo<$UsuariosTable, LinhaUsuario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _hashSenhaMeta = const VerificationMeta(
    'hashSenha',
  );
  @override
  late final GeneratedColumn<Uint8List> hashSenha = GeneratedColumn<Uint8List>(
    'hash_senha',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _salSenhaMeta = const VerificationMeta(
    'salSenha',
  );
  @override
  late final GeneratedColumn<Uint8List> salSenha = GeneratedColumn<Uint8List>(
    'sal_senha',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EsquemaSenha, String>
  esquemaSenha = GeneratedColumn<String>(
    'esquema_senha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EsquemaSenha>($UsuariosTable.$converteresquemaSenha);
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    email,
    hashSenha,
    salSenha,
    esquemaSenha,
    criadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaUsuario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('hash_senha')) {
      context.handle(
        _hashSenhaMeta,
        hashSenha.isAcceptableOrUnknown(data['hash_senha']!, _hashSenhaMeta),
      );
    } else if (isInserting) {
      context.missing(_hashSenhaMeta);
    }
    if (data.containsKey('sal_senha')) {
      context.handle(
        _salSenhaMeta,
        salSenha.isAcceptableOrUnknown(data['sal_senha']!, _salSenhaMeta),
      );
    } else if (isInserting) {
      context.missing(_salSenhaMeta);
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LinhaUsuario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaUsuario(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      hashSenha: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}hash_senha'],
      )!,
      salSenha: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}sal_senha'],
      )!,
      esquemaSenha: $UsuariosTable.$converteresquemaSenha.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}esquema_senha'],
        )!,
      ),
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $UsuariosTable createAlias(String alias) {
    return $UsuariosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EsquemaSenha, String, String>
  $converteresquemaSenha = const EnumNameConverter<EsquemaSenha>(
    EsquemaSenha.values,
  );
}

class LinhaUsuario extends DataClass implements Insertable<LinhaUsuario> {
  final int id;
  final String nome;
  final String email;
  final Uint8List hashSenha;
  final Uint8List salSenha;
  final EsquemaSenha esquemaSenha;
  final DateTime criadoEm;
  const LinhaUsuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.hashSenha,
    required this.salSenha,
    required this.esquemaSenha,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['email'] = Variable<String>(email);
    map['hash_senha'] = Variable<Uint8List>(hashSenha);
    map['sal_senha'] = Variable<Uint8List>(salSenha);
    {
      map['esquema_senha'] = Variable<String>(
        $UsuariosTable.$converteresquemaSenha.toSql(esquemaSenha),
      );
    }
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  UsuariosCompanion toCompanion(bool nullToAbsent) {
    return UsuariosCompanion(
      id: Value(id),
      nome: Value(nome),
      email: Value(email),
      hashSenha: Value(hashSenha),
      salSenha: Value(salSenha),
      esquemaSenha: Value(esquemaSenha),
      criadoEm: Value(criadoEm),
    );
  }

  factory LinhaUsuario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaUsuario(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      email: serializer.fromJson<String>(json['email']),
      hashSenha: serializer.fromJson<Uint8List>(json['hashSenha']),
      salSenha: serializer.fromJson<Uint8List>(json['salSenha']),
      esquemaSenha: $UsuariosTable.$converteresquemaSenha.fromJson(
        serializer.fromJson<String>(json['esquemaSenha']),
      ),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'email': serializer.toJson<String>(email),
      'hashSenha': serializer.toJson<Uint8List>(hashSenha),
      'salSenha': serializer.toJson<Uint8List>(salSenha),
      'esquemaSenha': serializer.toJson<String>(
        $UsuariosTable.$converteresquemaSenha.toJson(esquemaSenha),
      ),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  LinhaUsuario copyWith({
    int? id,
    String? nome,
    String? email,
    Uint8List? hashSenha,
    Uint8List? salSenha,
    EsquemaSenha? esquemaSenha,
    DateTime? criadoEm,
  }) => LinhaUsuario(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    email: email ?? this.email,
    hashSenha: hashSenha ?? this.hashSenha,
    salSenha: salSenha ?? this.salSenha,
    esquemaSenha: esquemaSenha ?? this.esquemaSenha,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  LinhaUsuario copyWithCompanion(UsuariosCompanion data) {
    return LinhaUsuario(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      email: data.email.present ? data.email.value : this.email,
      hashSenha: data.hashSenha.present ? data.hashSenha.value : this.hashSenha,
      salSenha: data.salSenha.present ? data.salSenha.value : this.salSenha,
      esquemaSenha: data.esquemaSenha.present
          ? data.esquemaSenha.value
          : this.esquemaSenha,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaUsuario(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('email: $email, ')
          ..write('hashSenha: $hashSenha, ')
          ..write('salSenha: $salSenha, ')
          ..write('esquemaSenha: $esquemaSenha, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    email,
    $driftBlobEquality.hash(hashSenha),
    $driftBlobEquality.hash(salSenha),
    esquemaSenha,
    criadoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaUsuario &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.email == this.email &&
          $driftBlobEquality.equals(other.hashSenha, this.hashSenha) &&
          $driftBlobEquality.equals(other.salSenha, this.salSenha) &&
          other.esquemaSenha == this.esquemaSenha &&
          other.criadoEm == this.criadoEm);
}

class UsuariosCompanion extends UpdateCompanion<LinhaUsuario> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> email;
  final Value<Uint8List> hashSenha;
  final Value<Uint8List> salSenha;
  final Value<EsquemaSenha> esquemaSenha;
  final Value<DateTime> criadoEm;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.email = const Value.absent(),
    this.hashSenha = const Value.absent(),
    this.salSenha = const Value.absent(),
    this.esquemaSenha = const Value.absent(),
    this.criadoEm = const Value.absent(),
  });
  UsuariosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String email,
    required Uint8List hashSenha,
    required Uint8List salSenha,
    required EsquemaSenha esquemaSenha,
    this.criadoEm = const Value.absent(),
  }) : nome = Value(nome),
       email = Value(email),
       hashSenha = Value(hashSenha),
       salSenha = Value(salSenha),
       esquemaSenha = Value(esquemaSenha);
  static Insertable<LinhaUsuario> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? email,
    Expression<Uint8List>? hashSenha,
    Expression<Uint8List>? salSenha,
    Expression<String>? esquemaSenha,
    Expression<DateTime>? criadoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (email != null) 'email': email,
      if (hashSenha != null) 'hash_senha': hashSenha,
      if (salSenha != null) 'sal_senha': salSenha,
      if (esquemaSenha != null) 'esquema_senha': esquemaSenha,
      if (criadoEm != null) 'criado_em': criadoEm,
    });
  }

  UsuariosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? email,
    Value<Uint8List>? hashSenha,
    Value<Uint8List>? salSenha,
    Value<EsquemaSenha>? esquemaSenha,
    Value<DateTime>? criadoEm,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      hashSenha: hashSenha ?? this.hashSenha,
      salSenha: salSenha ?? this.salSenha,
      esquemaSenha: esquemaSenha ?? this.esquemaSenha,
      criadoEm: criadoEm ?? this.criadoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (hashSenha.present) {
      map['hash_senha'] = Variable<Uint8List>(hashSenha.value);
    }
    if (salSenha.present) {
      map['sal_senha'] = Variable<Uint8List>(salSenha.value);
    }
    if (esquemaSenha.present) {
      map['esquema_senha'] = Variable<String>(
        $UsuariosTable.$converteresquemaSenha.toSql(esquemaSenha.value),
      );
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('email: $email, ')
          ..write('hashSenha: $hashSenha, ')
          ..write('salSenha: $salSenha, ')
          ..write('esquemaSenha: $esquemaSenha, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }
}

class $SessoesTable extends Sessoes with TableInfo<$SessoesTable, LinhaSessao> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('id = 1'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuarios (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, usuarioId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaSessao> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LinhaSessao map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaSessao(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
    );
  }

  @override
  $SessoesTable createAlias(String alias) {
    return $SessoesTable(attachedDatabase, alias);
  }
}

class LinhaSessao extends DataClass implements Insertable<LinhaSessao> {
  final int id;
  final int usuarioId;
  const LinhaSessao({required this.id, required this.usuarioId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    return map;
  }

  SessoesCompanion toCompanion(bool nullToAbsent) {
    return SessoesCompanion(id: Value(id), usuarioId: Value(usuarioId));
  }

  factory LinhaSessao.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaSessao(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
    };
  }

  LinhaSessao copyWith({int? id, int? usuarioId}) =>
      LinhaSessao(id: id ?? this.id, usuarioId: usuarioId ?? this.usuarioId);
  LinhaSessao copyWithCompanion(SessoesCompanion data) {
    return LinhaSessao(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaSessao(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, usuarioId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaSessao &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId);
}

class SessoesCompanion extends UpdateCompanion<LinhaSessao> {
  final Value<int> id;
  final Value<int> usuarioId;
  const SessoesCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
  });
  SessoesCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
  }) : usuarioId = Value(usuarioId);
  static Insertable<LinhaSessao> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
    });
  }

  SessoesCompanion copyWith({Value<int>? id, Value<int>? usuarioId}) {
    return SessoesCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessoesCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId')
          ..write(')'))
        .toString();
  }
}

abstract class _$Banco extends GeneratedDatabase {
  _$Banco(QueryExecutor e) : super(e);
  $BancoManager get managers => $BancoManager(this);
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $SessoesTable sessoes = $SessoesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [usuarios, sessoes];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessoes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UsuariosTableCreateCompanionBuilder = UsuariosCompanion Function({
  Value<int> id,
  required String nome,
  required String email,
  required Uint8List hashSenha,
  required Uint8List salSenha,
  required EsquemaSenha esquemaSenha,
  Value<DateTime> criadoEm,
});
typedef $$UsuariosTableUpdateCompanionBuilder = UsuariosCompanion Function({
  Value<int> id,
  Value<String> nome,
  Value<String> email,
  Value<Uint8List> hashSenha,
  Value<Uint8List> salSenha,
  Value<EsquemaSenha> esquemaSenha,
  Value<DateTime> criadoEm,
});

final class $$UsuariosTableReferences
    extends BaseReferences<_$Banco, $UsuariosTable, LinhaUsuario> {
  $$UsuariosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessoesTable, List<LinhaSessao>>
  _sessoesRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.sessoes,
    aliasName: 'usuarios__id__sessoes__usuario_id',
  );

  $$SessoesTableProcessedTableManager get sessoesRefs {
    final manager = $$SessoesTableTableManager(
      $_db,
      $_db.sessoes,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessoesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsuariosTableFilterComposer extends Composer<_$Banco, $UsuariosTable> {
  $$UsuariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get hashSenha => $composableBuilder(
    column: $table.hashSenha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get salSenha => $composableBuilder(
    column: $table.salSenha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EsquemaSenha, EsquemaSenha, String>
  get esquemaSenha => $composableBuilder(
    column: $table.esquemaSenha,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessoesRefs(
    Expression<bool> Function($$SessoesTableFilterComposer f) f,
  ) {
    final $$SessoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessoes,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessoesTableFilterComposer(
            $db: $db,
            $table: $db.sessoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableOrderingComposer
    extends Composer<_$Banco, $UsuariosTable> {
  $$UsuariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get hashSenha => $composableBuilder(
    column: $table.hashSenha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get salSenha => $composableBuilder(
    column: $table.salSenha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get esquemaSenha => $composableBuilder(
    column: $table.esquemaSenha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsuariosTableAnnotationComposer
    extends Composer<_$Banco, $UsuariosTable> {
  $$UsuariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<Uint8List> get hashSenha =>
      $composableBuilder(column: $table.hashSenha, builder: (column) => column);

  GeneratedColumn<Uint8List> get salSenha =>
      $composableBuilder(column: $table.salSenha, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EsquemaSenha, String> get esquemaSenha =>
      $composableBuilder(
        column: $table.esquemaSenha,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  Expression<T> sessoesRefs<T extends Object>(
    Expression<T> Function($$SessoesTableAnnotationComposer a) f,
  ) {
    final $$SessoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessoes,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessoesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $UsuariosTable,
          LinhaUsuario,
          $$UsuariosTableFilterComposer,
          $$UsuariosTableOrderingComposer,
          $$UsuariosTableAnnotationComposer,
          $$UsuariosTableCreateCompanionBuilder,
          $$UsuariosTableUpdateCompanionBuilder,
          (LinhaUsuario, $$UsuariosTableReferences),
          LinhaUsuario,
          PrefetchHooks Function({bool sessoesRefs})
        > {
  $$UsuariosTableTableManager(_$Banco db, $UsuariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<Uint8List> hashSenha = const Value.absent(),
                Value<Uint8List> salSenha = const Value.absent(),
                Value<EsquemaSenha> esquemaSenha = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                nome: nome,
                email: email,
                hashSenha: hashSenha,
                salSenha: salSenha,
                esquemaSenha: esquemaSenha,
                criadoEm: criadoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required String email,
                required Uint8List hashSenha,
                required Uint8List salSenha,
                required EsquemaSenha esquemaSenha,
                Value<DateTime> criadoEm = const Value.absent(),
              }) => UsuariosCompanion.insert(
                id: id,
                nome: nome,
                email: email,
                hashSenha: hashSenha,
                salSenha: salSenha,
                esquemaSenha: esquemaSenha,
                criadoEm: criadoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosTable, LinhaUsuario>(table),
                  $$UsuariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessoesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (sessoesRefs) db.sessoes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessoesRefs)
                    await $_getPrefetchedDataByColumns<
                      LinhaUsuario,
                      $UsuariosTable,
                      LinhaSessao,
                      $SessoesTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsuariosTableReferences
                          ._sessoesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UsuariosTableReferences(db, table, p0).sessoesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'usuario_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UsuariosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $UsuariosTable,
      LinhaUsuario,
      $$UsuariosTableFilterComposer,
      $$UsuariosTableOrderingComposer,
      $$UsuariosTableAnnotationComposer,
      $$UsuariosTableCreateCompanionBuilder,
      $$UsuariosTableUpdateCompanionBuilder,
      (LinhaUsuario, $$UsuariosTableReferences),
      LinhaUsuario,
      PrefetchHooks Function({bool sessoesRefs})
    >;
typedef $$SessoesTableCreateCompanionBuilder = SessoesCompanion Function({
  Value<int> id,
  required int usuarioId,
});
typedef $$SessoesTableUpdateCompanionBuilder = SessoesCompanion Function({
  Value<int> id,
  Value<int> usuarioId,
});

final class $$SessoesTableReferences
    extends BaseReferences<_$Banco, $SessoesTable, LinhaSessao> {
  $$SessoesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$Banco db) =>
      db.usuarios.createAlias('sessoes__usuario_id__usuarios__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessoesTableFilterComposer extends Composer<_$Banco, $SessoesTable> {
  $$SessoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessoesTableOrderingComposer extends Composer<_$Banco, $SessoesTable> {
  $$SessoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessoesTableAnnotationComposer
    extends Composer<_$Banco, $SessoesTable> {
  $$SessoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessoesTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $SessoesTable,
          LinhaSessao,
          $$SessoesTableFilterComposer,
          $$SessoesTableOrderingComposer,
          $$SessoesTableAnnotationComposer,
          $$SessoesTableCreateCompanionBuilder,
          $$SessoesTableUpdateCompanionBuilder,
          (LinhaSessao, $$SessoesTableReferences),
          LinhaSessao,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$SessoesTableTableManager(_$Banco db, $SessoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> usuarioId = const Value.absent(),
          }) => SessoesCompanion(id: id, usuarioId: usuarioId),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int usuarioId,
          }) => SessoesCompanion.insert(id: id, usuarioId: usuarioId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessoesTable, LinhaSessao>(table),
                  $$SessoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.usuarioId,
                        referencedTable: $$SessoesTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$SessoesTableReferences
                            ._usuarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessoesTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $SessoesTable,
      LinhaSessao,
      $$SessoesTableFilterComposer,
      $$SessoesTableOrderingComposer,
      $$SessoesTableAnnotationComposer,
      $$SessoesTableCreateCompanionBuilder,
      $$SessoesTableUpdateCompanionBuilder,
      (LinhaSessao, $$SessoesTableReferences),
      LinhaSessao,
      PrefetchHooks Function({bool usuarioId})
    >;

class $BancoManager {
  final _$Banco _db;
  $BancoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$SessoesTableTableManager get sessoes =>
      $$SessoesTableTableManager(_db, _db.sessoes);
}
