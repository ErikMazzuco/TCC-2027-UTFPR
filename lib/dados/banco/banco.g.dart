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
  static const VerificationMeta _fotoMeta = const VerificationMeta('foto');
  @override
  late final GeneratedColumn<Uint8List> foto = GeneratedColumn<Uint8List>(
    'foto',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consentimentoLgpdEmMeta =
      const VerificationMeta('consentimentoLgpdEm');
  @override
  late final GeneratedColumn<DateTime> consentimentoLgpdEm =
      GeneratedColumn<DateTime>(
        'consentimento_lgpd_em',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _versaoPrivacidadeMeta = const VerificationMeta(
    'versaoPrivacidade',
  );
  @override
  late final GeneratedColumn<String> versaoPrivacidade =
      GeneratedColumn<String>(
        'versao_privacidade',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _idNuvemMeta = const VerificationMeta(
    'idNuvem',
  );
  @override
  late final GeneratedColumn<String> idNuvem = GeneratedColumn<String>(
    'id_nuvem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _perfilAtualizadoEmMeta =
      const VerificationMeta('perfilAtualizadoEm');
  @override
  late final GeneratedColumn<DateTime> perfilAtualizadoEm =
      GeneratedColumn<DateTime>(
        'perfil_atualizado_em',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _perfilEnviadoEmMeta = const VerificationMeta(
    'perfilEnviadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> perfilEnviadoEm =
      GeneratedColumn<DateTime>(
        'perfil_enviado_em',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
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
    foto,
    consentimentoLgpdEm,
    versaoPrivacidade,
    idNuvem,
    perfilAtualizadoEm,
    perfilEnviadoEm,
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
    if (data.containsKey('foto')) {
      context.handle(
        _fotoMeta,
        foto.isAcceptableOrUnknown(data['foto']!, _fotoMeta),
      );
    }
    if (data.containsKey('consentimento_lgpd_em')) {
      context.handle(
        _consentimentoLgpdEmMeta,
        consentimentoLgpdEm.isAcceptableOrUnknown(
          data['consentimento_lgpd_em']!,
          _consentimentoLgpdEmMeta,
        ),
      );
    }
    if (data.containsKey('versao_privacidade')) {
      context.handle(
        _versaoPrivacidadeMeta,
        versaoPrivacidade.isAcceptableOrUnknown(
          data['versao_privacidade']!,
          _versaoPrivacidadeMeta,
        ),
      );
    }
    if (data.containsKey('id_nuvem')) {
      context.handle(
        _idNuvemMeta,
        idNuvem.isAcceptableOrUnknown(data['id_nuvem']!, _idNuvemMeta),
      );
    }
    if (data.containsKey('perfil_atualizado_em')) {
      context.handle(
        _perfilAtualizadoEmMeta,
        perfilAtualizadoEm.isAcceptableOrUnknown(
          data['perfil_atualizado_em']!,
          _perfilAtualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('perfil_enviado_em')) {
      context.handle(
        _perfilEnviadoEmMeta,
        perfilEnviadoEm.isAcceptableOrUnknown(
          data['perfil_enviado_em']!,
          _perfilEnviadoEmMeta,
        ),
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
      foto: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}foto'],
      ),
      consentimentoLgpdEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consentimento_lgpd_em'],
      ),
      versaoPrivacidade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}versao_privacidade'],
      ),
      idNuvem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_nuvem'],
      ),
      perfilAtualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}perfil_atualizado_em'],
      ),
      perfilEnviadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}perfil_enviado_em'],
      ),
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

  /// PNG quadrado já reduzido. Nulo quando a pessoa não escolheu foto.
  final Uint8List? foto;

  /// Registro do consentimento informado (LGPD, Art. 8º, § 2º).
  final DateTime? consentimentoLgpdEm;

  /// Versão do Aviso de Privacidade aceita pela pessoa.
  final String? versaoPrivacidade;

  /// Usuário da conta online (Supabase). Nulo em conta só deste aparelho.
  final String? idNuvem;

  /// Última edição do perfil (nome, foto, redes ou consentimento). Na junção
  /// com a nuvem vale a mais recente. Nulo: nunca editado depois de criado.
  final DateTime? perfilAtualizadoEm;

  /// Valor de [perfilAtualizadoEm] já enviado à nuvem. Diferente dele: falta
  /// enviar.
  final DateTime? perfilEnviadoEm;
  const LinhaUsuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.hashSenha,
    required this.salSenha,
    required this.esquemaSenha,
    required this.criadoEm,
    this.foto,
    this.consentimentoLgpdEm,
    this.versaoPrivacidade,
    this.idNuvem,
    this.perfilAtualizadoEm,
    this.perfilEnviadoEm,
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
    if (!nullToAbsent || foto != null) {
      map['foto'] = Variable<Uint8List>(foto);
    }
    if (!nullToAbsent || consentimentoLgpdEm != null) {
      map['consentimento_lgpd_em'] = Variable<DateTime>(consentimentoLgpdEm);
    }
    if (!nullToAbsent || versaoPrivacidade != null) {
      map['versao_privacidade'] = Variable<String>(versaoPrivacidade);
    }
    if (!nullToAbsent || idNuvem != null) {
      map['id_nuvem'] = Variable<String>(idNuvem);
    }
    if (!nullToAbsent || perfilAtualizadoEm != null) {
      map['perfil_atualizado_em'] = Variable<DateTime>(perfilAtualizadoEm);
    }
    if (!nullToAbsent || perfilEnviadoEm != null) {
      map['perfil_enviado_em'] = Variable<DateTime>(perfilEnviadoEm);
    }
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
      foto: foto == null && nullToAbsent ? const Value.absent() : Value(foto),
      consentimentoLgpdEm: consentimentoLgpdEm == null && nullToAbsent
          ? const Value.absent()
          : Value(consentimentoLgpdEm),
      versaoPrivacidade: versaoPrivacidade == null && nullToAbsent
          ? const Value.absent()
          : Value(versaoPrivacidade),
      idNuvem: idNuvem == null && nullToAbsent
          ? const Value.absent()
          : Value(idNuvem),
      perfilAtualizadoEm: perfilAtualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(perfilAtualizadoEm),
      perfilEnviadoEm: perfilEnviadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(perfilEnviadoEm),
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
      foto: serializer.fromJson<Uint8List?>(json['foto']),
      consentimentoLgpdEm: serializer.fromJson<DateTime?>(
        json['consentimentoLgpdEm'],
      ),
      versaoPrivacidade: serializer.fromJson<String?>(
        json['versaoPrivacidade'],
      ),
      idNuvem: serializer.fromJson<String?>(json['idNuvem']),
      perfilAtualizadoEm: serializer.fromJson<DateTime?>(
        json['perfilAtualizadoEm'],
      ),
      perfilEnviadoEm: serializer.fromJson<DateTime?>(json['perfilEnviadoEm']),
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
      'foto': serializer.toJson<Uint8List?>(foto),
      'consentimentoLgpdEm': serializer.toJson<DateTime?>(consentimentoLgpdEm),
      'versaoPrivacidade': serializer.toJson<String?>(versaoPrivacidade),
      'idNuvem': serializer.toJson<String?>(idNuvem),
      'perfilAtualizadoEm': serializer.toJson<DateTime?>(perfilAtualizadoEm),
      'perfilEnviadoEm': serializer.toJson<DateTime?>(perfilEnviadoEm),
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
    Value<Uint8List?> foto = const Value.absent(),
    Value<DateTime?> consentimentoLgpdEm = const Value.absent(),
    Value<String?> versaoPrivacidade = const Value.absent(),
    Value<String?> idNuvem = const Value.absent(),
    Value<DateTime?> perfilAtualizadoEm = const Value.absent(),
    Value<DateTime?> perfilEnviadoEm = const Value.absent(),
  }) => LinhaUsuario(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    email: email ?? this.email,
    hashSenha: hashSenha ?? this.hashSenha,
    salSenha: salSenha ?? this.salSenha,
    esquemaSenha: esquemaSenha ?? this.esquemaSenha,
    criadoEm: criadoEm ?? this.criadoEm,
    foto: foto.present ? foto.value : this.foto,
    consentimentoLgpdEm: consentimentoLgpdEm.present
        ? consentimentoLgpdEm.value
        : this.consentimentoLgpdEm,
    versaoPrivacidade: versaoPrivacidade.present
        ? versaoPrivacidade.value
        : this.versaoPrivacidade,
    idNuvem: idNuvem.present ? idNuvem.value : this.idNuvem,
    perfilAtualizadoEm: perfilAtualizadoEm.present
        ? perfilAtualizadoEm.value
        : this.perfilAtualizadoEm,
    perfilEnviadoEm: perfilEnviadoEm.present
        ? perfilEnviadoEm.value
        : this.perfilEnviadoEm,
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
      foto: data.foto.present ? data.foto.value : this.foto,
      consentimentoLgpdEm: data.consentimentoLgpdEm.present
          ? data.consentimentoLgpdEm.value
          : this.consentimentoLgpdEm,
      versaoPrivacidade: data.versaoPrivacidade.present
          ? data.versaoPrivacidade.value
          : this.versaoPrivacidade,
      idNuvem: data.idNuvem.present ? data.idNuvem.value : this.idNuvem,
      perfilAtualizadoEm: data.perfilAtualizadoEm.present
          ? data.perfilAtualizadoEm.value
          : this.perfilAtualizadoEm,
      perfilEnviadoEm: data.perfilEnviadoEm.present
          ? data.perfilEnviadoEm.value
          : this.perfilEnviadoEm,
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
          ..write('criadoEm: $criadoEm, ')
          ..write('foto: $foto, ')
          ..write('consentimentoLgpdEm: $consentimentoLgpdEm, ')
          ..write('versaoPrivacidade: $versaoPrivacidade, ')
          ..write('idNuvem: $idNuvem, ')
          ..write('perfilAtualizadoEm: $perfilAtualizadoEm, ')
          ..write('perfilEnviadoEm: $perfilEnviadoEm')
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
    $driftBlobEquality.hash(foto),
    consentimentoLgpdEm,
    versaoPrivacidade,
    idNuvem,
    perfilAtualizadoEm,
    perfilEnviadoEm,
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
          other.criadoEm == this.criadoEm &&
          $driftBlobEquality.equals(other.foto, this.foto) &&
          other.consentimentoLgpdEm == this.consentimentoLgpdEm &&
          other.versaoPrivacidade == this.versaoPrivacidade &&
          other.idNuvem == this.idNuvem &&
          other.perfilAtualizadoEm == this.perfilAtualizadoEm &&
          other.perfilEnviadoEm == this.perfilEnviadoEm);
}

class UsuariosCompanion extends UpdateCompanion<LinhaUsuario> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> email;
  final Value<Uint8List> hashSenha;
  final Value<Uint8List> salSenha;
  final Value<EsquemaSenha> esquemaSenha;
  final Value<DateTime> criadoEm;
  final Value<Uint8List?> foto;
  final Value<DateTime?> consentimentoLgpdEm;
  final Value<String?> versaoPrivacidade;
  final Value<String?> idNuvem;
  final Value<DateTime?> perfilAtualizadoEm;
  final Value<DateTime?> perfilEnviadoEm;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.email = const Value.absent(),
    this.hashSenha = const Value.absent(),
    this.salSenha = const Value.absent(),
    this.esquemaSenha = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.foto = const Value.absent(),
    this.consentimentoLgpdEm = const Value.absent(),
    this.versaoPrivacidade = const Value.absent(),
    this.idNuvem = const Value.absent(),
    this.perfilAtualizadoEm = const Value.absent(),
    this.perfilEnviadoEm = const Value.absent(),
  });
  UsuariosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String email,
    required Uint8List hashSenha,
    required Uint8List salSenha,
    required EsquemaSenha esquemaSenha,
    this.criadoEm = const Value.absent(),
    this.foto = const Value.absent(),
    this.consentimentoLgpdEm = const Value.absent(),
    this.versaoPrivacidade = const Value.absent(),
    this.idNuvem = const Value.absent(),
    this.perfilAtualizadoEm = const Value.absent(),
    this.perfilEnviadoEm = const Value.absent(),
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
    Expression<Uint8List>? foto,
    Expression<DateTime>? consentimentoLgpdEm,
    Expression<String>? versaoPrivacidade,
    Expression<String>? idNuvem,
    Expression<DateTime>? perfilAtualizadoEm,
    Expression<DateTime>? perfilEnviadoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (email != null) 'email': email,
      if (hashSenha != null) 'hash_senha': hashSenha,
      if (salSenha != null) 'sal_senha': salSenha,
      if (esquemaSenha != null) 'esquema_senha': esquemaSenha,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (foto != null) 'foto': foto,
      if (consentimentoLgpdEm != null)
        'consentimento_lgpd_em': consentimentoLgpdEm,
      if (versaoPrivacidade != null) 'versao_privacidade': versaoPrivacidade,
      if (idNuvem != null) 'id_nuvem': idNuvem,
      if (perfilAtualizadoEm != null)
        'perfil_atualizado_em': perfilAtualizadoEm,
      if (perfilEnviadoEm != null) 'perfil_enviado_em': perfilEnviadoEm,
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
    Value<Uint8List?>? foto,
    Value<DateTime?>? consentimentoLgpdEm,
    Value<String?>? versaoPrivacidade,
    Value<String?>? idNuvem,
    Value<DateTime?>? perfilAtualizadoEm,
    Value<DateTime?>? perfilEnviadoEm,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      hashSenha: hashSenha ?? this.hashSenha,
      salSenha: salSenha ?? this.salSenha,
      esquemaSenha: esquemaSenha ?? this.esquemaSenha,
      criadoEm: criadoEm ?? this.criadoEm,
      foto: foto ?? this.foto,
      consentimentoLgpdEm: consentimentoLgpdEm ?? this.consentimentoLgpdEm,
      versaoPrivacidade: versaoPrivacidade ?? this.versaoPrivacidade,
      idNuvem: idNuvem ?? this.idNuvem,
      perfilAtualizadoEm: perfilAtualizadoEm ?? this.perfilAtualizadoEm,
      perfilEnviadoEm: perfilEnviadoEm ?? this.perfilEnviadoEm,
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
    if (foto.present) {
      map['foto'] = Variable<Uint8List>(foto.value);
    }
    if (consentimentoLgpdEm.present) {
      map['consentimento_lgpd_em'] = Variable<DateTime>(
        consentimentoLgpdEm.value,
      );
    }
    if (versaoPrivacidade.present) {
      map['versao_privacidade'] = Variable<String>(versaoPrivacidade.value);
    }
    if (idNuvem.present) {
      map['id_nuvem'] = Variable<String>(idNuvem.value);
    }
    if (perfilAtualizadoEm.present) {
      map['perfil_atualizado_em'] = Variable<DateTime>(
        perfilAtualizadoEm.value,
      );
    }
    if (perfilEnviadoEm.present) {
      map['perfil_enviado_em'] = Variable<DateTime>(perfilEnviadoEm.value);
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
          ..write('criadoEm: $criadoEm, ')
          ..write('foto: $foto, ')
          ..write('consentimentoLgpdEm: $consentimentoLgpdEm, ')
          ..write('versaoPrivacidade: $versaoPrivacidade, ')
          ..write('idNuvem: $idNuvem, ')
          ..write('perfilAtualizadoEm: $perfilAtualizadoEm, ')
          ..write('perfilEnviadoEm: $perfilEnviadoEm')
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

class $RedesSociaisTable extends RedesSociais
    with TableInfo<$RedesSociaisTable, LinhaRede> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RedesSociaisTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<RedeSocial, String> rede =
      GeneratedColumn<String>(
        'rede',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RedeSocial>($RedesSociaisTable.$converterrede);
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [usuarioId, rede, link];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'redes_sociais';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaRede> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    } else if (isInserting) {
      context.missing(_linkMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {usuarioId, rede};
  @override
  LinhaRede map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaRede(
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      rede: $RedesSociaisTable.$converterrede.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rede'],
        )!,
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      )!,
    );
  }

  @override
  $RedesSociaisTable createAlias(String alias) {
    return $RedesSociaisTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RedeSocial, String, String> $converterrede =
      const EnumNameConverter<RedeSocial>(RedeSocial.values);
}

class LinhaRede extends DataClass implements Insertable<LinhaRede> {
  final int usuarioId;
  final RedeSocial rede;
  final String link;
  const LinhaRede({
    required this.usuarioId,
    required this.rede,
    required this.link,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usuario_id'] = Variable<int>(usuarioId);
    {
      map['rede'] = Variable<String>(
        $RedesSociaisTable.$converterrede.toSql(rede),
      );
    }
    map['link'] = Variable<String>(link);
    return map;
  }

  RedesSociaisCompanion toCompanion(bool nullToAbsent) {
    return RedesSociaisCompanion(
      usuarioId: Value(usuarioId),
      rede: Value(rede),
      link: Value(link),
    );
  }

  factory LinhaRede.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaRede(
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      rede: $RedesSociaisTable.$converterrede.fromJson(
        serializer.fromJson<String>(json['rede']),
      ),
      link: serializer.fromJson<String>(json['link']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usuarioId': serializer.toJson<int>(usuarioId),
      'rede': serializer.toJson<String>(
        $RedesSociaisTable.$converterrede.toJson(rede),
      ),
      'link': serializer.toJson<String>(link),
    };
  }

  LinhaRede copyWith({int? usuarioId, RedeSocial? rede, String? link}) =>
      LinhaRede(
        usuarioId: usuarioId ?? this.usuarioId,
        rede: rede ?? this.rede,
        link: link ?? this.link,
      );
  LinhaRede copyWithCompanion(RedesSociaisCompanion data) {
    return LinhaRede(
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      rede: data.rede.present ? data.rede.value : this.rede,
      link: data.link.present ? data.link.value : this.link,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaRede(')
          ..write('usuarioId: $usuarioId, ')
          ..write('rede: $rede, ')
          ..write('link: $link')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(usuarioId, rede, link);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaRede &&
          other.usuarioId == this.usuarioId &&
          other.rede == this.rede &&
          other.link == this.link);
}

class RedesSociaisCompanion extends UpdateCompanion<LinhaRede> {
  final Value<int> usuarioId;
  final Value<RedeSocial> rede;
  final Value<String> link;
  final Value<int> rowid;
  const RedesSociaisCompanion({
    this.usuarioId = const Value.absent(),
    this.rede = const Value.absent(),
    this.link = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RedesSociaisCompanion.insert({
    required int usuarioId,
    required RedeSocial rede,
    required String link,
    this.rowid = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       rede = Value(rede),
       link = Value(link);
  static Insertable<LinhaRede> custom({
    Expression<int>? usuarioId,
    Expression<String>? rede,
    Expression<String>? link,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (rede != null) 'rede': rede,
      if (link != null) 'link': link,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RedesSociaisCompanion copyWith({
    Value<int>? usuarioId,
    Value<RedeSocial>? rede,
    Value<String>? link,
    Value<int>? rowid,
  }) {
    return RedesSociaisCompanion(
      usuarioId: usuarioId ?? this.usuarioId,
      rede: rede ?? this.rede,
      link: link ?? this.link,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (rede.present) {
      map['rede'] = Variable<String>(
        $RedesSociaisTable.$converterrede.toSql(rede.value),
      );
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RedesSociaisCompanion(')
          ..write('usuarioId: $usuarioId, ')
          ..write('rede: $rede, ')
          ..write('link: $link, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConquistasObtidasTable extends ConquistasObtidas
    with TableInfo<$ConquistasObtidasTable, LinhaConquista> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConquistasObtidasTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<Conquista, String> conquista =
      GeneratedColumn<String>(
        'conquista',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Conquista>($ConquistasObtidasTable.$converterconquista);
  static const VerificationMeta _obtidaEmMeta = const VerificationMeta(
    'obtidaEm',
  );
  @override
  late final GeneratedColumn<DateTime> obtidaEm = GeneratedColumn<DateTime>(
    'obtida_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [usuarioId, conquista, obtidaEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conquistas_obtidas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaConquista> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('obtida_em')) {
      context.handle(
        _obtidaEmMeta,
        obtidaEm.isAcceptableOrUnknown(data['obtida_em']!, _obtidaEmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {usuarioId, conquista};
  @override
  LinhaConquista map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaConquista(
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      conquista: $ConquistasObtidasTable.$converterconquista.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}conquista'],
        )!,
      ),
      obtidaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}obtida_em'],
      )!,
    );
  }

  @override
  $ConquistasObtidasTable createAlias(String alias) {
    return $ConquistasObtidasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Conquista, String, String> $converterconquista =
      const EnumNameConverter<Conquista>(Conquista.values);
}

class LinhaConquista extends DataClass implements Insertable<LinhaConquista> {
  final int usuarioId;
  final Conquista conquista;
  final DateTime obtidaEm;
  const LinhaConquista({
    required this.usuarioId,
    required this.conquista,
    required this.obtidaEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usuario_id'] = Variable<int>(usuarioId);
    {
      map['conquista'] = Variable<String>(
        $ConquistasObtidasTable.$converterconquista.toSql(conquista),
      );
    }
    map['obtida_em'] = Variable<DateTime>(obtidaEm);
    return map;
  }

  ConquistasObtidasCompanion toCompanion(bool nullToAbsent) {
    return ConquistasObtidasCompanion(
      usuarioId: Value(usuarioId),
      conquista: Value(conquista),
      obtidaEm: Value(obtidaEm),
    );
  }

  factory LinhaConquista.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaConquista(
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      conquista: $ConquistasObtidasTable.$converterconquista.fromJson(
        serializer.fromJson<String>(json['conquista']),
      ),
      obtidaEm: serializer.fromJson<DateTime>(json['obtidaEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usuarioId': serializer.toJson<int>(usuarioId),
      'conquista': serializer.toJson<String>(
        $ConquistasObtidasTable.$converterconquista.toJson(conquista),
      ),
      'obtidaEm': serializer.toJson<DateTime>(obtidaEm),
    };
  }

  LinhaConquista copyWith({
    int? usuarioId,
    Conquista? conquista,
    DateTime? obtidaEm,
  }) => LinhaConquista(
    usuarioId: usuarioId ?? this.usuarioId,
    conquista: conquista ?? this.conquista,
    obtidaEm: obtidaEm ?? this.obtidaEm,
  );
  LinhaConquista copyWithCompanion(ConquistasObtidasCompanion data) {
    return LinhaConquista(
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      conquista: data.conquista.present ? data.conquista.value : this.conquista,
      obtidaEm: data.obtidaEm.present ? data.obtidaEm.value : this.obtidaEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaConquista(')
          ..write('usuarioId: $usuarioId, ')
          ..write('conquista: $conquista, ')
          ..write('obtidaEm: $obtidaEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(usuarioId, conquista, obtidaEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaConquista &&
          other.usuarioId == this.usuarioId &&
          other.conquista == this.conquista &&
          other.obtidaEm == this.obtidaEm);
}

class ConquistasObtidasCompanion extends UpdateCompanion<LinhaConquista> {
  final Value<int> usuarioId;
  final Value<Conquista> conquista;
  final Value<DateTime> obtidaEm;
  final Value<int> rowid;
  const ConquistasObtidasCompanion({
    this.usuarioId = const Value.absent(),
    this.conquista = const Value.absent(),
    this.obtidaEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConquistasObtidasCompanion.insert({
    required int usuarioId,
    required Conquista conquista,
    this.obtidaEm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       conquista = Value(conquista);
  static Insertable<LinhaConquista> custom({
    Expression<int>? usuarioId,
    Expression<String>? conquista,
    Expression<DateTime>? obtidaEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (conquista != null) 'conquista': conquista,
      if (obtidaEm != null) 'obtida_em': obtidaEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConquistasObtidasCompanion copyWith({
    Value<int>? usuarioId,
    Value<Conquista>? conquista,
    Value<DateTime>? obtidaEm,
    Value<int>? rowid,
  }) {
    return ConquistasObtidasCompanion(
      usuarioId: usuarioId ?? this.usuarioId,
      conquista: conquista ?? this.conquista,
      obtidaEm: obtidaEm ?? this.obtidaEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (conquista.present) {
      map['conquista'] = Variable<String>(
        $ConquistasObtidasTable.$converterconquista.toSql(conquista.value),
      );
    }
    if (obtidaEm.present) {
      map['obtida_em'] = Variable<DateTime>(obtidaEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConquistasObtidasCompanion(')
          ..write('usuarioId: $usuarioId, ')
          ..write('conquista: $conquista, ')
          ..write('obtidaEm: $obtidaEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LicoesConcluidasTable extends LicoesConcluidas
    with TableInfo<$LicoesConcluidasTable, LinhaLicaoConcluida> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LicoesConcluidasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _licaoMeta = const VerificationMeta('licao');
  @override
  late final GeneratedColumn<String> licao = GeneratedColumn<String>(
    'licao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _concluidaEmMeta = const VerificationMeta(
    'concluidaEm',
  );
  @override
  late final GeneratedColumn<DateTime> concluidaEm = GeneratedColumn<DateTime>(
    'concluida_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [usuarioId, licao, concluidaEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'licoes_concluidas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaLicaoConcluida> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('licao')) {
      context.handle(
        _licaoMeta,
        licao.isAcceptableOrUnknown(data['licao']!, _licaoMeta),
      );
    } else if (isInserting) {
      context.missing(_licaoMeta);
    }
    if (data.containsKey('concluida_em')) {
      context.handle(
        _concluidaEmMeta,
        concluidaEm.isAcceptableOrUnknown(
          data['concluida_em']!,
          _concluidaEmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {usuarioId, licao};
  @override
  LinhaLicaoConcluida map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaLicaoConcluida(
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      licao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licao'],
      )!,
      concluidaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}concluida_em'],
      )!,
    );
  }

  @override
  $LicoesConcluidasTable createAlias(String alias) {
    return $LicoesConcluidasTable(attachedDatabase, alias);
  }
}

class LinhaLicaoConcluida extends DataClass
    implements Insertable<LinhaLicaoConcluida> {
  final int usuarioId;
  final String licao;
  final DateTime concluidaEm;
  const LinhaLicaoConcluida({
    required this.usuarioId,
    required this.licao,
    required this.concluidaEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usuario_id'] = Variable<int>(usuarioId);
    map['licao'] = Variable<String>(licao);
    map['concluida_em'] = Variable<DateTime>(concluidaEm);
    return map;
  }

  LicoesConcluidasCompanion toCompanion(bool nullToAbsent) {
    return LicoesConcluidasCompanion(
      usuarioId: Value(usuarioId),
      licao: Value(licao),
      concluidaEm: Value(concluidaEm),
    );
  }

  factory LinhaLicaoConcluida.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaLicaoConcluida(
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      licao: serializer.fromJson<String>(json['licao']),
      concluidaEm: serializer.fromJson<DateTime>(json['concluidaEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usuarioId': serializer.toJson<int>(usuarioId),
      'licao': serializer.toJson<String>(licao),
      'concluidaEm': serializer.toJson<DateTime>(concluidaEm),
    };
  }

  LinhaLicaoConcluida copyWith({
    int? usuarioId,
    String? licao,
    DateTime? concluidaEm,
  }) => LinhaLicaoConcluida(
    usuarioId: usuarioId ?? this.usuarioId,
    licao: licao ?? this.licao,
    concluidaEm: concluidaEm ?? this.concluidaEm,
  );
  LinhaLicaoConcluida copyWithCompanion(LicoesConcluidasCompanion data) {
    return LinhaLicaoConcluida(
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      licao: data.licao.present ? data.licao.value : this.licao,
      concluidaEm: data.concluidaEm.present
          ? data.concluidaEm.value
          : this.concluidaEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaLicaoConcluida(')
          ..write('usuarioId: $usuarioId, ')
          ..write('licao: $licao, ')
          ..write('concluidaEm: $concluidaEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(usuarioId, licao, concluidaEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaLicaoConcluida &&
          other.usuarioId == this.usuarioId &&
          other.licao == this.licao &&
          other.concluidaEm == this.concluidaEm);
}

class LicoesConcluidasCompanion extends UpdateCompanion<LinhaLicaoConcluida> {
  final Value<int> usuarioId;
  final Value<String> licao;
  final Value<DateTime> concluidaEm;
  final Value<int> rowid;
  const LicoesConcluidasCompanion({
    this.usuarioId = const Value.absent(),
    this.licao = const Value.absent(),
    this.concluidaEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LicoesConcluidasCompanion.insert({
    required int usuarioId,
    required String licao,
    this.concluidaEm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       licao = Value(licao);
  static Insertable<LinhaLicaoConcluida> custom({
    Expression<int>? usuarioId,
    Expression<String>? licao,
    Expression<DateTime>? concluidaEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (licao != null) 'licao': licao,
      if (concluidaEm != null) 'concluida_em': concluidaEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LicoesConcluidasCompanion copyWith({
    Value<int>? usuarioId,
    Value<String>? licao,
    Value<DateTime>? concluidaEm,
    Value<int>? rowid,
  }) {
    return LicoesConcluidasCompanion(
      usuarioId: usuarioId ?? this.usuarioId,
      licao: licao ?? this.licao,
      concluidaEm: concluidaEm ?? this.concluidaEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (licao.present) {
      map['licao'] = Variable<String>(licao.value);
    }
    if (concluidaEm.present) {
      map['concluida_em'] = Variable<DateTime>(concluidaEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LicoesConcluidasCompanion(')
          ..write('usuarioId: $usuarioId, ')
          ..write('licao: $licao, ')
          ..write('concluidaEm: $concluidaEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResultadosQuizTable extends ResultadosQuiz
    with TableInfo<$ResultadosQuizTable, LinhaResultadoQuiz> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResultadosQuizTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _quizMeta = const VerificationMeta('quiz');
  @override
  late final GeneratedColumn<String> quiz = GeneratedColumn<String>(
    'quiz',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _melhorAcertosMeta = const VerificationMeta(
    'melhorAcertos',
  );
  @override
  late final GeneratedColumn<int> melhorAcertos = GeneratedColumn<int>(
    'melhor_acertos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPerguntasMeta = const VerificationMeta(
    'totalPerguntas',
  );
  @override
  late final GeneratedColumn<int> totalPerguntas = GeneratedColumn<int>(
    'total_perguntas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tentativasMeta = const VerificationMeta(
    'tentativas',
  );
  @override
  late final GeneratedColumn<int> tentativas = GeneratedColumn<int>(
    'tentativas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aprovadoMeta = const VerificationMeta(
    'aprovado',
  );
  @override
  late final GeneratedColumn<bool> aprovado = GeneratedColumn<bool>(
    'aprovado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aprovado" IN (0, 1))',
    ),
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    usuarioId,
    quiz,
    melhorAcertos,
    totalPerguntas,
    tentativas,
    aprovado,
    atualizadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resultados_quiz';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaResultadoQuiz> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('quiz')) {
      context.handle(
        _quizMeta,
        quiz.isAcceptableOrUnknown(data['quiz']!, _quizMeta),
      );
    } else if (isInserting) {
      context.missing(_quizMeta);
    }
    if (data.containsKey('melhor_acertos')) {
      context.handle(
        _melhorAcertosMeta,
        melhorAcertos.isAcceptableOrUnknown(
          data['melhor_acertos']!,
          _melhorAcertosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_melhorAcertosMeta);
    }
    if (data.containsKey('total_perguntas')) {
      context.handle(
        _totalPerguntasMeta,
        totalPerguntas.isAcceptableOrUnknown(
          data['total_perguntas']!,
          _totalPerguntasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalPerguntasMeta);
    }
    if (data.containsKey('tentativas')) {
      context.handle(
        _tentativasMeta,
        tentativas.isAcceptableOrUnknown(data['tentativas']!, _tentativasMeta),
      );
    } else if (isInserting) {
      context.missing(_tentativasMeta);
    }
    if (data.containsKey('aprovado')) {
      context.handle(
        _aprovadoMeta,
        aprovado.isAcceptableOrUnknown(data['aprovado']!, _aprovadoMeta),
      );
    } else if (isInserting) {
      context.missing(_aprovadoMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {usuarioId, quiz};
  @override
  LinhaResultadoQuiz map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaResultadoQuiz(
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      quiz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quiz'],
      )!,
      melhorAcertos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}melhor_acertos'],
      )!,
      totalPerguntas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_perguntas'],
      )!,
      tentativas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tentativas'],
      )!,
      aprovado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aprovado'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
    );
  }

  @override
  $ResultadosQuizTable createAlias(String alias) {
    return $ResultadosQuizTable(attachedDatabase, alias);
  }
}

class LinhaResultadoQuiz extends DataClass
    implements Insertable<LinhaResultadoQuiz> {
  final int usuarioId;
  final String quiz;
  final int melhorAcertos;
  final int totalPerguntas;
  final int tentativas;
  final bool aprovado;
  final DateTime atualizadoEm;
  const LinhaResultadoQuiz({
    required this.usuarioId,
    required this.quiz,
    required this.melhorAcertos,
    required this.totalPerguntas,
    required this.tentativas,
    required this.aprovado,
    required this.atualizadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usuario_id'] = Variable<int>(usuarioId);
    map['quiz'] = Variable<String>(quiz);
    map['melhor_acertos'] = Variable<int>(melhorAcertos);
    map['total_perguntas'] = Variable<int>(totalPerguntas);
    map['tentativas'] = Variable<int>(tentativas);
    map['aprovado'] = Variable<bool>(aprovado);
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    return map;
  }

  ResultadosQuizCompanion toCompanion(bool nullToAbsent) {
    return ResultadosQuizCompanion(
      usuarioId: Value(usuarioId),
      quiz: Value(quiz),
      melhorAcertos: Value(melhorAcertos),
      totalPerguntas: Value(totalPerguntas),
      tentativas: Value(tentativas),
      aprovado: Value(aprovado),
      atualizadoEm: Value(atualizadoEm),
    );
  }

  factory LinhaResultadoQuiz.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaResultadoQuiz(
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      quiz: serializer.fromJson<String>(json['quiz']),
      melhorAcertos: serializer.fromJson<int>(json['melhorAcertos']),
      totalPerguntas: serializer.fromJson<int>(json['totalPerguntas']),
      tentativas: serializer.fromJson<int>(json['tentativas']),
      aprovado: serializer.fromJson<bool>(json['aprovado']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usuarioId': serializer.toJson<int>(usuarioId),
      'quiz': serializer.toJson<String>(quiz),
      'melhorAcertos': serializer.toJson<int>(melhorAcertos),
      'totalPerguntas': serializer.toJson<int>(totalPerguntas),
      'tentativas': serializer.toJson<int>(tentativas),
      'aprovado': serializer.toJson<bool>(aprovado),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
    };
  }

  LinhaResultadoQuiz copyWith({
    int? usuarioId,
    String? quiz,
    int? melhorAcertos,
    int? totalPerguntas,
    int? tentativas,
    bool? aprovado,
    DateTime? atualizadoEm,
  }) => LinhaResultadoQuiz(
    usuarioId: usuarioId ?? this.usuarioId,
    quiz: quiz ?? this.quiz,
    melhorAcertos: melhorAcertos ?? this.melhorAcertos,
    totalPerguntas: totalPerguntas ?? this.totalPerguntas,
    tentativas: tentativas ?? this.tentativas,
    aprovado: aprovado ?? this.aprovado,
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
  );
  LinhaResultadoQuiz copyWithCompanion(ResultadosQuizCompanion data) {
    return LinhaResultadoQuiz(
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      quiz: data.quiz.present ? data.quiz.value : this.quiz,
      melhorAcertos: data.melhorAcertos.present
          ? data.melhorAcertos.value
          : this.melhorAcertos,
      totalPerguntas: data.totalPerguntas.present
          ? data.totalPerguntas.value
          : this.totalPerguntas,
      tentativas: data.tentativas.present
          ? data.tentativas.value
          : this.tentativas,
      aprovado: data.aprovado.present ? data.aprovado.value : this.aprovado,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaResultadoQuiz(')
          ..write('usuarioId: $usuarioId, ')
          ..write('quiz: $quiz, ')
          ..write('melhorAcertos: $melhorAcertos, ')
          ..write('totalPerguntas: $totalPerguntas, ')
          ..write('tentativas: $tentativas, ')
          ..write('aprovado: $aprovado, ')
          ..write('atualizadoEm: $atualizadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    usuarioId,
    quiz,
    melhorAcertos,
    totalPerguntas,
    tentativas,
    aprovado,
    atualizadoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaResultadoQuiz &&
          other.usuarioId == this.usuarioId &&
          other.quiz == this.quiz &&
          other.melhorAcertos == this.melhorAcertos &&
          other.totalPerguntas == this.totalPerguntas &&
          other.tentativas == this.tentativas &&
          other.aprovado == this.aprovado &&
          other.atualizadoEm == this.atualizadoEm);
}

class ResultadosQuizCompanion extends UpdateCompanion<LinhaResultadoQuiz> {
  final Value<int> usuarioId;
  final Value<String> quiz;
  final Value<int> melhorAcertos;
  final Value<int> totalPerguntas;
  final Value<int> tentativas;
  final Value<bool> aprovado;
  final Value<DateTime> atualizadoEm;
  final Value<int> rowid;
  const ResultadosQuizCompanion({
    this.usuarioId = const Value.absent(),
    this.quiz = const Value.absent(),
    this.melhorAcertos = const Value.absent(),
    this.totalPerguntas = const Value.absent(),
    this.tentativas = const Value.absent(),
    this.aprovado = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResultadosQuizCompanion.insert({
    required int usuarioId,
    required String quiz,
    required int melhorAcertos,
    required int totalPerguntas,
    required int tentativas,
    required bool aprovado,
    this.atualizadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       quiz = Value(quiz),
       melhorAcertos = Value(melhorAcertos),
       totalPerguntas = Value(totalPerguntas),
       tentativas = Value(tentativas),
       aprovado = Value(aprovado);
  static Insertable<LinhaResultadoQuiz> custom({
    Expression<int>? usuarioId,
    Expression<String>? quiz,
    Expression<int>? melhorAcertos,
    Expression<int>? totalPerguntas,
    Expression<int>? tentativas,
    Expression<bool>? aprovado,
    Expression<DateTime>? atualizadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (quiz != null) 'quiz': quiz,
      if (melhorAcertos != null) 'melhor_acertos': melhorAcertos,
      if (totalPerguntas != null) 'total_perguntas': totalPerguntas,
      if (tentativas != null) 'tentativas': tentativas,
      if (aprovado != null) 'aprovado': aprovado,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResultadosQuizCompanion copyWith({
    Value<int>? usuarioId,
    Value<String>? quiz,
    Value<int>? melhorAcertos,
    Value<int>? totalPerguntas,
    Value<int>? tentativas,
    Value<bool>? aprovado,
    Value<DateTime>? atualizadoEm,
    Value<int>? rowid,
  }) {
    return ResultadosQuizCompanion(
      usuarioId: usuarioId ?? this.usuarioId,
      quiz: quiz ?? this.quiz,
      melhorAcertos: melhorAcertos ?? this.melhorAcertos,
      totalPerguntas: totalPerguntas ?? this.totalPerguntas,
      tentativas: tentativas ?? this.tentativas,
      aprovado: aprovado ?? this.aprovado,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (quiz.present) {
      map['quiz'] = Variable<String>(quiz.value);
    }
    if (melhorAcertos.present) {
      map['melhor_acertos'] = Variable<int>(melhorAcertos.value);
    }
    if (totalPerguntas.present) {
      map['total_perguntas'] = Variable<int>(totalPerguntas.value);
    }
    if (tentativas.present) {
      map['tentativas'] = Variable<int>(tentativas.value);
    }
    if (aprovado.present) {
      map['aprovado'] = Variable<bool>(aprovado.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResultadosQuizCompanion(')
          ..write('usuarioId: $usuarioId, ')
          ..write('quiz: $quiz, ')
          ..write('melhorAcertos: $melhorAcertos, ')
          ..write('totalPerguntas: $totalPerguntas, ')
          ..write('tentativas: $tentativas, ')
          ..write('aprovado: $aprovado, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConfiguracoesAppTable extends ConfiguracoesApp
    with TableInfo<$ConfiguracoesAppTable, LinhaConfiguracaoApp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfiguracoesAppTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _onboardingConcluidoMeta =
      const VerificationMeta('onboardingConcluido');
  @override
  late final GeneratedColumn<bool> onboardingConcluido = GeneratedColumn<bool>(
    'onboarding_concluido',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_concluido" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PreferenciaTema, String> tema =
      GeneratedColumn<String>(
        'tema',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PreferenciaTema.automatico.name),
      ).withConverter<PreferenciaTema>($ConfiguracoesAppTable.$convertertema);
  @override
  List<GeneratedColumn> get $columns => [id, onboardingConcluido, tema];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'configuracoes_app';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaConfiguracaoApp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('onboarding_concluido')) {
      context.handle(
        _onboardingConcluidoMeta,
        onboardingConcluido.isAcceptableOrUnknown(
          data['onboarding_concluido']!,
          _onboardingConcluidoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LinhaConfiguracaoApp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaConfiguracaoApp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      onboardingConcluido: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_concluido'],
      )!,
      tema: $ConfiguracoesAppTable.$convertertema.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tema'],
        )!,
      ),
    );
  }

  @override
  $ConfiguracoesAppTable createAlias(String alias) {
    return $ConfiguracoesAppTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PreferenciaTema, String, String> $convertertema =
      const EnumNameConverter<PreferenciaTema>(PreferenciaTema.values);
}

class LinhaConfiguracaoApp extends DataClass
    implements Insertable<LinhaConfiguracaoApp> {
  final int id;
  final bool onboardingConcluido;

  /// Tema escolhido no Perfil (#56).
  final PreferenciaTema tema;
  const LinhaConfiguracaoApp({
    required this.id,
    required this.onboardingConcluido,
    required this.tema,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['onboarding_concluido'] = Variable<bool>(onboardingConcluido);
    {
      map['tema'] = Variable<String>(
        $ConfiguracoesAppTable.$convertertema.toSql(tema),
      );
    }
    return map;
  }

  ConfiguracoesAppCompanion toCompanion(bool nullToAbsent) {
    return ConfiguracoesAppCompanion(
      id: Value(id),
      onboardingConcluido: Value(onboardingConcluido),
      tema: Value(tema),
    );
  }

  factory LinhaConfiguracaoApp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaConfiguracaoApp(
      id: serializer.fromJson<int>(json['id']),
      onboardingConcluido: serializer.fromJson<bool>(
        json['onboardingConcluido'],
      ),
      tema: $ConfiguracoesAppTable.$convertertema.fromJson(
        serializer.fromJson<String>(json['tema']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'onboardingConcluido': serializer.toJson<bool>(onboardingConcluido),
      'tema': serializer.toJson<String>(
        $ConfiguracoesAppTable.$convertertema.toJson(tema),
      ),
    };
  }

  LinhaConfiguracaoApp copyWith({
    int? id,
    bool? onboardingConcluido,
    PreferenciaTema? tema,
  }) => LinhaConfiguracaoApp(
    id: id ?? this.id,
    onboardingConcluido: onboardingConcluido ?? this.onboardingConcluido,
    tema: tema ?? this.tema,
  );
  LinhaConfiguracaoApp copyWithCompanion(ConfiguracoesAppCompanion data) {
    return LinhaConfiguracaoApp(
      id: data.id.present ? data.id.value : this.id,
      onboardingConcluido: data.onboardingConcluido.present
          ? data.onboardingConcluido.value
          : this.onboardingConcluido,
      tema: data.tema.present ? data.tema.value : this.tema,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaConfiguracaoApp(')
          ..write('id: $id, ')
          ..write('onboardingConcluido: $onboardingConcluido, ')
          ..write('tema: $tema')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, onboardingConcluido, tema);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaConfiguracaoApp &&
          other.id == this.id &&
          other.onboardingConcluido == this.onboardingConcluido &&
          other.tema == this.tema);
}

class ConfiguracoesAppCompanion extends UpdateCompanion<LinhaConfiguracaoApp> {
  final Value<int> id;
  final Value<bool> onboardingConcluido;
  final Value<PreferenciaTema> tema;
  const ConfiguracoesAppCompanion({
    this.id = const Value.absent(),
    this.onboardingConcluido = const Value.absent(),
    this.tema = const Value.absent(),
  });
  ConfiguracoesAppCompanion.insert({
    this.id = const Value.absent(),
    this.onboardingConcluido = const Value.absent(),
    this.tema = const Value.absent(),
  });
  static Insertable<LinhaConfiguracaoApp> custom({
    Expression<int>? id,
    Expression<bool>? onboardingConcluido,
    Expression<String>? tema,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (onboardingConcluido != null)
        'onboarding_concluido': onboardingConcluido,
      if (tema != null) 'tema': tema,
    });
  }

  ConfiguracoesAppCompanion copyWith({
    Value<int>? id,
    Value<bool>? onboardingConcluido,
    Value<PreferenciaTema>? tema,
  }) {
    return ConfiguracoesAppCompanion(
      id: id ?? this.id,
      onboardingConcluido: onboardingConcluido ?? this.onboardingConcluido,
      tema: tema ?? this.tema,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (onboardingConcluido.present) {
      map['onboarding_concluido'] = Variable<bool>(onboardingConcluido.value);
    }
    if (tema.present) {
      map['tema'] = Variable<String>(
        $ConfiguracoesAppTable.$convertertema.toSql(tema.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracoesAppCompanion(')
          ..write('id: $id, ')
          ..write('onboardingConcluido: $onboardingConcluido, ')
          ..write('tema: $tema')
          ..write(')'))
        .toString();
  }
}

abstract class _$Banco extends GeneratedDatabase {
  _$Banco(QueryExecutor e) : super(e);
  $BancoManager get managers => $BancoManager(this);
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $SessoesTable sessoes = $SessoesTable(this);
  late final $RedesSociaisTable redesSociais = $RedesSociaisTable(this);
  late final $ConquistasObtidasTable conquistasObtidas =
      $ConquistasObtidasTable(this);
  late final $LicoesConcluidasTable licoesConcluidas = $LicoesConcluidasTable(
    this,
  );
  late final $ResultadosQuizTable resultadosQuiz = $ResultadosQuizTable(this);
  late final $ConfiguracoesAppTable configuracoesApp = $ConfiguracoesAppTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    usuarios,
    sessoes,
    redesSociais,
    conquistasObtidas,
    licoesConcluidas,
    resultadosQuiz,
    configuracoesApp,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessoes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('redes_sociais', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('conquistas_obtidas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('licoes_concluidas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('resultados_quiz', kind: UpdateKind.delete)],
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
  Value<Uint8List?> foto,
  Value<DateTime?> consentimentoLgpdEm,
  Value<String?> versaoPrivacidade,
  Value<String?> idNuvem,
  Value<DateTime?> perfilAtualizadoEm,
  Value<DateTime?> perfilEnviadoEm,
});
typedef $$UsuariosTableUpdateCompanionBuilder = UsuariosCompanion Function({
  Value<int> id,
  Value<String> nome,
  Value<String> email,
  Value<Uint8List> hashSenha,
  Value<Uint8List> salSenha,
  Value<EsquemaSenha> esquemaSenha,
  Value<DateTime> criadoEm,
  Value<Uint8List?> foto,
  Value<DateTime?> consentimentoLgpdEm,
  Value<String?> versaoPrivacidade,
  Value<String?> idNuvem,
  Value<DateTime?> perfilAtualizadoEm,
  Value<DateTime?> perfilEnviadoEm,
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

  static MultiTypedResultKey<$RedesSociaisTable, List<LinhaRede>>
  _redesSociaisRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.redesSociais,
    aliasName: 'usuarios__id__redes_sociais__usuario_id',
  );

  $$RedesSociaisTableProcessedTableManager get redesSociaisRefs {
    final manager = $$RedesSociaisTableTableManager(
      $_db,
      $_db.redesSociais,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_redesSociaisRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConquistasObtidasTable, List<LinhaConquista>>
  _conquistasObtidasRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.conquistasObtidas,
    aliasName: 'usuarios__id__conquistas_obtidas__usuario_id',
  );

  $$ConquistasObtidasTableProcessedTableManager get conquistasObtidasRefs {
    final manager = $$ConquistasObtidasTableTableManager(
      $_db,
      $_db.conquistasObtidas,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _conquistasObtidasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LicoesConcluidasTable, List<LinhaLicaoConcluida>>
  _licoesConcluidasRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.licoesConcluidas,
    aliasName: 'usuarios__id__licoes_concluidas__usuario_id',
  );

  $$LicoesConcluidasTableProcessedTableManager get licoesConcluidasRefs {
    final manager = $$LicoesConcluidasTableTableManager(
      $_db,
      $_db.licoesConcluidas,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _licoesConcluidasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ResultadosQuizTable, List<LinhaResultadoQuiz>>
  _resultadosQuizRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.resultadosQuiz,
    aliasName: 'usuarios__id__resultados_quiz__usuario_id',
  );

  $$ResultadosQuizTableProcessedTableManager get resultadosQuizRefs {
    final manager = $$ResultadosQuizTableTableManager(
      $_db,
      $_db.resultadosQuiz,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_resultadosQuizRefsTable($_db));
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

  ColumnFilters<Uint8List> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get consentimentoLgpdEm => $composableBuilder(
    column: $table.consentimentoLgpdEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versaoPrivacidade => $composableBuilder(
    column: $table.versaoPrivacidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idNuvem => $composableBuilder(
    column: $table.idNuvem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get perfilAtualizadoEm => $composableBuilder(
    column: $table.perfilAtualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get perfilEnviadoEm => $composableBuilder(
    column: $table.perfilEnviadoEm,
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

  Expression<bool> redesSociaisRefs(
    Expression<bool> Function($$RedesSociaisTableFilterComposer f) f,
  ) {
    final $$RedesSociaisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.redesSociais,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RedesSociaisTableFilterComposer(
            $db: $db,
            $table: $db.redesSociais,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> conquistasObtidasRefs(
    Expression<bool> Function($$ConquistasObtidasTableFilterComposer f) f,
  ) {
    final $$ConquistasObtidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conquistasObtidas,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConquistasObtidasTableFilterComposer(
            $db: $db,
            $table: $db.conquistasObtidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> licoesConcluidasRefs(
    Expression<bool> Function($$LicoesConcluidasTableFilterComposer f) f,
  ) {
    final $$LicoesConcluidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.licoesConcluidas,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicoesConcluidasTableFilterComposer(
            $db: $db,
            $table: $db.licoesConcluidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> resultadosQuizRefs(
    Expression<bool> Function($$ResultadosQuizTableFilterComposer f) f,
  ) {
    final $$ResultadosQuizTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.resultadosQuiz,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResultadosQuizTableFilterComposer(
            $db: $db,
            $table: $db.resultadosQuiz,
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

  ColumnOrderings<Uint8List> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consentimentoLgpdEm => $composableBuilder(
    column: $table.consentimentoLgpdEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versaoPrivacidade => $composableBuilder(
    column: $table.versaoPrivacidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idNuvem => $composableBuilder(
    column: $table.idNuvem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get perfilAtualizadoEm => $composableBuilder(
    column: $table.perfilAtualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get perfilEnviadoEm => $composableBuilder(
    column: $table.perfilEnviadoEm,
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

  GeneratedColumn<Uint8List> get foto =>
      $composableBuilder(column: $table.foto, builder: (column) => column);

  GeneratedColumn<DateTime> get consentimentoLgpdEm => $composableBuilder(
    column: $table.consentimentoLgpdEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versaoPrivacidade => $composableBuilder(
    column: $table.versaoPrivacidade,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idNuvem =>
      $composableBuilder(column: $table.idNuvem, builder: (column) => column);

  GeneratedColumn<DateTime> get perfilAtualizadoEm => $composableBuilder(
    column: $table.perfilAtualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get perfilEnviadoEm => $composableBuilder(
    column: $table.perfilEnviadoEm,
    builder: (column) => column,
  );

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

  Expression<T> redesSociaisRefs<T extends Object>(
    Expression<T> Function($$RedesSociaisTableAnnotationComposer a) f,
  ) {
    final $$RedesSociaisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.redesSociais,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RedesSociaisTableAnnotationComposer(
            $db: $db,
            $table: $db.redesSociais,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> conquistasObtidasRefs<T extends Object>(
    Expression<T> Function($$ConquistasObtidasTableAnnotationComposer a) f,
  ) {
    final $$ConquistasObtidasTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.conquistasObtidas,
          getReferencedColumn: (t) => t.usuarioId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ConquistasObtidasTableAnnotationComposer(
                $db: $db,
                $table: $db.conquistasObtidas,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> licoesConcluidasRefs<T extends Object>(
    Expression<T> Function($$LicoesConcluidasTableAnnotationComposer a) f,
  ) {
    final $$LicoesConcluidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.licoesConcluidas,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicoesConcluidasTableAnnotationComposer(
            $db: $db,
            $table: $db.licoesConcluidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> resultadosQuizRefs<T extends Object>(
    Expression<T> Function($$ResultadosQuizTableAnnotationComposer a) f,
  ) {
    final $$ResultadosQuizTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.resultadosQuiz,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResultadosQuizTableAnnotationComposer(
            $db: $db,
            $table: $db.resultadosQuiz,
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
          PrefetchHooks Function({
            bool sessoesRefs,
            bool redesSociaisRefs,
            bool conquistasObtidasRefs,
            bool licoesConcluidasRefs,
            bool resultadosQuizRefs,
          })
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
                Value<Uint8List?> foto = const Value.absent(),
                Value<DateTime?> consentimentoLgpdEm = const Value.absent(),
                Value<String?> versaoPrivacidade = const Value.absent(),
                Value<String?> idNuvem = const Value.absent(),
                Value<DateTime?> perfilAtualizadoEm = const Value.absent(),
                Value<DateTime?> perfilEnviadoEm = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                nome: nome,
                email: email,
                hashSenha: hashSenha,
                salSenha: salSenha,
                esquemaSenha: esquemaSenha,
                criadoEm: criadoEm,
                foto: foto,
                consentimentoLgpdEm: consentimentoLgpdEm,
                versaoPrivacidade: versaoPrivacidade,
                idNuvem: idNuvem,
                perfilAtualizadoEm: perfilAtualizadoEm,
                perfilEnviadoEm: perfilEnviadoEm,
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
                Value<Uint8List?> foto = const Value.absent(),
                Value<DateTime?> consentimentoLgpdEm = const Value.absent(),
                Value<String?> versaoPrivacidade = const Value.absent(),
                Value<String?> idNuvem = const Value.absent(),
                Value<DateTime?> perfilAtualizadoEm = const Value.absent(),
                Value<DateTime?> perfilEnviadoEm = const Value.absent(),
              }) => UsuariosCompanion.insert(
                id: id,
                nome: nome,
                email: email,
                hashSenha: hashSenha,
                salSenha: salSenha,
                esquemaSenha: esquemaSenha,
                criadoEm: criadoEm,
                foto: foto,
                consentimentoLgpdEm: consentimentoLgpdEm,
                versaoPrivacidade: versaoPrivacidade,
                idNuvem: idNuvem,
                perfilAtualizadoEm: perfilAtualizadoEm,
                perfilEnviadoEm: perfilEnviadoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosTable, LinhaUsuario>(table),
                  $$UsuariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessoesRefs = false,
                redesSociaisRefs = false,
                conquistasObtidasRefs = false,
                licoesConcluidasRefs = false,
                resultadosQuizRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessoesRefs) db.sessoes,
                    if (redesSociaisRefs) db.redesSociais,
                    if (conquistasObtidasRefs) db.conquistasObtidas,
                    if (licoesConcluidasRefs) db.licoesConcluidas,
                    if (resultadosQuizRefs) db.resultadosQuiz,
                  ],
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
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).sessoesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (redesSociaisRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaUsuario,
                          $UsuariosTable,
                          LinhaRede,
                          $RedesSociaisTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._redesSociaisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).redesSociaisRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (conquistasObtidasRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaUsuario,
                          $UsuariosTable,
                          LinhaConquista,
                          $ConquistasObtidasTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._conquistasObtidasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).conquistasObtidasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (licoesConcluidasRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaUsuario,
                          $UsuariosTable,
                          LinhaLicaoConcluida,
                          $LicoesConcluidasTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._licoesConcluidasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).licoesConcluidasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (resultadosQuizRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaUsuario,
                          $UsuariosTable,
                          LinhaResultadoQuiz,
                          $ResultadosQuizTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._resultadosQuizRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).resultadosQuizRefs,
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
      PrefetchHooks Function({
        bool sessoesRefs,
        bool redesSociaisRefs,
        bool conquistasObtidasRefs,
        bool licoesConcluidasRefs,
        bool resultadosQuizRefs,
      })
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
typedef $$RedesSociaisTableCreateCompanionBuilder =
    RedesSociaisCompanion Function({
      required int usuarioId,
      required RedeSocial rede,
      required String link,
      Value<int> rowid,
    });
typedef $$RedesSociaisTableUpdateCompanionBuilder =
    RedesSociaisCompanion Function({
      Value<int> usuarioId,
      Value<RedeSocial> rede,
      Value<String> link,
      Value<int> rowid,
    });

final class $$RedesSociaisTableReferences
    extends BaseReferences<_$Banco, $RedesSociaisTable, LinhaRede> {
  $$RedesSociaisTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$Banco db) =>
      db.usuarios.createAlias('redes_sociais__usuario_id__usuarios__id');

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

class $$RedesSociaisTableFilterComposer
    extends Composer<_$Banco, $RedesSociaisTable> {
  $$RedesSociaisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RedeSocial, RedeSocial, String> get rede =>
      $composableBuilder(
        column: $table.rede,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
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

class $$RedesSociaisTableOrderingComposer
    extends Composer<_$Banco, $RedesSociaisTable> {
  $$RedesSociaisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get rede => $composableBuilder(
    column: $table.rede,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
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

class $$RedesSociaisTableAnnotationComposer
    extends Composer<_$Banco, $RedesSociaisTable> {
  $$RedesSociaisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RedeSocial, String> get rede =>
      $composableBuilder(column: $table.rede, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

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

class $$RedesSociaisTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $RedesSociaisTable,
          LinhaRede,
          $$RedesSociaisTableFilterComposer,
          $$RedesSociaisTableOrderingComposer,
          $$RedesSociaisTableAnnotationComposer,
          $$RedesSociaisTableCreateCompanionBuilder,
          $$RedesSociaisTableUpdateCompanionBuilder,
          (LinhaRede, $$RedesSociaisTableReferences),
          LinhaRede,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$RedesSociaisTableTableManager(_$Banco db, $RedesSociaisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RedesSociaisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RedesSociaisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RedesSociaisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> usuarioId = const Value.absent(),
                Value<RedeSocial> rede = const Value.absent(),
                Value<String> link = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RedesSociaisCompanion(
                usuarioId: usuarioId,
                rede: rede,
                link: link,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int usuarioId,
                required RedeSocial rede,
                required String link,
                Value<int> rowid = const Value.absent(),
              }) => RedesSociaisCompanion.insert(
                usuarioId: usuarioId,
                rede: rede,
                link: link,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RedesSociaisTable, LinhaRede>(table),
                  $$RedesSociaisTableReferences(db, table, e),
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
                        referencedTable: $$RedesSociaisTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$RedesSociaisTableReferences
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

typedef $$RedesSociaisTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $RedesSociaisTable,
      LinhaRede,
      $$RedesSociaisTableFilterComposer,
      $$RedesSociaisTableOrderingComposer,
      $$RedesSociaisTableAnnotationComposer,
      $$RedesSociaisTableCreateCompanionBuilder,
      $$RedesSociaisTableUpdateCompanionBuilder,
      (LinhaRede, $$RedesSociaisTableReferences),
      LinhaRede,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$ConquistasObtidasTableCreateCompanionBuilder =
    ConquistasObtidasCompanion Function({
      required int usuarioId,
      required Conquista conquista,
      Value<DateTime> obtidaEm,
      Value<int> rowid,
    });
typedef $$ConquistasObtidasTableUpdateCompanionBuilder =
    ConquistasObtidasCompanion Function({
      Value<int> usuarioId,
      Value<Conquista> conquista,
      Value<DateTime> obtidaEm,
      Value<int> rowid,
    });

final class $$ConquistasObtidasTableReferences
    extends BaseReferences<_$Banco, $ConquistasObtidasTable, LinhaConquista> {
  $$ConquistasObtidasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsuariosTable _usuarioIdTable(_$Banco db) =>
      db.usuarios.createAlias('conquistas_obtidas__usuario_id__usuarios__id');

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

class $$ConquistasObtidasTableFilterComposer
    extends Composer<_$Banco, $ConquistasObtidasTable> {
  $$ConquistasObtidasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Conquista, Conquista, String> get conquista =>
      $composableBuilder(
        column: $table.conquista,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get obtidaEm => $composableBuilder(
    column: $table.obtidaEm,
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

class $$ConquistasObtidasTableOrderingComposer
    extends Composer<_$Banco, $ConquistasObtidasTable> {
  $$ConquistasObtidasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conquista => $composableBuilder(
    column: $table.conquista,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get obtidaEm => $composableBuilder(
    column: $table.obtidaEm,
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

class $$ConquistasObtidasTableAnnotationComposer
    extends Composer<_$Banco, $ConquistasObtidasTable> {
  $$ConquistasObtidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Conquista, String> get conquista =>
      $composableBuilder(column: $table.conquista, builder: (column) => column);

  GeneratedColumn<DateTime> get obtidaEm =>
      $composableBuilder(column: $table.obtidaEm, builder: (column) => column);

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

class $$ConquistasObtidasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ConquistasObtidasTable,
          LinhaConquista,
          $$ConquistasObtidasTableFilterComposer,
          $$ConquistasObtidasTableOrderingComposer,
          $$ConquistasObtidasTableAnnotationComposer,
          $$ConquistasObtidasTableCreateCompanionBuilder,
          $$ConquistasObtidasTableUpdateCompanionBuilder,
          (LinhaConquista, $$ConquistasObtidasTableReferences),
          LinhaConquista,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$ConquistasObtidasTableTableManager(
    _$Banco db,
    $ConquistasObtidasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConquistasObtidasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConquistasObtidasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConquistasObtidasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> usuarioId = const Value.absent(),
                Value<Conquista> conquista = const Value.absent(),
                Value<DateTime> obtidaEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConquistasObtidasCompanion(
                usuarioId: usuarioId,
                conquista: conquista,
                obtidaEm: obtidaEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int usuarioId,
                required Conquista conquista,
                Value<DateTime> obtidaEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConquistasObtidasCompanion.insert(
                usuarioId: usuarioId,
                conquista: conquista,
                obtidaEm: obtidaEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConquistasObtidasTable, LinhaConquista>(table),
                  $$ConquistasObtidasTableReferences(db, table, e),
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
                        referencedTable: $$ConquistasObtidasTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$ConquistasObtidasTableReferences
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

typedef $$ConquistasObtidasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ConquistasObtidasTable,
      LinhaConquista,
      $$ConquistasObtidasTableFilterComposer,
      $$ConquistasObtidasTableOrderingComposer,
      $$ConquistasObtidasTableAnnotationComposer,
      $$ConquistasObtidasTableCreateCompanionBuilder,
      $$ConquistasObtidasTableUpdateCompanionBuilder,
      (LinhaConquista, $$ConquistasObtidasTableReferences),
      LinhaConquista,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$LicoesConcluidasTableCreateCompanionBuilder =
    LicoesConcluidasCompanion Function({
      required int usuarioId,
      required String licao,
      Value<DateTime> concluidaEm,
      Value<int> rowid,
    });
typedef $$LicoesConcluidasTableUpdateCompanionBuilder =
    LicoesConcluidasCompanion Function({
      Value<int> usuarioId,
      Value<String> licao,
      Value<DateTime> concluidaEm,
      Value<int> rowid,
    });

final class $$LicoesConcluidasTableReferences
    extends
        BaseReferences<_$Banco, $LicoesConcluidasTable, LinhaLicaoConcluida> {
  $$LicoesConcluidasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsuariosTable _usuarioIdTable(_$Banco db) =>
      db.usuarios.createAlias('licoes_concluidas__usuario_id__usuarios__id');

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

class $$LicoesConcluidasTableFilterComposer
    extends Composer<_$Banco, $LicoesConcluidasTable> {
  $$LicoesConcluidasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get licao => $composableBuilder(
    column: $table.licao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get concluidaEm => $composableBuilder(
    column: $table.concluidaEm,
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

class $$LicoesConcluidasTableOrderingComposer
    extends Composer<_$Banco, $LicoesConcluidasTable> {
  $$LicoesConcluidasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get licao => $composableBuilder(
    column: $table.licao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get concluidaEm => $composableBuilder(
    column: $table.concluidaEm,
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

class $$LicoesConcluidasTableAnnotationComposer
    extends Composer<_$Banco, $LicoesConcluidasTable> {
  $$LicoesConcluidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get licao =>
      $composableBuilder(column: $table.licao, builder: (column) => column);

  GeneratedColumn<DateTime> get concluidaEm => $composableBuilder(
    column: $table.concluidaEm,
    builder: (column) => column,
  );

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

class $$LicoesConcluidasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $LicoesConcluidasTable,
          LinhaLicaoConcluida,
          $$LicoesConcluidasTableFilterComposer,
          $$LicoesConcluidasTableOrderingComposer,
          $$LicoesConcluidasTableAnnotationComposer,
          $$LicoesConcluidasTableCreateCompanionBuilder,
          $$LicoesConcluidasTableUpdateCompanionBuilder,
          (LinhaLicaoConcluida, $$LicoesConcluidasTableReferences),
          LinhaLicaoConcluida,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$LicoesConcluidasTableTableManager(_$Banco db, $LicoesConcluidasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LicoesConcluidasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LicoesConcluidasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LicoesConcluidasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> usuarioId = const Value.absent(),
                Value<String> licao = const Value.absent(),
                Value<DateTime> concluidaEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LicoesConcluidasCompanion(
                usuarioId: usuarioId,
                licao: licao,
                concluidaEm: concluidaEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int usuarioId,
                required String licao,
                Value<DateTime> concluidaEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LicoesConcluidasCompanion.insert(
                usuarioId: usuarioId,
                licao: licao,
                concluidaEm: concluidaEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LicoesConcluidasTable, LinhaLicaoConcluida>(
                    table,
                  ),
                  $$LicoesConcluidasTableReferences(db, table, e),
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
                        referencedTable: $$LicoesConcluidasTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$LicoesConcluidasTableReferences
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

typedef $$LicoesConcluidasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $LicoesConcluidasTable,
      LinhaLicaoConcluida,
      $$LicoesConcluidasTableFilterComposer,
      $$LicoesConcluidasTableOrderingComposer,
      $$LicoesConcluidasTableAnnotationComposer,
      $$LicoesConcluidasTableCreateCompanionBuilder,
      $$LicoesConcluidasTableUpdateCompanionBuilder,
      (LinhaLicaoConcluida, $$LicoesConcluidasTableReferences),
      LinhaLicaoConcluida,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$ResultadosQuizTableCreateCompanionBuilder =
    ResultadosQuizCompanion Function({
      required int usuarioId,
      required String quiz,
      required int melhorAcertos,
      required int totalPerguntas,
      required int tentativas,
      required bool aprovado,
      Value<DateTime> atualizadoEm,
      Value<int> rowid,
    });
typedef $$ResultadosQuizTableUpdateCompanionBuilder =
    ResultadosQuizCompanion Function({
      Value<int> usuarioId,
      Value<String> quiz,
      Value<int> melhorAcertos,
      Value<int> totalPerguntas,
      Value<int> tentativas,
      Value<bool> aprovado,
      Value<DateTime> atualizadoEm,
      Value<int> rowid,
    });

final class $$ResultadosQuizTableReferences
    extends BaseReferences<_$Banco, $ResultadosQuizTable, LinhaResultadoQuiz> {
  $$ResultadosQuizTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsuariosTable _usuarioIdTable(_$Banco db) =>
      db.usuarios.createAlias('resultados_quiz__usuario_id__usuarios__id');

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

class $$ResultadosQuizTableFilterComposer
    extends Composer<_$Banco, $ResultadosQuizTable> {
  $$ResultadosQuizTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get quiz => $composableBuilder(
    column: $table.quiz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get melhorAcertos => $composableBuilder(
    column: $table.melhorAcertos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPerguntas => $composableBuilder(
    column: $table.totalPerguntas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tentativas => $composableBuilder(
    column: $table.tentativas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aprovado => $composableBuilder(
    column: $table.aprovado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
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

class $$ResultadosQuizTableOrderingComposer
    extends Composer<_$Banco, $ResultadosQuizTable> {
  $$ResultadosQuizTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get quiz => $composableBuilder(
    column: $table.quiz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get melhorAcertos => $composableBuilder(
    column: $table.melhorAcertos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPerguntas => $composableBuilder(
    column: $table.totalPerguntas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tentativas => $composableBuilder(
    column: $table.tentativas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aprovado => $composableBuilder(
    column: $table.aprovado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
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

class $$ResultadosQuizTableAnnotationComposer
    extends Composer<_$Banco, $ResultadosQuizTable> {
  $$ResultadosQuizTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get quiz =>
      $composableBuilder(column: $table.quiz, builder: (column) => column);

  GeneratedColumn<int> get melhorAcertos => $composableBuilder(
    column: $table.melhorAcertos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPerguntas => $composableBuilder(
    column: $table.totalPerguntas,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tentativas => $composableBuilder(
    column: $table.tentativas,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get aprovado =>
      $composableBuilder(column: $table.aprovado, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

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

class $$ResultadosQuizTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ResultadosQuizTable,
          LinhaResultadoQuiz,
          $$ResultadosQuizTableFilterComposer,
          $$ResultadosQuizTableOrderingComposer,
          $$ResultadosQuizTableAnnotationComposer,
          $$ResultadosQuizTableCreateCompanionBuilder,
          $$ResultadosQuizTableUpdateCompanionBuilder,
          (LinhaResultadoQuiz, $$ResultadosQuizTableReferences),
          LinhaResultadoQuiz,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$ResultadosQuizTableTableManager(_$Banco db, $ResultadosQuizTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResultadosQuizTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResultadosQuizTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResultadosQuizTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> usuarioId = const Value.absent(),
                Value<String> quiz = const Value.absent(),
                Value<int> melhorAcertos = const Value.absent(),
                Value<int> totalPerguntas = const Value.absent(),
                Value<int> tentativas = const Value.absent(),
                Value<bool> aprovado = const Value.absent(),
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResultadosQuizCompanion(
                usuarioId: usuarioId,
                quiz: quiz,
                melhorAcertos: melhorAcertos,
                totalPerguntas: totalPerguntas,
                tentativas: tentativas,
                aprovado: aprovado,
                atualizadoEm: atualizadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int usuarioId,
                required String quiz,
                required int melhorAcertos,
                required int totalPerguntas,
                required int tentativas,
                required bool aprovado,
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResultadosQuizCompanion.insert(
                usuarioId: usuarioId,
                quiz: quiz,
                melhorAcertos: melhorAcertos,
                totalPerguntas: totalPerguntas,
                tentativas: tentativas,
                aprovado: aprovado,
                atualizadoEm: atualizadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ResultadosQuizTable, LinhaResultadoQuiz>(table),
                  $$ResultadosQuizTableReferences(db, table, e),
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
                        referencedTable: $$ResultadosQuizTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$ResultadosQuizTableReferences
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

typedef $$ResultadosQuizTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ResultadosQuizTable,
      LinhaResultadoQuiz,
      $$ResultadosQuizTableFilterComposer,
      $$ResultadosQuizTableOrderingComposer,
      $$ResultadosQuizTableAnnotationComposer,
      $$ResultadosQuizTableCreateCompanionBuilder,
      $$ResultadosQuizTableUpdateCompanionBuilder,
      (LinhaResultadoQuiz, $$ResultadosQuizTableReferences),
      LinhaResultadoQuiz,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$ConfiguracoesAppTableCreateCompanionBuilder =
    ConfiguracoesAppCompanion Function({
      Value<int> id,
      Value<bool> onboardingConcluido,
      Value<PreferenciaTema> tema,
    });
typedef $$ConfiguracoesAppTableUpdateCompanionBuilder =
    ConfiguracoesAppCompanion Function({
      Value<int> id,
      Value<bool> onboardingConcluido,
      Value<PreferenciaTema> tema,
    });

class $$ConfiguracoesAppTableFilterComposer
    extends Composer<_$Banco, $ConfiguracoesAppTable> {
  $$ConfiguracoesAppTableFilterComposer({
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

  ColumnFilters<bool> get onboardingConcluido => $composableBuilder(
    column: $table.onboardingConcluido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PreferenciaTema, PreferenciaTema, String>
  get tema => $composableBuilder(
    column: $table.tema,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$ConfiguracoesAppTableOrderingComposer
    extends Composer<_$Banco, $ConfiguracoesAppTable> {
  $$ConfiguracoesAppTableOrderingComposer({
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

  ColumnOrderings<bool> get onboardingConcluido => $composableBuilder(
    column: $table.onboardingConcluido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tema => $composableBuilder(
    column: $table.tema,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfiguracoesAppTableAnnotationComposer
    extends Composer<_$Banco, $ConfiguracoesAppTable> {
  $$ConfiguracoesAppTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get onboardingConcluido => $composableBuilder(
    column: $table.onboardingConcluido,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PreferenciaTema, String> get tema =>
      $composableBuilder(column: $table.tema, builder: (column) => column);
}

class $$ConfiguracoesAppTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ConfiguracoesAppTable,
          LinhaConfiguracaoApp,
          $$ConfiguracoesAppTableFilterComposer,
          $$ConfiguracoesAppTableOrderingComposer,
          $$ConfiguracoesAppTableAnnotationComposer,
          $$ConfiguracoesAppTableCreateCompanionBuilder,
          $$ConfiguracoesAppTableUpdateCompanionBuilder,
          (
            LinhaConfiguracaoApp,
            BaseReferences<
              _$Banco,
              $ConfiguracoesAppTable,
              LinhaConfiguracaoApp
            >,
          ),
          LinhaConfiguracaoApp,
          PrefetchHooks Function()
        > {
  $$ConfiguracoesAppTableTableManager(_$Banco db, $ConfiguracoesAppTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConfiguracoesAppTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConfiguracoesAppTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConfiguracoesAppTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingConcluido = const Value.absent(),
                Value<PreferenciaTema> tema = const Value.absent(),
              }) => ConfiguracoesAppCompanion(
                id: id,
                onboardingConcluido: onboardingConcluido,
                tema: tema,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingConcluido = const Value.absent(),
                Value<PreferenciaTema> tema = const Value.absent(),
              }) => ConfiguracoesAppCompanion.insert(
                id: id,
                onboardingConcluido: onboardingConcluido,
                tema: tema,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConfiguracoesAppTable, LinhaConfiguracaoApp>(
                    table,
                  ),
                  BaseReferences<
                    _$Banco,
                    $ConfiguracoesAppTable,
                    LinhaConfiguracaoApp
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfiguracoesAppTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ConfiguracoesAppTable,
      LinhaConfiguracaoApp,
      $$ConfiguracoesAppTableFilterComposer,
      $$ConfiguracoesAppTableOrderingComposer,
      $$ConfiguracoesAppTableAnnotationComposer,
      $$ConfiguracoesAppTableCreateCompanionBuilder,
      $$ConfiguracoesAppTableUpdateCompanionBuilder,
      (
        LinhaConfiguracaoApp,
        BaseReferences<_$Banco, $ConfiguracoesAppTable, LinhaConfiguracaoApp>,
      ),
      LinhaConfiguracaoApp,
      PrefetchHooks Function()
    >;

class $BancoManager {
  final _$Banco _db;
  $BancoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$SessoesTableTableManager get sessoes =>
      $$SessoesTableTableManager(_db, _db.sessoes);
  $$RedesSociaisTableTableManager get redesSociais =>
      $$RedesSociaisTableTableManager(_db, _db.redesSociais);
  $$ConquistasObtidasTableTableManager get conquistasObtidas =>
      $$ConquistasObtidasTableTableManager(_db, _db.conquistasObtidas);
  $$LicoesConcluidasTableTableManager get licoesConcluidas =>
      $$LicoesConcluidasTableTableManager(_db, _db.licoesConcluidas);
  $$ResultadosQuizTableTableManager get resultadosQuiz =>
      $$ResultadosQuizTableTableManager(_db, _db.resultadosQuiz);
  $$ConfiguracoesAppTableTableManager get configuracoesApp =>
      $$ConfiguracoesAppTableTableManager(_db, _db.configuracoesApp);
}
