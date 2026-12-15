// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final String key;
  final String value;
  const AppSetting({required this.id, required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      key: Value(key),
      value: Value(value),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({int? id, String? key, String? value}) => AppSetting(
    id: id ?? this.id,
    key: key ?? this.key,
    value: value ?? this.value,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<String> key;
  final Value<String> value;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    required String value,
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String>? value,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $TarefaHabitosTable extends TarefaHabitos
    with TableInfo<$TarefaHabitosTable, TarefaHabito> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TarefaHabitosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usuarioMeta = const VerificationMeta(
    'usuario',
  );
  @override
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _concluidaMeta = const VerificationMeta(
    'concluida',
  );
  @override
  late final GeneratedColumn<bool> concluida = GeneratedColumn<bool>(
    'concluida',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("concluida" IN (0, 1))',
    ),
  );
  static const VerificationMeta _arquivadoMeta = const VerificationMeta(
    'arquivado',
  );
  @override
  late final GeneratedColumn<bool> arquivado = GeneratedColumn<bool>(
    'arquivado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("arquivado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _agendamentoMeta = const VerificationMeta(
    'agendamento',
  );
  @override
  late final GeneratedColumn<DateTime> agendamento = GeneratedColumn<DateTime>(
    'agendamento',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<int> duration = GeneratedColumn<int>(
    'duration',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<
    List<TarefaHabitoQtdModel>,
    String
  >
  metas =
      GeneratedColumn<String>(
        'metas',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<TarefaHabitoQtdModel>>(
        $TarefaHabitosTable.$convertermetas,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    nome,
    tipo,
    usuario,
    concluida,
    arquivado,
    agendamento,
    duration,
    metas,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tarefa_habitos';
  @override
  VerificationContext validateIntegrity(
    Insertable<TarefaHabito> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('usuario')) {
      context.handle(
        _usuarioMeta,
        usuario.isAcceptableOrUnknown(data['usuario']!, _usuarioMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioMeta);
    }
    if (data.containsKey('concluida')) {
      context.handle(
        _concluidaMeta,
        concluida.isAcceptableOrUnknown(data['concluida']!, _concluidaMeta),
      );
    } else if (isInserting) {
      context.missing(_concluidaMeta);
    }
    if (data.containsKey('arquivado')) {
      context.handle(
        _arquivadoMeta,
        arquivado.isAcceptableOrUnknown(data['arquivado']!, _arquivadoMeta),
      );
    }
    if (data.containsKey('agendamento')) {
      context.handle(
        _agendamentoMeta,
        agendamento.isAcceptableOrUnknown(
          data['agendamento']!,
          _agendamentoMeta,
        ),
      );
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TarefaHabito map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TarefaHabito(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      concluida: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}concluida'],
      )!,
      arquivado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}arquivado'],
      )!,
      agendamento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}agendamento'],
      ),
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration'],
      ),
      metas: $TarefaHabitosTable.$convertermetas.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}metas'],
        )!,
      ),
    );
  }

  @override
  $TarefaHabitosTable createAlias(String alias) {
    return $TarefaHabitosTable(attachedDatabase, alias);
  }

  static TypeConverter<List<TarefaHabitoQtdModel>, String> $convertermetas =
      const MetasConverter();
}

class TarefaHabito extends DataClass implements Insertable<TarefaHabito> {
  final int id;
  final String remoteId;
  final String nome;
  final String tipo;
  final String usuario;
  final bool concluida;
  final bool arquivado;
  final DateTime? agendamento;
  final int? duration;
  final List<TarefaHabitoQtdModel> metas;
  const TarefaHabito({
    required this.id,
    required this.remoteId,
    required this.nome,
    required this.tipo,
    required this.usuario,
    required this.concluida,
    required this.arquivado,
    this.agendamento,
    this.duration,
    required this.metas,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['nome'] = Variable<String>(nome);
    map['tipo'] = Variable<String>(tipo);
    map['usuario'] = Variable<String>(usuario);
    map['concluida'] = Variable<bool>(concluida);
    map['arquivado'] = Variable<bool>(arquivado);
    if (!nullToAbsent || agendamento != null) {
      map['agendamento'] = Variable<DateTime>(agendamento);
    }
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<int>(duration);
    }
    {
      map['metas'] = Variable<String>(
        $TarefaHabitosTable.$convertermetas.toSql(metas),
      );
    }
    return map;
  }

  TarefaHabitosCompanion toCompanion(bool nullToAbsent) {
    return TarefaHabitosCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      nome: Value(nome),
      tipo: Value(tipo),
      usuario: Value(usuario),
      concluida: Value(concluida),
      arquivado: Value(arquivado),
      agendamento: agendamento == null && nullToAbsent
          ? const Value.absent()
          : Value(agendamento),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
      metas: Value(metas),
    );
  }

  factory TarefaHabito.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TarefaHabito(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      nome: serializer.fromJson<String>(json['nome']),
      tipo: serializer.fromJson<String>(json['tipo']),
      usuario: serializer.fromJson<String>(json['usuario']),
      concluida: serializer.fromJson<bool>(json['concluida']),
      arquivado: serializer.fromJson<bool>(json['arquivado']),
      agendamento: serializer.fromJson<DateTime?>(json['agendamento']),
      duration: serializer.fromJson<int?>(json['duration']),
      metas: serializer.fromJson<List<TarefaHabitoQtdModel>>(json['metas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'nome': serializer.toJson<String>(nome),
      'tipo': serializer.toJson<String>(tipo),
      'usuario': serializer.toJson<String>(usuario),
      'concluida': serializer.toJson<bool>(concluida),
      'arquivado': serializer.toJson<bool>(arquivado),
      'agendamento': serializer.toJson<DateTime?>(agendamento),
      'duration': serializer.toJson<int?>(duration),
      'metas': serializer.toJson<List<TarefaHabitoQtdModel>>(metas),
    };
  }

  TarefaHabito copyWith({
    int? id,
    String? remoteId,
    String? nome,
    String? tipo,
    String? usuario,
    bool? concluida,
    bool? arquivado,
    Value<DateTime?> agendamento = const Value.absent(),
    Value<int?> duration = const Value.absent(),
    List<TarefaHabitoQtdModel>? metas,
  }) => TarefaHabito(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    nome: nome ?? this.nome,
    tipo: tipo ?? this.tipo,
    usuario: usuario ?? this.usuario,
    concluida: concluida ?? this.concluida,
    arquivado: arquivado ?? this.arquivado,
    agendamento: agendamento.present ? agendamento.value : this.agendamento,
    duration: duration.present ? duration.value : this.duration,
    metas: metas ?? this.metas,
  );
  TarefaHabito copyWithCompanion(TarefaHabitosCompanion data) {
    return TarefaHabito(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      nome: data.nome.present ? data.nome.value : this.nome,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      usuario: data.usuario.present ? data.usuario.value : this.usuario,
      concluida: data.concluida.present ? data.concluida.value : this.concluida,
      arquivado: data.arquivado.present ? data.arquivado.value : this.arquivado,
      agendamento: data.agendamento.present
          ? data.agendamento.value
          : this.agendamento,
      duration: data.duration.present ? data.duration.value : this.duration,
      metas: data.metas.present ? data.metas.value : this.metas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TarefaHabito(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('usuario: $usuario, ')
          ..write('concluida: $concluida, ')
          ..write('arquivado: $arquivado, ')
          ..write('agendamento: $agendamento, ')
          ..write('duration: $duration, ')
          ..write('metas: $metas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    nome,
    tipo,
    usuario,
    concluida,
    arquivado,
    agendamento,
    duration,
    metas,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TarefaHabito &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.nome == this.nome &&
          other.tipo == this.tipo &&
          other.usuario == this.usuario &&
          other.concluida == this.concluida &&
          other.arquivado == this.arquivado &&
          other.agendamento == this.agendamento &&
          other.duration == this.duration &&
          other.metas == this.metas);
}

class TarefaHabitosCompanion extends UpdateCompanion<TarefaHabito> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> nome;
  final Value<String> tipo;
  final Value<String> usuario;
  final Value<bool> concluida;
  final Value<bool> arquivado;
  final Value<DateTime?> agendamento;
  final Value<int?> duration;
  final Value<List<TarefaHabitoQtdModel>> metas;
  const TarefaHabitosCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.nome = const Value.absent(),
    this.tipo = const Value.absent(),
    this.usuario = const Value.absent(),
    this.concluida = const Value.absent(),
    this.arquivado = const Value.absent(),
    this.agendamento = const Value.absent(),
    this.duration = const Value.absent(),
    this.metas = const Value.absent(),
  });
  TarefaHabitosCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String nome,
    required String tipo,
    required String usuario,
    required bool concluida,
    this.arquivado = const Value.absent(),
    this.agendamento = const Value.absent(),
    this.duration = const Value.absent(),
    required List<TarefaHabitoQtdModel> metas,
  }) : remoteId = Value(remoteId),
       nome = Value(nome),
       tipo = Value(tipo),
       usuario = Value(usuario),
       concluida = Value(concluida),
       metas = Value(metas);
  static Insertable<TarefaHabito> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? nome,
    Expression<String>? tipo,
    Expression<String>? usuario,
    Expression<bool>? concluida,
    Expression<bool>? arquivado,
    Expression<DateTime>? agendamento,
    Expression<int>? duration,
    Expression<String>? metas,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (nome != null) 'nome': nome,
      if (tipo != null) 'tipo': tipo,
      if (usuario != null) 'usuario': usuario,
      if (concluida != null) 'concluida': concluida,
      if (arquivado != null) 'arquivado': arquivado,
      if (agendamento != null) 'agendamento': agendamento,
      if (duration != null) 'duration': duration,
      if (metas != null) 'metas': metas,
    });
  }

  TarefaHabitosCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? nome,
    Value<String>? tipo,
    Value<String>? usuario,
    Value<bool>? concluida,
    Value<bool>? arquivado,
    Value<DateTime?>? agendamento,
    Value<int?>? duration,
    Value<List<TarefaHabitoQtdModel>>? metas,
  }) {
    return TarefaHabitosCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      nome: nome ?? this.nome,
      tipo: tipo ?? this.tipo,
      usuario: usuario ?? this.usuario,
      concluida: concluida ?? this.concluida,
      arquivado: arquivado ?? this.arquivado,
      agendamento: agendamento ?? this.agendamento,
      duration: duration ?? this.duration,
      metas: metas ?? this.metas,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (usuario.present) {
      map['usuario'] = Variable<String>(usuario.value);
    }
    if (concluida.present) {
      map['concluida'] = Variable<bool>(concluida.value);
    }
    if (arquivado.present) {
      map['arquivado'] = Variable<bool>(arquivado.value);
    }
    if (agendamento.present) {
      map['agendamento'] = Variable<DateTime>(agendamento.value);
    }
    if (duration.present) {
      map['duration'] = Variable<int>(duration.value);
    }
    if (metas.present) {
      map['metas'] = Variable<String>(
        $TarefaHabitosTable.$convertermetas.toSql(metas.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TarefaHabitosCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('usuario: $usuario, ')
          ..write('concluida: $concluida, ')
          ..write('arquivado: $arquivado, ')
          ..write('agendamento: $agendamento, ')
          ..write('duration: $duration, ')
          ..write('metas: $metas')
          ..write(')'))
        .toString();
  }
}

class $HistoricoTarefasHabitosTable extends HistoricoTarefasHabitos
    with TableInfo<$HistoricoTarefasHabitosTable, HistoricoTarefasHabito> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoricoTarefasHabitosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _usuarioMeta = const VerificationMeta(
    'usuario',
  );
  @override
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tarefaHabitoIdMeta = const VerificationMeta(
    'tarefaHabitoId',
  );
  @override
  late final GeneratedColumn<String> tarefaHabitoId = GeneratedColumn<String>(
    'tarefa_habito_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    usuario,
    tarefaHabitoId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historico_tarefas_habitos';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoricoTarefasHabito> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('usuario')) {
      context.handle(
        _usuarioMeta,
        usuario.isAcceptableOrUnknown(data['usuario']!, _usuarioMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioMeta);
    }
    if (data.containsKey('tarefa_habito_id')) {
      context.handle(
        _tarefaHabitoIdMeta,
        tarefaHabitoId.isAcceptableOrUnknown(
          data['tarefa_habito_id']!,
          _tarefaHabitoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tarefaHabitoIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoricoTarefasHabito map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoricoTarefasHabito(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      tarefaHabitoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tarefa_habito_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HistoricoTarefasHabitosTable createAlias(String alias) {
    return $HistoricoTarefasHabitosTable(attachedDatabase, alias);
  }
}

class HistoricoTarefasHabito extends DataClass
    implements Insertable<HistoricoTarefasHabito> {
  final int id;
  final String remoteId;
  final String usuario;
  final String tarefaHabitoId;
  final DateTime createdAt;
  const HistoricoTarefasHabito({
    required this.id,
    required this.remoteId,
    required this.usuario,
    required this.tarefaHabitoId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['usuario'] = Variable<String>(usuario);
    map['tarefa_habito_id'] = Variable<String>(tarefaHabitoId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HistoricoTarefasHabitosCompanion toCompanion(bool nullToAbsent) {
    return HistoricoTarefasHabitosCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      usuario: Value(usuario),
      tarefaHabitoId: Value(tarefaHabitoId),
      createdAt: Value(createdAt),
    );
  }

  factory HistoricoTarefasHabito.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoricoTarefasHabito(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      usuario: serializer.fromJson<String>(json['usuario']),
      tarefaHabitoId: serializer.fromJson<String>(json['tarefaHabitoId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'usuario': serializer.toJson<String>(usuario),
      'tarefaHabitoId': serializer.toJson<String>(tarefaHabitoId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HistoricoTarefasHabito copyWith({
    int? id,
    String? remoteId,
    String? usuario,
    String? tarefaHabitoId,
    DateTime? createdAt,
  }) => HistoricoTarefasHabito(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    usuario: usuario ?? this.usuario,
    tarefaHabitoId: tarefaHabitoId ?? this.tarefaHabitoId,
    createdAt: createdAt ?? this.createdAt,
  );
  HistoricoTarefasHabito copyWithCompanion(
    HistoricoTarefasHabitosCompanion data,
  ) {
    return HistoricoTarefasHabito(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      usuario: data.usuario.present ? data.usuario.value : this.usuario,
      tarefaHabitoId: data.tarefaHabitoId.present
          ? data.tarefaHabitoId.value
          : this.tarefaHabitoId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoricoTarefasHabito(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('usuario: $usuario, ')
          ..write('tarefaHabitoId: $tarefaHabitoId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, remoteId, usuario, tarefaHabitoId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoricoTarefasHabito &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.usuario == this.usuario &&
          other.tarefaHabitoId == this.tarefaHabitoId &&
          other.createdAt == this.createdAt);
}

class HistoricoTarefasHabitosCompanion
    extends UpdateCompanion<HistoricoTarefasHabito> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> usuario;
  final Value<String> tarefaHabitoId;
  final Value<DateTime> createdAt;
  const HistoricoTarefasHabitosCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.usuario = const Value.absent(),
    this.tarefaHabitoId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  HistoricoTarefasHabitosCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String usuario,
    required String tarefaHabitoId,
    required DateTime createdAt,
  }) : remoteId = Value(remoteId),
       usuario = Value(usuario),
       tarefaHabitoId = Value(tarefaHabitoId),
       createdAt = Value(createdAt);
  static Insertable<HistoricoTarefasHabito> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? usuario,
    Expression<String>? tarefaHabitoId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (usuario != null) 'usuario': usuario,
      if (tarefaHabitoId != null) 'tarefa_habito_id': tarefaHabitoId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  HistoricoTarefasHabitosCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? usuario,
    Value<String>? tarefaHabitoId,
    Value<DateTime>? createdAt,
  }) {
    return HistoricoTarefasHabitosCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      usuario: usuario ?? this.usuario,
      tarefaHabitoId: tarefaHabitoId ?? this.tarefaHabitoId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (usuario.present) {
      map['usuario'] = Variable<String>(usuario.value);
    }
    if (tarefaHabitoId.present) {
      map['tarefa_habito_id'] = Variable<String>(tarefaHabitoId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoricoTarefasHabitosCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('usuario: $usuario, ')
          ..write('tarefaHabitoId: $tarefaHabitoId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ContasTable extends Contas with TableInfo<$ContasTable, Conta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoAtualMeta = const VerificationMeta(
    'saldoAtual',
  );
  @override
  late final GeneratedColumn<double> saldoAtual = GeneratedColumn<double>(
    'saldo_atual',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    name,
    userId,
    saldoAtual,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('saldo_atual')) {
      context.handle(
        _saldoAtualMeta,
        saldoAtual.isAcceptableOrUnknown(data['saldo_atual']!, _saldoAtualMeta),
      );
    } else if (isInserting) {
      context.missing(_saldoAtualMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      saldoAtual: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saldo_atual'],
      )!,
    );
  }

  @override
  $ContasTable createAlias(String alias) {
    return $ContasTable(attachedDatabase, alias);
  }
}

class Conta extends DataClass implements Insertable<Conta> {
  final int id;
  final String remoteId;
  final String name;
  final String userId;
  final double saldoAtual;
  const Conta({
    required this.id,
    required this.remoteId,
    required this.name,
    required this.userId,
    required this.saldoAtual,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['name'] = Variable<String>(name);
    map['user_id'] = Variable<String>(userId);
    map['saldo_atual'] = Variable<double>(saldoAtual);
    return map;
  }

  ContasCompanion toCompanion(bool nullToAbsent) {
    return ContasCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      name: Value(name),
      userId: Value(userId),
      saldoAtual: Value(saldoAtual),
    );
  }

  factory Conta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conta(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      name: serializer.fromJson<String>(json['name']),
      userId: serializer.fromJson<String>(json['userId']),
      saldoAtual: serializer.fromJson<double>(json['saldoAtual']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'name': serializer.toJson<String>(name),
      'userId': serializer.toJson<String>(userId),
      'saldoAtual': serializer.toJson<double>(saldoAtual),
    };
  }

  Conta copyWith({
    int? id,
    String? remoteId,
    String? name,
    String? userId,
    double? saldoAtual,
  }) => Conta(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    name: name ?? this.name,
    userId: userId ?? this.userId,
    saldoAtual: saldoAtual ?? this.saldoAtual,
  );
  Conta copyWithCompanion(ContasCompanion data) {
    return Conta(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      name: data.name.present ? data.name.value : this.name,
      userId: data.userId.present ? data.userId.value : this.userId,
      saldoAtual: data.saldoAtual.present
          ? data.saldoAtual.value
          : this.saldoAtual,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conta(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('name: $name, ')
          ..write('userId: $userId, ')
          ..write('saldoAtual: $saldoAtual')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, remoteId, name, userId, saldoAtual);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conta &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.name == this.name &&
          other.userId == this.userId &&
          other.saldoAtual == this.saldoAtual);
}

class ContasCompanion extends UpdateCompanion<Conta> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> name;
  final Value<String> userId;
  final Value<double> saldoAtual;
  const ContasCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.name = const Value.absent(),
    this.userId = const Value.absent(),
    this.saldoAtual = const Value.absent(),
  });
  ContasCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String name,
    required String userId,
    required double saldoAtual,
  }) : remoteId = Value(remoteId),
       name = Value(name),
       userId = Value(userId),
       saldoAtual = Value(saldoAtual);
  static Insertable<Conta> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? name,
    Expression<String>? userId,
    Expression<double>? saldoAtual,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (name != null) 'name': name,
      if (userId != null) 'user_id': userId,
      if (saldoAtual != null) 'saldo_atual': saldoAtual,
    });
  }

  ContasCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? name,
    Value<String>? userId,
    Value<double>? saldoAtual,
  }) {
    return ContasCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      userId: userId ?? this.userId,
      saldoAtual: saldoAtual ?? this.saldoAtual,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (saldoAtual.present) {
      map['saldo_atual'] = Variable<double>(saldoAtual.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContasCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('name: $name, ')
          ..write('userId: $userId, ')
          ..write('saldoAtual: $saldoAtual')
          ..write(')'))
        .toString();
  }
}

class $ContatosTable extends Contatos with TableInfo<$ContatosTable, Contato> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContatosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _telefoneMeta = const VerificationMeta(
    'telefone',
  );
  @override
  late final GeneratedColumn<String> telefone = GeneratedColumn<String>(
    'telefone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerId,
    nome,
    telefone,
    email,
    userId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contatos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Contato> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('telefone')) {
      context.handle(
        _telefoneMeta,
        telefone.isAcceptableOrUnknown(data['telefone']!, _telefoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Contato map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Contato(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      telefone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefone'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
    );
  }

  @override
  $ContatosTable createAlias(String alias) {
    return $ContatosTable(attachedDatabase, alias);
  }
}

class Contato extends DataClass implements Insertable<Contato> {
  final int id;
  final String remoteId;
  final String ownerId;
  final String nome;
  final String? telefone;
  final String? email;
  final String? userId;
  const Contato({
    required this.id,
    required this.remoteId,
    required this.ownerId,
    required this.nome,
    this.telefone,
    this.email,
    this.userId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['owner_id'] = Variable<String>(ownerId);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || telefone != null) {
      map['telefone'] = Variable<String>(telefone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    return map;
  }

  ContatosCompanion toCompanion(bool nullToAbsent) {
    return ContatosCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      ownerId: Value(ownerId),
      nome: Value(nome),
      telefone: telefone == null && nullToAbsent
          ? const Value.absent()
          : Value(telefone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
    );
  }

  factory Contato.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Contato(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      nome: serializer.fromJson<String>(json['nome']),
      telefone: serializer.fromJson<String?>(json['telefone']),
      email: serializer.fromJson<String?>(json['email']),
      userId: serializer.fromJson<String?>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'ownerId': serializer.toJson<String>(ownerId),
      'nome': serializer.toJson<String>(nome),
      'telefone': serializer.toJson<String?>(telefone),
      'email': serializer.toJson<String?>(email),
      'userId': serializer.toJson<String?>(userId),
    };
  }

  Contato copyWith({
    int? id,
    String? remoteId,
    String? ownerId,
    String? nome,
    Value<String?> telefone = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> userId = const Value.absent(),
  }) => Contato(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    ownerId: ownerId ?? this.ownerId,
    nome: nome ?? this.nome,
    telefone: telefone.present ? telefone.value : this.telefone,
    email: email.present ? email.value : this.email,
    userId: userId.present ? userId.value : this.userId,
  );
  Contato copyWithCompanion(ContatosCompanion data) {
    return Contato(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      nome: data.nome.present ? data.nome.value : this.nome,
      telefone: data.telefone.present ? data.telefone.value : this.telefone,
      email: data.email.present ? data.email.value : this.email,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Contato(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerId: $ownerId, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('email: $email, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, remoteId, ownerId, nome, telefone, email, userId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Contato &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerId == this.ownerId &&
          other.nome == this.nome &&
          other.telefone == this.telefone &&
          other.email == this.email &&
          other.userId == this.userId);
}

class ContatosCompanion extends UpdateCompanion<Contato> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> ownerId;
  final Value<String> nome;
  final Value<String?> telefone;
  final Value<String?> email;
  final Value<String?> userId;
  const ContatosCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.nome = const Value.absent(),
    this.telefone = const Value.absent(),
    this.email = const Value.absent(),
    this.userId = const Value.absent(),
  });
  ContatosCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String ownerId,
    required String nome,
    this.telefone = const Value.absent(),
    this.email = const Value.absent(),
    this.userId = const Value.absent(),
  }) : remoteId = Value(remoteId),
       ownerId = Value(ownerId),
       nome = Value(nome);
  static Insertable<Contato> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerId,
    Expression<String>? nome,
    Expression<String>? telefone,
    Expression<String>? email,
    Expression<String>? userId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerId != null) 'owner_id': ownerId,
      if (nome != null) 'nome': nome,
      if (telefone != null) 'telefone': telefone,
      if (email != null) 'email': email,
      if (userId != null) 'user_id': userId,
    });
  }

  ContatosCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? ownerId,
    Value<String>? nome,
    Value<String?>? telefone,
    Value<String?>? email,
    Value<String?>? userId,
  }) {
    return ContatosCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerId: ownerId ?? this.ownerId,
      nome: nome ?? this.nome,
      telefone: telefone ?? this.telefone,
      email: email ?? this.email,
      userId: userId ?? this.userId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (telefone.present) {
      map['telefone'] = Variable<String>(telefone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContatosCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerId: $ownerId, ')
          ..write('nome: $nome, ')
          ..write('telefone: $telefone, ')
          ..write('email: $email, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }
}

class $CategoriaTransacoesTable extends CategoriaTransacoes
    with TableInfo<$CategoriaTransacoesTable, CategoriaTransacoe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriaTransacoesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _iconeMeta = const VerificationMeta('icone');
  @override
  late final GeneratedColumn<String> icone = GeneratedColumn<String>(
    'icone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corHexMeta = const VerificationMeta('corHex');
  @override
  late final GeneratedColumn<String> corHex = GeneratedColumn<String>(
    'cor_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    nome,
    icone,
    corHex,
    userId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categoria_transacoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoriaTransacoe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('icone')) {
      context.handle(
        _iconeMeta,
        icone.isAcceptableOrUnknown(data['icone']!, _iconeMeta),
      );
    }
    if (data.containsKey('cor_hex')) {
      context.handle(
        _corHexMeta,
        corHex.isAcceptableOrUnknown(data['cor_hex']!, _corHexMeta),
      );
    } else if (isInserting) {
      context.missing(_corHexMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoriaTransacoe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoriaTransacoe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      icone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icone'],
      ),
      corHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cor_hex'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
    );
  }

  @override
  $CategoriaTransacoesTable createAlias(String alias) {
    return $CategoriaTransacoesTable(attachedDatabase, alias);
  }
}

class CategoriaTransacoe extends DataClass
    implements Insertable<CategoriaTransacoe> {
  final int id;
  final String remoteId;
  final String nome;
  final String? icone;
  final String corHex;
  final String userId;
  const CategoriaTransacoe({
    required this.id,
    required this.remoteId,
    required this.nome,
    this.icone,
    required this.corHex,
    required this.userId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || icone != null) {
      map['icone'] = Variable<String>(icone);
    }
    map['cor_hex'] = Variable<String>(corHex);
    map['user_id'] = Variable<String>(userId);
    return map;
  }

  CategoriaTransacoesCompanion toCompanion(bool nullToAbsent) {
    return CategoriaTransacoesCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      nome: Value(nome),
      icone: icone == null && nullToAbsent
          ? const Value.absent()
          : Value(icone),
      corHex: Value(corHex),
      userId: Value(userId),
    );
  }

  factory CategoriaTransacoe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoriaTransacoe(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      nome: serializer.fromJson<String>(json['nome']),
      icone: serializer.fromJson<String?>(json['icone']),
      corHex: serializer.fromJson<String>(json['corHex']),
      userId: serializer.fromJson<String>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'nome': serializer.toJson<String>(nome),
      'icone': serializer.toJson<String?>(icone),
      'corHex': serializer.toJson<String>(corHex),
      'userId': serializer.toJson<String>(userId),
    };
  }

  CategoriaTransacoe copyWith({
    int? id,
    String? remoteId,
    String? nome,
    Value<String?> icone = const Value.absent(),
    String? corHex,
    String? userId,
  }) => CategoriaTransacoe(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    nome: nome ?? this.nome,
    icone: icone.present ? icone.value : this.icone,
    corHex: corHex ?? this.corHex,
    userId: userId ?? this.userId,
  );
  CategoriaTransacoe copyWithCompanion(CategoriaTransacoesCompanion data) {
    return CategoriaTransacoe(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      nome: data.nome.present ? data.nome.value : this.nome,
      icone: data.icone.present ? data.icone.value : this.icone,
      corHex: data.corHex.present ? data.corHex.value : this.corHex,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoriaTransacoe(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('nome: $nome, ')
          ..write('icone: $icone, ')
          ..write('corHex: $corHex, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, remoteId, nome, icone, corHex, userId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoriaTransacoe &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.nome == this.nome &&
          other.icone == this.icone &&
          other.corHex == this.corHex &&
          other.userId == this.userId);
}

class CategoriaTransacoesCompanion extends UpdateCompanion<CategoriaTransacoe> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> nome;
  final Value<String?> icone;
  final Value<String> corHex;
  final Value<String> userId;
  const CategoriaTransacoesCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.nome = const Value.absent(),
    this.icone = const Value.absent(),
    this.corHex = const Value.absent(),
    this.userId = const Value.absent(),
  });
  CategoriaTransacoesCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String nome,
    this.icone = const Value.absent(),
    required String corHex,
    required String userId,
  }) : remoteId = Value(remoteId),
       nome = Value(nome),
       corHex = Value(corHex),
       userId = Value(userId);
  static Insertable<CategoriaTransacoe> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? nome,
    Expression<String>? icone,
    Expression<String>? corHex,
    Expression<String>? userId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (nome != null) 'nome': nome,
      if (icone != null) 'icone': icone,
      if (corHex != null) 'cor_hex': corHex,
      if (userId != null) 'user_id': userId,
    });
  }

  CategoriaTransacoesCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? nome,
    Value<String?>? icone,
    Value<String>? corHex,
    Value<String>? userId,
  }) {
    return CategoriaTransacoesCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      nome: nome ?? this.nome,
      icone: icone ?? this.icone,
      corHex: corHex ?? this.corHex,
      userId: userId ?? this.userId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (icone.present) {
      map['icone'] = Variable<String>(icone.value);
    }
    if (corHex.present) {
      map['cor_hex'] = Variable<String>(corHex.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriaTransacoesCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('nome: $nome, ')
          ..write('icone: $icone, ')
          ..write('corHex: $corHex, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }
}

class $CartoesCreditoTable extends CartoesCredito
    with TableInfo<$CartoesCreditoTable, CartoesCreditoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartoesCreditoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _modoFechamentoMeta = const VerificationMeta(
    'modoFechamento',
  );
  @override
  late final GeneratedColumn<String> modoFechamento = GeneratedColumn<String>(
    'modo_fechamento',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dias_antes'),
  );
  static const VerificationMeta _diaFechamentoMeta = const VerificationMeta(
    'diaFechamento',
  );
  @override
  late final GeneratedColumn<int> diaFechamento = GeneratedColumn<int>(
    'dia_fechamento',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _diaVencimentoMeta = const VerificationMeta(
    'diaVencimento',
  );
  @override
  late final GeneratedColumn<int> diaVencimento = GeneratedColumn<int>(
    'dia_vencimento',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _limiteMeta = const VerificationMeta('limite');
  @override
  late final GeneratedColumn<double> limite = GeneratedColumn<double>(
    'limite',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contaPagamentoIdMeta = const VerificationMeta(
    'contaPagamentoId',
  );
  @override
  late final GeneratedColumn<String> contaPagamentoId = GeneratedColumn<String>(
    'conta_pagamento_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corHexMeta = const VerificationMeta('corHex');
  @override
  late final GeneratedColumn<String> corHex = GeneratedColumn<String>(
    'cor_hex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arquivadoMeta = const VerificationMeta(
    'arquivado',
  );
  @override
  late final GeneratedColumn<bool> arquivado = GeneratedColumn<bool>(
    'arquivado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("arquivado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    userId,
    nome,
    modoFechamento,
    diaFechamento,
    diaVencimento,
    limite,
    contaPagamentoId,
    corHex,
    arquivado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cartoes_credito';
  @override
  VerificationContext validateIntegrity(
    Insertable<CartoesCreditoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('modo_fechamento')) {
      context.handle(
        _modoFechamentoMeta,
        modoFechamento.isAcceptableOrUnknown(
          data['modo_fechamento']!,
          _modoFechamentoMeta,
        ),
      );
    }
    if (data.containsKey('dia_fechamento')) {
      context.handle(
        _diaFechamentoMeta,
        diaFechamento.isAcceptableOrUnknown(
          data['dia_fechamento']!,
          _diaFechamentoMeta,
        ),
      );
    }
    if (data.containsKey('dia_vencimento')) {
      context.handle(
        _diaVencimentoMeta,
        diaVencimento.isAcceptableOrUnknown(
          data['dia_vencimento']!,
          _diaVencimentoMeta,
        ),
      );
    }
    if (data.containsKey('limite')) {
      context.handle(
        _limiteMeta,
        limite.isAcceptableOrUnknown(data['limite']!, _limiteMeta),
      );
    }
    if (data.containsKey('conta_pagamento_id')) {
      context.handle(
        _contaPagamentoIdMeta,
        contaPagamentoId.isAcceptableOrUnknown(
          data['conta_pagamento_id']!,
          _contaPagamentoIdMeta,
        ),
      );
    }
    if (data.containsKey('cor_hex')) {
      context.handle(
        _corHexMeta,
        corHex.isAcceptableOrUnknown(data['cor_hex']!, _corHexMeta),
      );
    }
    if (data.containsKey('arquivado')) {
      context.handle(
        _arquivadoMeta,
        arquivado.isAcceptableOrUnknown(data['arquivado']!, _arquivadoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CartoesCreditoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartoesCreditoData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      modoFechamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modo_fechamento'],
      )!,
      diaFechamento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_fechamento'],
      )!,
      diaVencimento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_vencimento'],
      )!,
      limite: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}limite'],
      ),
      contaPagamentoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conta_pagamento_id'],
      ),
      corHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cor_hex'],
      ),
      arquivado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}arquivado'],
      )!,
    );
  }

  @override
  $CartoesCreditoTable createAlias(String alias) {
    return $CartoesCreditoTable(attachedDatabase, alias);
  }
}

class CartoesCreditoData extends DataClass
    implements Insertable<CartoesCreditoData> {
  final int id;
  final String remoteId;
  final String userId;
  final String nome;
  final String modoFechamento;
  final int diaFechamento;
  final int diaVencimento;
  final double? limite;
  final String? contaPagamentoId;
  final String? corHex;
  final bool arquivado;
  const CartoesCreditoData({
    required this.id,
    required this.remoteId,
    required this.userId,
    required this.nome,
    required this.modoFechamento,
    required this.diaFechamento,
    required this.diaVencimento,
    this.limite,
    this.contaPagamentoId,
    this.corHex,
    required this.arquivado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['user_id'] = Variable<String>(userId);
    map['nome'] = Variable<String>(nome);
    map['modo_fechamento'] = Variable<String>(modoFechamento);
    map['dia_fechamento'] = Variable<int>(diaFechamento);
    map['dia_vencimento'] = Variable<int>(diaVencimento);
    if (!nullToAbsent || limite != null) {
      map['limite'] = Variable<double>(limite);
    }
    if (!nullToAbsent || contaPagamentoId != null) {
      map['conta_pagamento_id'] = Variable<String>(contaPagamentoId);
    }
    if (!nullToAbsent || corHex != null) {
      map['cor_hex'] = Variable<String>(corHex);
    }
    map['arquivado'] = Variable<bool>(arquivado);
    return map;
  }

  CartoesCreditoCompanion toCompanion(bool nullToAbsent) {
    return CartoesCreditoCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      userId: Value(userId),
      nome: Value(nome),
      modoFechamento: Value(modoFechamento),
      diaFechamento: Value(diaFechamento),
      diaVencimento: Value(diaVencimento),
      limite: limite == null && nullToAbsent
          ? const Value.absent()
          : Value(limite),
      contaPagamentoId: contaPagamentoId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaPagamentoId),
      corHex: corHex == null && nullToAbsent
          ? const Value.absent()
          : Value(corHex),
      arquivado: Value(arquivado),
    );
  }

  factory CartoesCreditoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartoesCreditoData(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      userId: serializer.fromJson<String>(json['userId']),
      nome: serializer.fromJson<String>(json['nome']),
      modoFechamento: serializer.fromJson<String>(json['modoFechamento']),
      diaFechamento: serializer.fromJson<int>(json['diaFechamento']),
      diaVencimento: serializer.fromJson<int>(json['diaVencimento']),
      limite: serializer.fromJson<double?>(json['limite']),
      contaPagamentoId: serializer.fromJson<String?>(json['contaPagamentoId']),
      corHex: serializer.fromJson<String?>(json['corHex']),
      arquivado: serializer.fromJson<bool>(json['arquivado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'userId': serializer.toJson<String>(userId),
      'nome': serializer.toJson<String>(nome),
      'modoFechamento': serializer.toJson<String>(modoFechamento),
      'diaFechamento': serializer.toJson<int>(diaFechamento),
      'diaVencimento': serializer.toJson<int>(diaVencimento),
      'limite': serializer.toJson<double?>(limite),
      'contaPagamentoId': serializer.toJson<String?>(contaPagamentoId),
      'corHex': serializer.toJson<String?>(corHex),
      'arquivado': serializer.toJson<bool>(arquivado),
    };
  }

  CartoesCreditoData copyWith({
    int? id,
    String? remoteId,
    String? userId,
    String? nome,
    String? modoFechamento,
    int? diaFechamento,
    int? diaVencimento,
    Value<double?> limite = const Value.absent(),
    Value<String?> contaPagamentoId = const Value.absent(),
    Value<String?> corHex = const Value.absent(),
    bool? arquivado,
  }) => CartoesCreditoData(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    userId: userId ?? this.userId,
    nome: nome ?? this.nome,
    modoFechamento: modoFechamento ?? this.modoFechamento,
    diaFechamento: diaFechamento ?? this.diaFechamento,
    diaVencimento: diaVencimento ?? this.diaVencimento,
    limite: limite.present ? limite.value : this.limite,
    contaPagamentoId: contaPagamentoId.present
        ? contaPagamentoId.value
        : this.contaPagamentoId,
    corHex: corHex.present ? corHex.value : this.corHex,
    arquivado: arquivado ?? this.arquivado,
  );
  CartoesCreditoData copyWithCompanion(CartoesCreditoCompanion data) {
    return CartoesCreditoData(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      userId: data.userId.present ? data.userId.value : this.userId,
      nome: data.nome.present ? data.nome.value : this.nome,
      modoFechamento: data.modoFechamento.present
          ? data.modoFechamento.value
          : this.modoFechamento,
      diaFechamento: data.diaFechamento.present
          ? data.diaFechamento.value
          : this.diaFechamento,
      diaVencimento: data.diaVencimento.present
          ? data.diaVencimento.value
          : this.diaVencimento,
      limite: data.limite.present ? data.limite.value : this.limite,
      contaPagamentoId: data.contaPagamentoId.present
          ? data.contaPagamentoId.value
          : this.contaPagamentoId,
      corHex: data.corHex.present ? data.corHex.value : this.corHex,
      arquivado: data.arquivado.present ? data.arquivado.value : this.arquivado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartoesCreditoData(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('userId: $userId, ')
          ..write('nome: $nome, ')
          ..write('modoFechamento: $modoFechamento, ')
          ..write('diaFechamento: $diaFechamento, ')
          ..write('diaVencimento: $diaVencimento, ')
          ..write('limite: $limite, ')
          ..write('contaPagamentoId: $contaPagamentoId, ')
          ..write('corHex: $corHex, ')
          ..write('arquivado: $arquivado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    userId,
    nome,
    modoFechamento,
    diaFechamento,
    diaVencimento,
    limite,
    contaPagamentoId,
    corHex,
    arquivado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartoesCreditoData &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.userId == this.userId &&
          other.nome == this.nome &&
          other.modoFechamento == this.modoFechamento &&
          other.diaFechamento == this.diaFechamento &&
          other.diaVencimento == this.diaVencimento &&
          other.limite == this.limite &&
          other.contaPagamentoId == this.contaPagamentoId &&
          other.corHex == this.corHex &&
          other.arquivado == this.arquivado);
}

class CartoesCreditoCompanion extends UpdateCompanion<CartoesCreditoData> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> userId;
  final Value<String> nome;
  final Value<String> modoFechamento;
  final Value<int> diaFechamento;
  final Value<int> diaVencimento;
  final Value<double?> limite;
  final Value<String?> contaPagamentoId;
  final Value<String?> corHex;
  final Value<bool> arquivado;
  const CartoesCreditoCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.userId = const Value.absent(),
    this.nome = const Value.absent(),
    this.modoFechamento = const Value.absent(),
    this.diaFechamento = const Value.absent(),
    this.diaVencimento = const Value.absent(),
    this.limite = const Value.absent(),
    this.contaPagamentoId = const Value.absent(),
    this.corHex = const Value.absent(),
    this.arquivado = const Value.absent(),
  });
  CartoesCreditoCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String userId,
    required String nome,
    this.modoFechamento = const Value.absent(),
    this.diaFechamento = const Value.absent(),
    this.diaVencimento = const Value.absent(),
    this.limite = const Value.absent(),
    this.contaPagamentoId = const Value.absent(),
    this.corHex = const Value.absent(),
    this.arquivado = const Value.absent(),
  }) : remoteId = Value(remoteId),
       userId = Value(userId),
       nome = Value(nome);
  static Insertable<CartoesCreditoData> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? userId,
    Expression<String>? nome,
    Expression<String>? modoFechamento,
    Expression<int>? diaFechamento,
    Expression<int>? diaVencimento,
    Expression<double>? limite,
    Expression<String>? contaPagamentoId,
    Expression<String>? corHex,
    Expression<bool>? arquivado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (userId != null) 'user_id': userId,
      if (nome != null) 'nome': nome,
      if (modoFechamento != null) 'modo_fechamento': modoFechamento,
      if (diaFechamento != null) 'dia_fechamento': diaFechamento,
      if (diaVencimento != null) 'dia_vencimento': diaVencimento,
      if (limite != null) 'limite': limite,
      if (contaPagamentoId != null) 'conta_pagamento_id': contaPagamentoId,
      if (corHex != null) 'cor_hex': corHex,
      if (arquivado != null) 'arquivado': arquivado,
    });
  }

  CartoesCreditoCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? userId,
    Value<String>? nome,
    Value<String>? modoFechamento,
    Value<int>? diaFechamento,
    Value<int>? diaVencimento,
    Value<double?>? limite,
    Value<String?>? contaPagamentoId,
    Value<String?>? corHex,
    Value<bool>? arquivado,
  }) {
    return CartoesCreditoCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      userId: userId ?? this.userId,
      nome: nome ?? this.nome,
      modoFechamento: modoFechamento ?? this.modoFechamento,
      diaFechamento: diaFechamento ?? this.diaFechamento,
      diaVencimento: diaVencimento ?? this.diaVencimento,
      limite: limite ?? this.limite,
      contaPagamentoId: contaPagamentoId ?? this.contaPagamentoId,
      corHex: corHex ?? this.corHex,
      arquivado: arquivado ?? this.arquivado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (modoFechamento.present) {
      map['modo_fechamento'] = Variable<String>(modoFechamento.value);
    }
    if (diaFechamento.present) {
      map['dia_fechamento'] = Variable<int>(diaFechamento.value);
    }
    if (diaVencimento.present) {
      map['dia_vencimento'] = Variable<int>(diaVencimento.value);
    }
    if (limite.present) {
      map['limite'] = Variable<double>(limite.value);
    }
    if (contaPagamentoId.present) {
      map['conta_pagamento_id'] = Variable<String>(contaPagamentoId.value);
    }
    if (corHex.present) {
      map['cor_hex'] = Variable<String>(corHex.value);
    }
    if (arquivado.present) {
      map['arquivado'] = Variable<bool>(arquivado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CartoesCreditoCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('userId: $userId, ')
          ..write('nome: $nome, ')
          ..write('modoFechamento: $modoFechamento, ')
          ..write('diaFechamento: $diaFechamento, ')
          ..write('diaVencimento: $diaVencimento, ')
          ..write('limite: $limite, ')
          ..write('contaPagamentoId: $contaPagamentoId, ')
          ..write('corHex: $corHex, ')
          ..write('arquivado: $arquivado')
          ..write(')'))
        .toString();
  }
}

class $FaturasTable extends Faturas with TableInfo<$FaturasTable, Fatura> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FaturasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cartaoIdMeta = const VerificationMeta(
    'cartaoId',
  );
  @override
  late final GeneratedColumn<String> cartaoId = GeneratedColumn<String>(
    'cartao_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anoMeta = const VerificationMeta('ano');
  @override
  late final GeneratedColumn<int> ano = GeneratedColumn<int>(
    'ano',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mesMeta = const VerificationMeta('mes');
  @override
  late final GeneratedColumn<int> mes = GeneratedColumn<int>(
    'mes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataFechamentoMeta = const VerificationMeta(
    'dataFechamento',
  );
  @override
  late final GeneratedColumn<DateTime> dataFechamento =
      GeneratedColumn<DateTime>(
        'data_fechamento',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dataVencimentoMeta = const VerificationMeta(
    'dataVencimento',
  );
  @override
  late final GeneratedColumn<DateTime> dataVencimento =
      GeneratedColumn<DateTime>(
        'data_vencimento',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('aberta'),
  );
  static const VerificationMeta _valorTotalMeta = const VerificationMeta(
    'valorTotal',
  );
  @override
  late final GeneratedColumn<double> valorTotal = GeneratedColumn<double>(
    'valor_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _valorPagoMeta = const VerificationMeta(
    'valorPago',
  );
  @override
  late final GeneratedColumn<double> valorPago = GeneratedColumn<double>(
    'valor_pago',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    userId,
    cartaoId,
    ano,
    mes,
    dataFechamento,
    dataVencimento,
    status,
    valorTotal,
    valorPago,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'faturas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fatura> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('cartao_id')) {
      context.handle(
        _cartaoIdMeta,
        cartaoId.isAcceptableOrUnknown(data['cartao_id']!, _cartaoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cartaoIdMeta);
    }
    if (data.containsKey('ano')) {
      context.handle(
        _anoMeta,
        ano.isAcceptableOrUnknown(data['ano']!, _anoMeta),
      );
    } else if (isInserting) {
      context.missing(_anoMeta);
    }
    if (data.containsKey('mes')) {
      context.handle(
        _mesMeta,
        mes.isAcceptableOrUnknown(data['mes']!, _mesMeta),
      );
    } else if (isInserting) {
      context.missing(_mesMeta);
    }
    if (data.containsKey('data_fechamento')) {
      context.handle(
        _dataFechamentoMeta,
        dataFechamento.isAcceptableOrUnknown(
          data['data_fechamento']!,
          _dataFechamentoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataFechamentoMeta);
    }
    if (data.containsKey('data_vencimento')) {
      context.handle(
        _dataVencimentoMeta,
        dataVencimento.isAcceptableOrUnknown(
          data['data_vencimento']!,
          _dataVencimentoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataVencimentoMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('valor_total')) {
      context.handle(
        _valorTotalMeta,
        valorTotal.isAcceptableOrUnknown(data['valor_total']!, _valorTotalMeta),
      );
    }
    if (data.containsKey('valor_pago')) {
      context.handle(
        _valorPagoMeta,
        valorPago.isAcceptableOrUnknown(data['valor_pago']!, _valorPagoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fatura map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fatura(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      cartaoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cartao_id'],
      )!,
      ano: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ano'],
      )!,
      mes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mes'],
      )!,
      dataFechamento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_fechamento'],
      )!,
      dataVencimento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_vencimento'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      valorTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valor_total'],
      )!,
      valorPago: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valor_pago'],
      )!,
    );
  }

  @override
  $FaturasTable createAlias(String alias) {
    return $FaturasTable(attachedDatabase, alias);
  }
}

class Fatura extends DataClass implements Insertable<Fatura> {
  final int id;
  final String remoteId;
  final String userId;
  final String cartaoId;
  final int ano;
  final int mes;
  final DateTime dataFechamento;
  final DateTime dataVencimento;
  final String status;
  final double valorTotal;
  final double valorPago;
  const Fatura({
    required this.id,
    required this.remoteId,
    required this.userId,
    required this.cartaoId,
    required this.ano,
    required this.mes,
    required this.dataFechamento,
    required this.dataVencimento,
    required this.status,
    required this.valorTotal,
    required this.valorPago,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['user_id'] = Variable<String>(userId);
    map['cartao_id'] = Variable<String>(cartaoId);
    map['ano'] = Variable<int>(ano);
    map['mes'] = Variable<int>(mes);
    map['data_fechamento'] = Variable<DateTime>(dataFechamento);
    map['data_vencimento'] = Variable<DateTime>(dataVencimento);
    map['status'] = Variable<String>(status);
    map['valor_total'] = Variable<double>(valorTotal);
    map['valor_pago'] = Variable<double>(valorPago);
    return map;
  }

  FaturasCompanion toCompanion(bool nullToAbsent) {
    return FaturasCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      userId: Value(userId),
      cartaoId: Value(cartaoId),
      ano: Value(ano),
      mes: Value(mes),
      dataFechamento: Value(dataFechamento),
      dataVencimento: Value(dataVencimento),
      status: Value(status),
      valorTotal: Value(valorTotal),
      valorPago: Value(valorPago),
    );
  }

  factory Fatura.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fatura(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      userId: serializer.fromJson<String>(json['userId']),
      cartaoId: serializer.fromJson<String>(json['cartaoId']),
      ano: serializer.fromJson<int>(json['ano']),
      mes: serializer.fromJson<int>(json['mes']),
      dataFechamento: serializer.fromJson<DateTime>(json['dataFechamento']),
      dataVencimento: serializer.fromJson<DateTime>(json['dataVencimento']),
      status: serializer.fromJson<String>(json['status']),
      valorTotal: serializer.fromJson<double>(json['valorTotal']),
      valorPago: serializer.fromJson<double>(json['valorPago']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'userId': serializer.toJson<String>(userId),
      'cartaoId': serializer.toJson<String>(cartaoId),
      'ano': serializer.toJson<int>(ano),
      'mes': serializer.toJson<int>(mes),
      'dataFechamento': serializer.toJson<DateTime>(dataFechamento),
      'dataVencimento': serializer.toJson<DateTime>(dataVencimento),
      'status': serializer.toJson<String>(status),
      'valorTotal': serializer.toJson<double>(valorTotal),
      'valorPago': serializer.toJson<double>(valorPago),
    };
  }

  Fatura copyWith({
    int? id,
    String? remoteId,
    String? userId,
    String? cartaoId,
    int? ano,
    int? mes,
    DateTime? dataFechamento,
    DateTime? dataVencimento,
    String? status,
    double? valorTotal,
    double? valorPago,
  }) => Fatura(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    userId: userId ?? this.userId,
    cartaoId: cartaoId ?? this.cartaoId,
    ano: ano ?? this.ano,
    mes: mes ?? this.mes,
    dataFechamento: dataFechamento ?? this.dataFechamento,
    dataVencimento: dataVencimento ?? this.dataVencimento,
    status: status ?? this.status,
    valorTotal: valorTotal ?? this.valorTotal,
    valorPago: valorPago ?? this.valorPago,
  );
  Fatura copyWithCompanion(FaturasCompanion data) {
    return Fatura(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      userId: data.userId.present ? data.userId.value : this.userId,
      cartaoId: data.cartaoId.present ? data.cartaoId.value : this.cartaoId,
      ano: data.ano.present ? data.ano.value : this.ano,
      mes: data.mes.present ? data.mes.value : this.mes,
      dataFechamento: data.dataFechamento.present
          ? data.dataFechamento.value
          : this.dataFechamento,
      dataVencimento: data.dataVencimento.present
          ? data.dataVencimento.value
          : this.dataVencimento,
      status: data.status.present ? data.status.value : this.status,
      valorTotal: data.valorTotal.present
          ? data.valorTotal.value
          : this.valorTotal,
      valorPago: data.valorPago.present ? data.valorPago.value : this.valorPago,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fatura(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('userId: $userId, ')
          ..write('cartaoId: $cartaoId, ')
          ..write('ano: $ano, ')
          ..write('mes: $mes, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('dataVencimento: $dataVencimento, ')
          ..write('status: $status, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('valorPago: $valorPago')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    userId,
    cartaoId,
    ano,
    mes,
    dataFechamento,
    dataVencimento,
    status,
    valorTotal,
    valorPago,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fatura &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.userId == this.userId &&
          other.cartaoId == this.cartaoId &&
          other.ano == this.ano &&
          other.mes == this.mes &&
          other.dataFechamento == this.dataFechamento &&
          other.dataVencimento == this.dataVencimento &&
          other.status == this.status &&
          other.valorTotal == this.valorTotal &&
          other.valorPago == this.valorPago);
}

class FaturasCompanion extends UpdateCompanion<Fatura> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> userId;
  final Value<String> cartaoId;
  final Value<int> ano;
  final Value<int> mes;
  final Value<DateTime> dataFechamento;
  final Value<DateTime> dataVencimento;
  final Value<String> status;
  final Value<double> valorTotal;
  final Value<double> valorPago;
  const FaturasCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.userId = const Value.absent(),
    this.cartaoId = const Value.absent(),
    this.ano = const Value.absent(),
    this.mes = const Value.absent(),
    this.dataFechamento = const Value.absent(),
    this.dataVencimento = const Value.absent(),
    this.status = const Value.absent(),
    this.valorTotal = const Value.absent(),
    this.valorPago = const Value.absent(),
  });
  FaturasCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String userId,
    required String cartaoId,
    required int ano,
    required int mes,
    required DateTime dataFechamento,
    required DateTime dataVencimento,
    this.status = const Value.absent(),
    this.valorTotal = const Value.absent(),
    this.valorPago = const Value.absent(),
  }) : remoteId = Value(remoteId),
       userId = Value(userId),
       cartaoId = Value(cartaoId),
       ano = Value(ano),
       mes = Value(mes),
       dataFechamento = Value(dataFechamento),
       dataVencimento = Value(dataVencimento);
  static Insertable<Fatura> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? userId,
    Expression<String>? cartaoId,
    Expression<int>? ano,
    Expression<int>? mes,
    Expression<DateTime>? dataFechamento,
    Expression<DateTime>? dataVencimento,
    Expression<String>? status,
    Expression<double>? valorTotal,
    Expression<double>? valorPago,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (userId != null) 'user_id': userId,
      if (cartaoId != null) 'cartao_id': cartaoId,
      if (ano != null) 'ano': ano,
      if (mes != null) 'mes': mes,
      if (dataFechamento != null) 'data_fechamento': dataFechamento,
      if (dataVencimento != null) 'data_vencimento': dataVencimento,
      if (status != null) 'status': status,
      if (valorTotal != null) 'valor_total': valorTotal,
      if (valorPago != null) 'valor_pago': valorPago,
    });
  }

  FaturasCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? userId,
    Value<String>? cartaoId,
    Value<int>? ano,
    Value<int>? mes,
    Value<DateTime>? dataFechamento,
    Value<DateTime>? dataVencimento,
    Value<String>? status,
    Value<double>? valorTotal,
    Value<double>? valorPago,
  }) {
    return FaturasCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      userId: userId ?? this.userId,
      cartaoId: cartaoId ?? this.cartaoId,
      ano: ano ?? this.ano,
      mes: mes ?? this.mes,
      dataFechamento: dataFechamento ?? this.dataFechamento,
      dataVencimento: dataVencimento ?? this.dataVencimento,
      status: status ?? this.status,
      valorTotal: valorTotal ?? this.valorTotal,
      valorPago: valorPago ?? this.valorPago,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (cartaoId.present) {
      map['cartao_id'] = Variable<String>(cartaoId.value);
    }
    if (ano.present) {
      map['ano'] = Variable<int>(ano.value);
    }
    if (mes.present) {
      map['mes'] = Variable<int>(mes.value);
    }
    if (dataFechamento.present) {
      map['data_fechamento'] = Variable<DateTime>(dataFechamento.value);
    }
    if (dataVencimento.present) {
      map['data_vencimento'] = Variable<DateTime>(dataVencimento.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (valorTotal.present) {
      map['valor_total'] = Variable<double>(valorTotal.value);
    }
    if (valorPago.present) {
      map['valor_pago'] = Variable<double>(valorPago.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FaturasCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('userId: $userId, ')
          ..write('cartaoId: $cartaoId, ')
          ..write('ano: $ano, ')
          ..write('mes: $mes, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('dataVencimento: $dataVencimento, ')
          ..write('status: $status, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('valorPago: $valorPago')
          ..write(')'))
        .toString();
  }
}

class $TransacaosTable extends Transacaos
    with TableInfo<$TransacaosTable, Transacao> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransacaosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<double> valor = GeneratedColumn<double>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataCompetenciaMeta = const VerificationMeta(
    'dataCompetencia',
  );
  @override
  late final GeneratedColumn<DateTime> dataCompetencia =
      GeneratedColumn<DateTime>(
        'data_competencia',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dataCompraMeta = const VerificationMeta(
    'dataCompra',
  );
  @override
  late final GeneratedColumn<DateTime> dataCompra = GeneratedColumn<DateTime>(
    'data_compra',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consolidadaMeta = const VerificationMeta(
    'consolidada',
  );
  @override
  late final GeneratedColumn<bool> consolidada = GeneratedColumn<bool>(
    'consolidada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("consolidada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _contaIdMeta = const VerificationMeta(
    'contaId',
  );
  @override
  late final GeneratedColumn<String> contaId = GeneratedColumn<String>(
    'conta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contaDestinoIdMeta = const VerificationMeta(
    'contaDestinoId',
  );
  @override
  late final GeneratedColumn<String> contaDestinoId = GeneratedColumn<String>(
    'conta_destino_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cartaoCreditoIdMeta = const VerificationMeta(
    'cartaoCreditoId',
  );
  @override
  late final GeneratedColumn<String> cartaoCreditoId = GeneratedColumn<String>(
    'cartao_credito_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _faturaIdMeta = const VerificationMeta(
    'faturaId',
  );
  @override
  late final GeneratedColumn<String> faturaId = GeneratedColumn<String>(
    'fatura_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _devedorContatoIdMeta = const VerificationMeta(
    'devedorContatoId',
  );
  @override
  late final GeneratedColumn<String> devedorContatoId = GeneratedColumn<String>(
    'devedor_contato_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _credorContatoIdMeta = const VerificationMeta(
    'credorContatoId',
  );
  @override
  late final GeneratedColumn<String> credorContatoId = GeneratedColumn<String>(
    'credor_contato_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<
    List<DivisaoTransacaoModel>,
    String
  >
  divisoes =
      GeneratedColumn<String>(
        'divisoes',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<DivisaoTransacaoModel>>(
        $TransacaosTable.$converterdivisoes,
      );
  @override
  late final GeneratedColumnWithTypeConverter<
    TransacaoRecorrenciaModel?,
    String
  >
  recorrencia =
      GeneratedColumn<String>(
        'recorrencia',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<TransacaoRecorrenciaModel?>(
        $TransacaosTable.$converterrecorrencian,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    descricao,
    valor,
    tipo,
    dataCompetencia,
    dataCompra,
    consolidada,
    contaId,
    contaDestinoId,
    cartaoCreditoId,
    faturaId,
    categoriaId,
    devedorContatoId,
    credorContatoId,
    divisoes,
    recorrencia,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transacaos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transacao> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('data_competencia')) {
      context.handle(
        _dataCompetenciaMeta,
        dataCompetencia.isAcceptableOrUnknown(
          data['data_competencia']!,
          _dataCompetenciaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataCompetenciaMeta);
    }
    if (data.containsKey('data_compra')) {
      context.handle(
        _dataCompraMeta,
        dataCompra.isAcceptableOrUnknown(data['data_compra']!, _dataCompraMeta),
      );
    }
    if (data.containsKey('consolidada')) {
      context.handle(
        _consolidadaMeta,
        consolidada.isAcceptableOrUnknown(
          data['consolidada']!,
          _consolidadaMeta,
        ),
      );
    }
    if (data.containsKey('conta_id')) {
      context.handle(
        _contaIdMeta,
        contaId.isAcceptableOrUnknown(data['conta_id']!, _contaIdMeta),
      );
    }
    if (data.containsKey('conta_destino_id')) {
      context.handle(
        _contaDestinoIdMeta,
        contaDestinoId.isAcceptableOrUnknown(
          data['conta_destino_id']!,
          _contaDestinoIdMeta,
        ),
      );
    }
    if (data.containsKey('cartao_credito_id')) {
      context.handle(
        _cartaoCreditoIdMeta,
        cartaoCreditoId.isAcceptableOrUnknown(
          data['cartao_credito_id']!,
          _cartaoCreditoIdMeta,
        ),
      );
    }
    if (data.containsKey('fatura_id')) {
      context.handle(
        _faturaIdMeta,
        faturaId.isAcceptableOrUnknown(data['fatura_id']!, _faturaIdMeta),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('devedor_contato_id')) {
      context.handle(
        _devedorContatoIdMeta,
        devedorContatoId.isAcceptableOrUnknown(
          data['devedor_contato_id']!,
          _devedorContatoIdMeta,
        ),
      );
    }
    if (data.containsKey('credor_contato_id')) {
      context.handle(
        _credorContatoIdMeta,
        credorContatoId.isAcceptableOrUnknown(
          data['credor_contato_id']!,
          _credorContatoIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transacao map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transacao(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valor'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      dataCompetencia: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_competencia'],
      )!,
      dataCompra: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_compra'],
      ),
      consolidada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}consolidada'],
      )!,
      contaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conta_id'],
      ),
      contaDestinoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conta_destino_id'],
      ),
      cartaoCreditoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cartao_credito_id'],
      ),
      faturaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fatura_id'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      ),
      devedorContatoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}devedor_contato_id'],
      ),
      credorContatoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credor_contato_id'],
      ),
      divisoes: $TransacaosTable.$converterdivisoes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}divisoes'],
        )!,
      ),
      recorrencia: $TransacaosTable.$converterrecorrencian.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recorrencia'],
        ),
      ),
    );
  }

  @override
  $TransacaosTable createAlias(String alias) {
    return $TransacaosTable(attachedDatabase, alias);
  }

  static TypeConverter<List<DivisaoTransacaoModel>, String> $converterdivisoes =
      const DivisaoConverter();
  static TypeConverter<TransacaoRecorrenciaModel, String>
  $converterrecorrencia = const RecorrenciaConverter();
  static TypeConverter<TransacaoRecorrenciaModel?, String?>
  $converterrecorrencian = NullAwareTypeConverter.wrap($converterrecorrencia);
}

class Transacao extends DataClass implements Insertable<Transacao> {
  final int id;
  final String remoteId;
  final String descricao;
  final double valor;
  final String tipo;
  final DateTime dataCompetencia;
  final DateTime? dataCompra;
  final bool consolidada;
  final String? contaId;
  final String? contaDestinoId;
  final String? cartaoCreditoId;
  final String? faturaId;
  final String? categoriaId;
  final String? devedorContatoId;
  final String? credorContatoId;
  final List<DivisaoTransacaoModel> divisoes;
  final TransacaoRecorrenciaModel? recorrencia;
  const Transacao({
    required this.id,
    required this.remoteId,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.dataCompetencia,
    this.dataCompra,
    required this.consolidada,
    this.contaId,
    this.contaDestinoId,
    this.cartaoCreditoId,
    this.faturaId,
    this.categoriaId,
    this.devedorContatoId,
    this.credorContatoId,
    required this.divisoes,
    this.recorrencia,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remote_id'] = Variable<String>(remoteId);
    map['descricao'] = Variable<String>(descricao);
    map['valor'] = Variable<double>(valor);
    map['tipo'] = Variable<String>(tipo);
    map['data_competencia'] = Variable<DateTime>(dataCompetencia);
    if (!nullToAbsent || dataCompra != null) {
      map['data_compra'] = Variable<DateTime>(dataCompra);
    }
    map['consolidada'] = Variable<bool>(consolidada);
    if (!nullToAbsent || contaId != null) {
      map['conta_id'] = Variable<String>(contaId);
    }
    if (!nullToAbsent || contaDestinoId != null) {
      map['conta_destino_id'] = Variable<String>(contaDestinoId);
    }
    if (!nullToAbsent || cartaoCreditoId != null) {
      map['cartao_credito_id'] = Variable<String>(cartaoCreditoId);
    }
    if (!nullToAbsent || faturaId != null) {
      map['fatura_id'] = Variable<String>(faturaId);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<String>(categoriaId);
    }
    if (!nullToAbsent || devedorContatoId != null) {
      map['devedor_contato_id'] = Variable<String>(devedorContatoId);
    }
    if (!nullToAbsent || credorContatoId != null) {
      map['credor_contato_id'] = Variable<String>(credorContatoId);
    }
    {
      map['divisoes'] = Variable<String>(
        $TransacaosTable.$converterdivisoes.toSql(divisoes),
      );
    }
    if (!nullToAbsent || recorrencia != null) {
      map['recorrencia'] = Variable<String>(
        $TransacaosTable.$converterrecorrencian.toSql(recorrencia),
      );
    }
    return map;
  }

  TransacaosCompanion toCompanion(bool nullToAbsent) {
    return TransacaosCompanion(
      id: Value(id),
      remoteId: Value(remoteId),
      descricao: Value(descricao),
      valor: Value(valor),
      tipo: Value(tipo),
      dataCompetencia: Value(dataCompetencia),
      dataCompra: dataCompra == null && nullToAbsent
          ? const Value.absent()
          : Value(dataCompra),
      consolidada: Value(consolidada),
      contaId: contaId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaId),
      contaDestinoId: contaDestinoId == null && nullToAbsent
          ? const Value.absent()
          : Value(contaDestinoId),
      cartaoCreditoId: cartaoCreditoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cartaoCreditoId),
      faturaId: faturaId == null && nullToAbsent
          ? const Value.absent()
          : Value(faturaId),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      devedorContatoId: devedorContatoId == null && nullToAbsent
          ? const Value.absent()
          : Value(devedorContatoId),
      credorContatoId: credorContatoId == null && nullToAbsent
          ? const Value.absent()
          : Value(credorContatoId),
      divisoes: Value(divisoes),
      recorrencia: recorrencia == null && nullToAbsent
          ? const Value.absent()
          : Value(recorrencia),
    );
  }

  factory Transacao.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transacao(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      descricao: serializer.fromJson<String>(json['descricao']),
      valor: serializer.fromJson<double>(json['valor']),
      tipo: serializer.fromJson<String>(json['tipo']),
      dataCompetencia: serializer.fromJson<DateTime>(json['dataCompetencia']),
      dataCompra: serializer.fromJson<DateTime?>(json['dataCompra']),
      consolidada: serializer.fromJson<bool>(json['consolidada']),
      contaId: serializer.fromJson<String?>(json['contaId']),
      contaDestinoId: serializer.fromJson<String?>(json['contaDestinoId']),
      cartaoCreditoId: serializer.fromJson<String?>(json['cartaoCreditoId']),
      faturaId: serializer.fromJson<String?>(json['faturaId']),
      categoriaId: serializer.fromJson<String?>(json['categoriaId']),
      devedorContatoId: serializer.fromJson<String?>(json['devedorContatoId']),
      credorContatoId: serializer.fromJson<String?>(json['credorContatoId']),
      divisoes: serializer.fromJson<List<DivisaoTransacaoModel>>(
        json['divisoes'],
      ),
      recorrencia: serializer.fromJson<TransacaoRecorrenciaModel?>(
        json['recorrencia'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String>(remoteId),
      'descricao': serializer.toJson<String>(descricao),
      'valor': serializer.toJson<double>(valor),
      'tipo': serializer.toJson<String>(tipo),
      'dataCompetencia': serializer.toJson<DateTime>(dataCompetencia),
      'dataCompra': serializer.toJson<DateTime?>(dataCompra),
      'consolidada': serializer.toJson<bool>(consolidada),
      'contaId': serializer.toJson<String?>(contaId),
      'contaDestinoId': serializer.toJson<String?>(contaDestinoId),
      'cartaoCreditoId': serializer.toJson<String?>(cartaoCreditoId),
      'faturaId': serializer.toJson<String?>(faturaId),
      'categoriaId': serializer.toJson<String?>(categoriaId),
      'devedorContatoId': serializer.toJson<String?>(devedorContatoId),
      'credorContatoId': serializer.toJson<String?>(credorContatoId),
      'divisoes': serializer.toJson<List<DivisaoTransacaoModel>>(divisoes),
      'recorrencia': serializer.toJson<TransacaoRecorrenciaModel?>(recorrencia),
    };
  }

  Transacao copyWith({
    int? id,
    String? remoteId,
    String? descricao,
    double? valor,
    String? tipo,
    DateTime? dataCompetencia,
    Value<DateTime?> dataCompra = const Value.absent(),
    bool? consolidada,
    Value<String?> contaId = const Value.absent(),
    Value<String?> contaDestinoId = const Value.absent(),
    Value<String?> cartaoCreditoId = const Value.absent(),
    Value<String?> faturaId = const Value.absent(),
    Value<String?> categoriaId = const Value.absent(),
    Value<String?> devedorContatoId = const Value.absent(),
    Value<String?> credorContatoId = const Value.absent(),
    List<DivisaoTransacaoModel>? divisoes,
    Value<TransacaoRecorrenciaModel?> recorrencia = const Value.absent(),
  }) => Transacao(
    id: id ?? this.id,
    remoteId: remoteId ?? this.remoteId,
    descricao: descricao ?? this.descricao,
    valor: valor ?? this.valor,
    tipo: tipo ?? this.tipo,
    dataCompetencia: dataCompetencia ?? this.dataCompetencia,
    dataCompra: dataCompra.present ? dataCompra.value : this.dataCompra,
    consolidada: consolidada ?? this.consolidada,
    contaId: contaId.present ? contaId.value : this.contaId,
    contaDestinoId: contaDestinoId.present
        ? contaDestinoId.value
        : this.contaDestinoId,
    cartaoCreditoId: cartaoCreditoId.present
        ? cartaoCreditoId.value
        : this.cartaoCreditoId,
    faturaId: faturaId.present ? faturaId.value : this.faturaId,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    devedorContatoId: devedorContatoId.present
        ? devedorContatoId.value
        : this.devedorContatoId,
    credorContatoId: credorContatoId.present
        ? credorContatoId.value
        : this.credorContatoId,
    divisoes: divisoes ?? this.divisoes,
    recorrencia: recorrencia.present ? recorrencia.value : this.recorrencia,
  );
  Transacao copyWithCompanion(TransacaosCompanion data) {
    return Transacao(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      valor: data.valor.present ? data.valor.value : this.valor,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      dataCompetencia: data.dataCompetencia.present
          ? data.dataCompetencia.value
          : this.dataCompetencia,
      dataCompra: data.dataCompra.present
          ? data.dataCompra.value
          : this.dataCompra,
      consolidada: data.consolidada.present
          ? data.consolidada.value
          : this.consolidada,
      contaId: data.contaId.present ? data.contaId.value : this.contaId,
      contaDestinoId: data.contaDestinoId.present
          ? data.contaDestinoId.value
          : this.contaDestinoId,
      cartaoCreditoId: data.cartaoCreditoId.present
          ? data.cartaoCreditoId.value
          : this.cartaoCreditoId,
      faturaId: data.faturaId.present ? data.faturaId.value : this.faturaId,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      devedorContatoId: data.devedorContatoId.present
          ? data.devedorContatoId.value
          : this.devedorContatoId,
      credorContatoId: data.credorContatoId.present
          ? data.credorContatoId.value
          : this.credorContatoId,
      divisoes: data.divisoes.present ? data.divisoes.value : this.divisoes,
      recorrencia: data.recorrencia.present
          ? data.recorrencia.value
          : this.recorrencia,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transacao(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('tipo: $tipo, ')
          ..write('dataCompetencia: $dataCompetencia, ')
          ..write('dataCompra: $dataCompra, ')
          ..write('consolidada: $consolidada, ')
          ..write('contaId: $contaId, ')
          ..write('contaDestinoId: $contaDestinoId, ')
          ..write('cartaoCreditoId: $cartaoCreditoId, ')
          ..write('faturaId: $faturaId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('devedorContatoId: $devedorContatoId, ')
          ..write('credorContatoId: $credorContatoId, ')
          ..write('divisoes: $divisoes, ')
          ..write('recorrencia: $recorrencia')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    descricao,
    valor,
    tipo,
    dataCompetencia,
    dataCompra,
    consolidada,
    contaId,
    contaDestinoId,
    cartaoCreditoId,
    faturaId,
    categoriaId,
    devedorContatoId,
    credorContatoId,
    divisoes,
    recorrencia,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transacao &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.descricao == this.descricao &&
          other.valor == this.valor &&
          other.tipo == this.tipo &&
          other.dataCompetencia == this.dataCompetencia &&
          other.dataCompra == this.dataCompra &&
          other.consolidada == this.consolidada &&
          other.contaId == this.contaId &&
          other.contaDestinoId == this.contaDestinoId &&
          other.cartaoCreditoId == this.cartaoCreditoId &&
          other.faturaId == this.faturaId &&
          other.categoriaId == this.categoriaId &&
          other.devedorContatoId == this.devedorContatoId &&
          other.credorContatoId == this.credorContatoId &&
          other.divisoes == this.divisoes &&
          other.recorrencia == this.recorrencia);
}

class TransacaosCompanion extends UpdateCompanion<Transacao> {
  final Value<int> id;
  final Value<String> remoteId;
  final Value<String> descricao;
  final Value<double> valor;
  final Value<String> tipo;
  final Value<DateTime> dataCompetencia;
  final Value<DateTime?> dataCompra;
  final Value<bool> consolidada;
  final Value<String?> contaId;
  final Value<String?> contaDestinoId;
  final Value<String?> cartaoCreditoId;
  final Value<String?> faturaId;
  final Value<String?> categoriaId;
  final Value<String?> devedorContatoId;
  final Value<String?> credorContatoId;
  final Value<List<DivisaoTransacaoModel>> divisoes;
  final Value<TransacaoRecorrenciaModel?> recorrencia;
  const TransacaosCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.descricao = const Value.absent(),
    this.valor = const Value.absent(),
    this.tipo = const Value.absent(),
    this.dataCompetencia = const Value.absent(),
    this.dataCompra = const Value.absent(),
    this.consolidada = const Value.absent(),
    this.contaId = const Value.absent(),
    this.contaDestinoId = const Value.absent(),
    this.cartaoCreditoId = const Value.absent(),
    this.faturaId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.devedorContatoId = const Value.absent(),
    this.credorContatoId = const Value.absent(),
    this.divisoes = const Value.absent(),
    this.recorrencia = const Value.absent(),
  });
  TransacaosCompanion.insert({
    this.id = const Value.absent(),
    required String remoteId,
    required String descricao,
    required double valor,
    required String tipo,
    required DateTime dataCompetencia,
    this.dataCompra = const Value.absent(),
    this.consolidada = const Value.absent(),
    this.contaId = const Value.absent(),
    this.contaDestinoId = const Value.absent(),
    this.cartaoCreditoId = const Value.absent(),
    this.faturaId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.devedorContatoId = const Value.absent(),
    this.credorContatoId = const Value.absent(),
    required List<DivisaoTransacaoModel> divisoes,
    this.recorrencia = const Value.absent(),
  }) : remoteId = Value(remoteId),
       descricao = Value(descricao),
       valor = Value(valor),
       tipo = Value(tipo),
       dataCompetencia = Value(dataCompetencia),
       divisoes = Value(divisoes);
  static Insertable<Transacao> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? descricao,
    Expression<double>? valor,
    Expression<String>? tipo,
    Expression<DateTime>? dataCompetencia,
    Expression<DateTime>? dataCompra,
    Expression<bool>? consolidada,
    Expression<String>? contaId,
    Expression<String>? contaDestinoId,
    Expression<String>? cartaoCreditoId,
    Expression<String>? faturaId,
    Expression<String>? categoriaId,
    Expression<String>? devedorContatoId,
    Expression<String>? credorContatoId,
    Expression<String>? divisoes,
    Expression<String>? recorrencia,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (descricao != null) 'descricao': descricao,
      if (valor != null) 'valor': valor,
      if (tipo != null) 'tipo': tipo,
      if (dataCompetencia != null) 'data_competencia': dataCompetencia,
      if (dataCompra != null) 'data_compra': dataCompra,
      if (consolidada != null) 'consolidada': consolidada,
      if (contaId != null) 'conta_id': contaId,
      if (contaDestinoId != null) 'conta_destino_id': contaDestinoId,
      if (cartaoCreditoId != null) 'cartao_credito_id': cartaoCreditoId,
      if (faturaId != null) 'fatura_id': faturaId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (devedorContatoId != null) 'devedor_contato_id': devedorContatoId,
      if (credorContatoId != null) 'credor_contato_id': credorContatoId,
      if (divisoes != null) 'divisoes': divisoes,
      if (recorrencia != null) 'recorrencia': recorrencia,
    });
  }

  TransacaosCompanion copyWith({
    Value<int>? id,
    Value<String>? remoteId,
    Value<String>? descricao,
    Value<double>? valor,
    Value<String>? tipo,
    Value<DateTime>? dataCompetencia,
    Value<DateTime?>? dataCompra,
    Value<bool>? consolidada,
    Value<String?>? contaId,
    Value<String?>? contaDestinoId,
    Value<String?>? cartaoCreditoId,
    Value<String?>? faturaId,
    Value<String?>? categoriaId,
    Value<String?>? devedorContatoId,
    Value<String?>? credorContatoId,
    Value<List<DivisaoTransacaoModel>>? divisoes,
    Value<TransacaoRecorrenciaModel?>? recorrencia,
  }) {
    return TransacaosCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      tipo: tipo ?? this.tipo,
      dataCompetencia: dataCompetencia ?? this.dataCompetencia,
      dataCompra: dataCompra ?? this.dataCompra,
      consolidada: consolidada ?? this.consolidada,
      contaId: contaId ?? this.contaId,
      contaDestinoId: contaDestinoId ?? this.contaDestinoId,
      cartaoCreditoId: cartaoCreditoId ?? this.cartaoCreditoId,
      faturaId: faturaId ?? this.faturaId,
      categoriaId: categoriaId ?? this.categoriaId,
      devedorContatoId: devedorContatoId ?? this.devedorContatoId,
      credorContatoId: credorContatoId ?? this.credorContatoId,
      divisoes: divisoes ?? this.divisoes,
      recorrencia: recorrencia ?? this.recorrencia,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (valor.present) {
      map['valor'] = Variable<double>(valor.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (dataCompetencia.present) {
      map['data_competencia'] = Variable<DateTime>(dataCompetencia.value);
    }
    if (dataCompra.present) {
      map['data_compra'] = Variable<DateTime>(dataCompra.value);
    }
    if (consolidada.present) {
      map['consolidada'] = Variable<bool>(consolidada.value);
    }
    if (contaId.present) {
      map['conta_id'] = Variable<String>(contaId.value);
    }
    if (contaDestinoId.present) {
      map['conta_destino_id'] = Variable<String>(contaDestinoId.value);
    }
    if (cartaoCreditoId.present) {
      map['cartao_credito_id'] = Variable<String>(cartaoCreditoId.value);
    }
    if (faturaId.present) {
      map['fatura_id'] = Variable<String>(faturaId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (devedorContatoId.present) {
      map['devedor_contato_id'] = Variable<String>(devedorContatoId.value);
    }
    if (credorContatoId.present) {
      map['credor_contato_id'] = Variable<String>(credorContatoId.value);
    }
    if (divisoes.present) {
      map['divisoes'] = Variable<String>(
        $TransacaosTable.$converterdivisoes.toSql(divisoes.value),
      );
    }
    if (recorrencia.present) {
      map['recorrencia'] = Variable<String>(
        $TransacaosTable.$converterrecorrencian.toSql(recorrencia.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransacaosCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('tipo: $tipo, ')
          ..write('dataCompetencia: $dataCompetencia, ')
          ..write('dataCompra: $dataCompra, ')
          ..write('consolidada: $consolidada, ')
          ..write('contaId: $contaId, ')
          ..write('contaDestinoId: $contaDestinoId, ')
          ..write('cartaoCreditoId: $cartaoCreditoId, ')
          ..write('faturaId: $faturaId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('devedorContatoId: $devedorContatoId, ')
          ..write('credorContatoId: $credorContatoId, ')
          ..write('divisoes: $divisoes, ')
          ..write('recorrencia: $recorrencia')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $TarefaHabitosTable tarefaHabitos = $TarefaHabitosTable(this);
  late final $HistoricoTarefasHabitosTable historicoTarefasHabitos =
      $HistoricoTarefasHabitosTable(this);
  late final $ContasTable contas = $ContasTable(this);
  late final $ContatosTable contatos = $ContatosTable(this);
  late final $CategoriaTransacoesTable categoriaTransacoes =
      $CategoriaTransacoesTable(this);
  late final $CartoesCreditoTable cartoesCredito = $CartoesCreditoTable(this);
  late final $FaturasTable faturas = $FaturasTable(this);
  late final $TransacaosTable transacaos = $TransacaosTable(this);
  late final Index idxTarefaUsuario = Index(
    'idx_tarefa_usuario',
    'CREATE INDEX idx_tarefa_usuario ON tarefa_habitos (usuario)',
  );
  late final Index idxTarefaTipo = Index(
    'idx_tarefa_tipo',
    'CREATE INDEX idx_tarefa_tipo ON tarefa_habitos (tipo)',
  );
  late final Index idxTarefaArquivado = Index(
    'idx_tarefa_arquivado',
    'CREATE INDEX idx_tarefa_arquivado ON tarefa_habitos (arquivado)',
  );
  late final Index idxHistoricoUsuario = Index(
    'idx_historico_usuario',
    'CREATE INDEX idx_historico_usuario ON historico_tarefas_habitos (usuario)',
  );
  late final Index idxHistoricoTarefa = Index(
    'idx_historico_tarefa',
    'CREATE INDEX idx_historico_tarefa ON historico_tarefas_habitos (tarefa_habito_id)',
  );
  late final Index idxHistoricoCreated = Index(
    'idx_historico_created',
    'CREATE INDEX idx_historico_created ON historico_tarefas_habitos (created_at)',
  );
  late final Index idxContasUser = Index(
    'idx_contas_user',
    'CREATE INDEX idx_contas_user ON contas (user_id)',
  );
  late final Index idxContatosOwner = Index(
    'idx_contatos_owner',
    'CREATE INDEX idx_contatos_owner ON contatos (owner_id)',
  );
  late final Index idxContatosUser = Index(
    'idx_contatos_user',
    'CREATE INDEX idx_contatos_user ON contatos (user_id)',
  );
  late final Index idxCategoriaTransacoesUser = Index(
    'idx_categoria_transacoes_user',
    'CREATE INDEX idx_categoria_transacoes_user ON categoria_transacoes (user_id)',
  );
  late final Index idxCartoesUser = Index(
    'idx_cartoes_user',
    'CREATE INDEX idx_cartoes_user ON cartoes_credito (user_id)',
  );
  late final Index idxCartoesArquivado = Index(
    'idx_cartoes_arquivado',
    'CREATE INDEX idx_cartoes_arquivado ON cartoes_credito (arquivado)',
  );
  late final Index idxFaturasUser = Index(
    'idx_faturas_user',
    'CREATE INDEX idx_faturas_user ON faturas (user_id)',
  );
  late final Index idxFaturasCartao = Index(
    'idx_faturas_cartao',
    'CREATE INDEX idx_faturas_cartao ON faturas (cartao_id)',
  );
  late final Index idxFaturasAnoMes = Index(
    'idx_faturas_ano_mes',
    'CREATE INDEX idx_faturas_ano_mes ON faturas (ano, mes)',
  );
  late final Index idxTransacaoCompetencia = Index(
    'idx_transacao_competencia',
    'CREATE INDEX idx_transacao_competencia ON transacaos (data_competencia)',
  );
  late final Index idxTransacaoConta = Index(
    'idx_transacao_conta',
    'CREATE INDEX idx_transacao_conta ON transacaos (conta_id)',
  );
  late final Index idxTransacaoContaDestino = Index(
    'idx_transacao_conta_destino',
    'CREATE INDEX idx_transacao_conta_destino ON transacaos (conta_destino_id)',
  );
  late final Index idxTransacaoCategoria = Index(
    'idx_transacao_categoria',
    'CREATE INDEX idx_transacao_categoria ON transacaos (categoria_id)',
  );
  late final Index idxTransacaoCartao = Index(
    'idx_transacao_cartao',
    'CREATE INDEX idx_transacao_cartao ON transacaos (cartao_credito_id)',
  );
  late final Index idxTransacaoFatura = Index(
    'idx_transacao_fatura',
    'CREATE INDEX idx_transacao_fatura ON transacaos (fatura_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    tarefaHabitos,
    historicoTarefasHabitos,
    contas,
    contatos,
    categoriaTransacoes,
    cartoesCredito,
    faturas,
    transacaos,
    idxTarefaUsuario,
    idxTarefaTipo,
    idxTarefaArquivado,
    idxHistoricoUsuario,
    idxHistoricoTarefa,
    idxHistoricoCreated,
    idxContasUser,
    idxContatosOwner,
    idxContatosUser,
    idxCategoriaTransacoesUser,
    idxCartoesUser,
    idxCartoesArquivado,
    idxFaturasUser,
    idxFaturasCartao,
    idxFaturasAnoMes,
    idxTransacaoCompetencia,
    idxTransacaoConta,
    idxTransacaoContaDestino,
    idxTransacaoCategoria,
    idxTransacaoCartao,
    idxTransacaoFatura,
  ];
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      required String key,
      required String value,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String> value,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
          }) => AppSettingsCompanion(id: id, key: key, value: value),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String key,
            required String value,
          }) => AppSettingsCompanion.insert(id: id, key: key, value: value),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$TarefaHabitosTableCreateCompanionBuilder =
    TarefaHabitosCompanion Function({
      Value<int> id,
      required String remoteId,
      required String nome,
      required String tipo,
      required String usuario,
      required bool concluida,
      Value<bool> arquivado,
      Value<DateTime?> agendamento,
      Value<int?> duration,
      required List<TarefaHabitoQtdModel> metas,
    });
typedef $$TarefaHabitosTableUpdateCompanionBuilder =
    TarefaHabitosCompanion Function({
      Value<int> id,
      Value<String> remoteId,
      Value<String> nome,
      Value<String> tipo,
      Value<String> usuario,
      Value<bool> concluida,
      Value<bool> arquivado,
      Value<DateTime?> agendamento,
      Value<int?> duration,
      Value<List<TarefaHabitoQtdModel>> metas,
    });

class $$TarefaHabitosTableFilterComposer
    extends Composer<_$AppDatabase, $TarefaHabitosTable> {
  $$TarefaHabitosTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get concluida => $composableBuilder(
    column: $table.concluida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get agendamento => $composableBuilder(
    column: $table.agendamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<TarefaHabitoQtdModel>,
    List<TarefaHabitoQtdModel>,
    String
  >
  get metas => $composableBuilder(
    column: $table.metas,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$TarefaHabitosTableOrderingComposer
    extends Composer<_$AppDatabase, $TarefaHabitosTable> {
  $$TarefaHabitosTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get concluida => $composableBuilder(
    column: $table.concluida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get agendamento => $composableBuilder(
    column: $table.agendamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metas => $composableBuilder(
    column: $table.metas,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TarefaHabitosTableAnnotationComposer
    extends Composer<_$AppDatabase, $TarefaHabitosTable> {
  $$TarefaHabitosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get usuario =>
      $composableBuilder(column: $table.usuario, builder: (column) => column);

  GeneratedColumn<bool> get concluida =>
      $composableBuilder(column: $table.concluida, builder: (column) => column);

  GeneratedColumn<bool> get arquivado =>
      $composableBuilder(column: $table.arquivado, builder: (column) => column);

  GeneratedColumn<DateTime> get agendamento => $composableBuilder(
    column: $table.agendamento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<TarefaHabitoQtdModel>, String>
  get metas =>
      $composableBuilder(column: $table.metas, builder: (column) => column);
}

class $$TarefaHabitosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TarefaHabitosTable,
          TarefaHabito,
          $$TarefaHabitosTableFilterComposer,
          $$TarefaHabitosTableOrderingComposer,
          $$TarefaHabitosTableAnnotationComposer,
          $$TarefaHabitosTableCreateCompanionBuilder,
          $$TarefaHabitosTableUpdateCompanionBuilder,
          (
            TarefaHabito,
            BaseReferences<_$AppDatabase, $TarefaHabitosTable, TarefaHabito>,
          ),
          TarefaHabito,
          PrefetchHooks Function()
        > {
  $$TarefaHabitosTableTableManager(_$AppDatabase db, $TarefaHabitosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TarefaHabitosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TarefaHabitosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TarefaHabitosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> usuario = const Value.absent(),
                Value<bool> concluida = const Value.absent(),
                Value<bool> arquivado = const Value.absent(),
                Value<DateTime?> agendamento = const Value.absent(),
                Value<int?> duration = const Value.absent(),
                Value<List<TarefaHabitoQtdModel>> metas = const Value.absent(),
              }) => TarefaHabitosCompanion(
                id: id,
                remoteId: remoteId,
                nome: nome,
                tipo: tipo,
                usuario: usuario,
                concluida: concluida,
                arquivado: arquivado,
                agendamento: agendamento,
                duration: duration,
                metas: metas,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String nome,
                required String tipo,
                required String usuario,
                required bool concluida,
                Value<bool> arquivado = const Value.absent(),
                Value<DateTime?> agendamento = const Value.absent(),
                Value<int?> duration = const Value.absent(),
                required List<TarefaHabitoQtdModel> metas,
              }) => TarefaHabitosCompanion.insert(
                id: id,
                remoteId: remoteId,
                nome: nome,
                tipo: tipo,
                usuario: usuario,
                concluida: concluida,
                arquivado: arquivado,
                agendamento: agendamento,
                duration: duration,
                metas: metas,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TarefaHabitosTable, TarefaHabito>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TarefaHabitosTable,
                    TarefaHabito
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TarefaHabitosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TarefaHabitosTable,
      TarefaHabito,
      $$TarefaHabitosTableFilterComposer,
      $$TarefaHabitosTableOrderingComposer,
      $$TarefaHabitosTableAnnotationComposer,
      $$TarefaHabitosTableCreateCompanionBuilder,
      $$TarefaHabitosTableUpdateCompanionBuilder,
      (
        TarefaHabito,
        BaseReferences<_$AppDatabase, $TarefaHabitosTable, TarefaHabito>,
      ),
      TarefaHabito,
      PrefetchHooks Function()
    >;
typedef $$HistoricoTarefasHabitosTableCreateCompanionBuilder =
    HistoricoTarefasHabitosCompanion Function({
      Value<int> id,
      required String remoteId,
      required String usuario,
      required String tarefaHabitoId,
      required DateTime createdAt,
    });
typedef $$HistoricoTarefasHabitosTableUpdateCompanionBuilder =
    HistoricoTarefasHabitosCompanion Function({
      Value<int> id,
      Value<String> remoteId,
      Value<String> usuario,
      Value<String> tarefaHabitoId,
      Value<DateTime> createdAt,
    });

class $$HistoricoTarefasHabitosTableFilterComposer
    extends Composer<_$AppDatabase, $HistoricoTarefasHabitosTable> {
  $$HistoricoTarefasHabitosTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tarefaHabitoId => $composableBuilder(
    column: $table.tarefaHabitoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoricoTarefasHabitosTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoricoTarefasHabitosTable> {
  $$HistoricoTarefasHabitosTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tarefaHabitoId => $composableBuilder(
    column: $table.tarefaHabitoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoricoTarefasHabitosTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoricoTarefasHabitosTable> {
  $$HistoricoTarefasHabitosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get usuario =>
      $composableBuilder(column: $table.usuario, builder: (column) => column);

  GeneratedColumn<String> get tarefaHabitoId => $composableBuilder(
    column: $table.tarefaHabitoId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HistoricoTarefasHabitosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoricoTarefasHabitosTable,
          HistoricoTarefasHabito,
          $$HistoricoTarefasHabitosTableFilterComposer,
          $$HistoricoTarefasHabitosTableOrderingComposer,
          $$HistoricoTarefasHabitosTableAnnotationComposer,
          $$HistoricoTarefasHabitosTableCreateCompanionBuilder,
          $$HistoricoTarefasHabitosTableUpdateCompanionBuilder,
          (
            HistoricoTarefasHabito,
            BaseReferences<
              _$AppDatabase,
              $HistoricoTarefasHabitosTable,
              HistoricoTarefasHabito
            >,
          ),
          HistoricoTarefasHabito,
          PrefetchHooks Function()
        > {
  $$HistoricoTarefasHabitosTableTableManager(
    _$AppDatabase db,
    $HistoricoTarefasHabitosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoricoTarefasHabitosTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$HistoricoTarefasHabitosTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HistoricoTarefasHabitosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> usuario = const Value.absent(),
                Value<String> tarefaHabitoId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HistoricoTarefasHabitosCompanion(
                id: id,
                remoteId: remoteId,
                usuario: usuario,
                tarefaHabitoId: tarefaHabitoId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String usuario,
                required String tarefaHabitoId,
                required DateTime createdAt,
              }) => HistoricoTarefasHabitosCompanion.insert(
                id: id,
                remoteId: remoteId,
                usuario: usuario,
                tarefaHabitoId: tarefaHabitoId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $HistoricoTarefasHabitosTable,
                    HistoricoTarefasHabito
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HistoricoTarefasHabitosTable,
                    HistoricoTarefasHabito
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoricoTarefasHabitosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoricoTarefasHabitosTable,
      HistoricoTarefasHabito,
      $$HistoricoTarefasHabitosTableFilterComposer,
      $$HistoricoTarefasHabitosTableOrderingComposer,
      $$HistoricoTarefasHabitosTableAnnotationComposer,
      $$HistoricoTarefasHabitosTableCreateCompanionBuilder,
      $$HistoricoTarefasHabitosTableUpdateCompanionBuilder,
      (
        HistoricoTarefasHabito,
        BaseReferences<
          _$AppDatabase,
          $HistoricoTarefasHabitosTable,
          HistoricoTarefasHabito
        >,
      ),
      HistoricoTarefasHabito,
      PrefetchHooks Function()
    >;
typedef $$ContasTableCreateCompanionBuilder = ContasCompanion Function({
  Value<int> id,
  required String remoteId,
  required String name,
  required String userId,
  required double saldoAtual,
});
typedef $$ContasTableUpdateCompanionBuilder = ContasCompanion Function({
  Value<int> id,
  Value<String> remoteId,
  Value<String> name,
  Value<String> userId,
  Value<double> saldoAtual,
});

class $$ContasTableFilterComposer
    extends Composer<_$AppDatabase, $ContasTable> {
  $$ContasTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoAtual => $composableBuilder(
    column: $table.saldoAtual,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContasTableOrderingComposer
    extends Composer<_$AppDatabase, $ContasTable> {
  $$ContasTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoAtual => $composableBuilder(
    column: $table.saldoAtual,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContasTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContasTable> {
  $$ContasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<double> get saldoAtual => $composableBuilder(
    column: $table.saldoAtual,
    builder: (column) => column,
  );
}

class $$ContasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContasTable,
          Conta,
          $$ContasTableFilterComposer,
          $$ContasTableOrderingComposer,
          $$ContasTableAnnotationComposer,
          $$ContasTableCreateCompanionBuilder,
          $$ContasTableUpdateCompanionBuilder,
          (Conta, BaseReferences<_$AppDatabase, $ContasTable, Conta>),
          Conta,
          PrefetchHooks Function()
        > {
  $$ContasTableTableManager(_$AppDatabase db, $ContasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<double> saldoAtual = const Value.absent(),
              }) => ContasCompanion(
                id: id,
                remoteId: remoteId,
                name: name,
                userId: userId,
                saldoAtual: saldoAtual,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String name,
                required String userId,
                required double saldoAtual,
              }) => ContasCompanion.insert(
                id: id,
                remoteId: remoteId,
                name: name,
                userId: userId,
                saldoAtual: saldoAtual,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContasTable, Conta>(table),
                  BaseReferences<_$AppDatabase, $ContasTable, Conta>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContasTable,
      Conta,
      $$ContasTableFilterComposer,
      $$ContasTableOrderingComposer,
      $$ContasTableAnnotationComposer,
      $$ContasTableCreateCompanionBuilder,
      $$ContasTableUpdateCompanionBuilder,
      (Conta, BaseReferences<_$AppDatabase, $ContasTable, Conta>),
      Conta,
      PrefetchHooks Function()
    >;
typedef $$ContatosTableCreateCompanionBuilder = ContatosCompanion Function({
  Value<int> id,
  required String remoteId,
  required String ownerId,
  required String nome,
  Value<String?> telefone,
  Value<String?> email,
  Value<String?> userId,
});
typedef $$ContatosTableUpdateCompanionBuilder = ContatosCompanion Function({
  Value<int> id,
  Value<String> remoteId,
  Value<String> ownerId,
  Value<String> nome,
  Value<String?> telefone,
  Value<String?> email,
  Value<String?> userId,
});

class $$ContatosTableFilterComposer
    extends Composer<_$AppDatabase, $ContatosTable> {
  $$ContatosTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContatosTableOrderingComposer
    extends Composer<_$AppDatabase, $ContatosTable> {
  $$ContatosTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefone => $composableBuilder(
    column: $table.telefone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContatosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContatosTable> {
  $$ContatosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get telefone =>
      $composableBuilder(column: $table.telefone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);
}

class $$ContatosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContatosTable,
          Contato,
          $$ContatosTableFilterComposer,
          $$ContatosTableOrderingComposer,
          $$ContatosTableAnnotationComposer,
          $$ContatosTableCreateCompanionBuilder,
          $$ContatosTableUpdateCompanionBuilder,
          (Contato, BaseReferences<_$AppDatabase, $ContatosTable, Contato>),
          Contato,
          PrefetchHooks Function()
        > {
  $$ContatosTableTableManager(_$AppDatabase db, $ContatosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContatosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContatosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContatosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> telefone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> userId = const Value.absent(),
              }) => ContatosCompanion(
                id: id,
                remoteId: remoteId,
                ownerId: ownerId,
                nome: nome,
                telefone: telefone,
                email: email,
                userId: userId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String ownerId,
                required String nome,
                Value<String?> telefone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> userId = const Value.absent(),
              }) => ContatosCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerId: ownerId,
                nome: nome,
                telefone: telefone,
                email: email,
                userId: userId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContatosTable, Contato>(table),
                  BaseReferences<_$AppDatabase, $ContatosTable, Contato>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContatosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContatosTable,
      Contato,
      $$ContatosTableFilterComposer,
      $$ContatosTableOrderingComposer,
      $$ContatosTableAnnotationComposer,
      $$ContatosTableCreateCompanionBuilder,
      $$ContatosTableUpdateCompanionBuilder,
      (Contato, BaseReferences<_$AppDatabase, $ContatosTable, Contato>),
      Contato,
      PrefetchHooks Function()
    >;
typedef $$CategoriaTransacoesTableCreateCompanionBuilder =
    CategoriaTransacoesCompanion Function({
      Value<int> id,
      required String remoteId,
      required String nome,
      Value<String?> icone,
      required String corHex,
      required String userId,
    });
typedef $$CategoriaTransacoesTableUpdateCompanionBuilder =
    CategoriaTransacoesCompanion Function({
      Value<int> id,
      Value<String> remoteId,
      Value<String> nome,
      Value<String?> icone,
      Value<String> corHex,
      Value<String> userId,
    });

class $$CategoriaTransacoesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriaTransacoesTable> {
  $$CategoriaTransacoesTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corHex => $composableBuilder(
    column: $table.corHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriaTransacoesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriaTransacoesTable> {
  $$CategoriaTransacoesTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corHex => $composableBuilder(
    column: $table.corHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriaTransacoesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriaTransacoesTable> {
  $$CategoriaTransacoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get icone =>
      $composableBuilder(column: $table.icone, builder: (column) => column);

  GeneratedColumn<String> get corHex =>
      $composableBuilder(column: $table.corHex, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);
}

class $$CategoriaTransacoesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriaTransacoesTable,
          CategoriaTransacoe,
          $$CategoriaTransacoesTableFilterComposer,
          $$CategoriaTransacoesTableOrderingComposer,
          $$CategoriaTransacoesTableAnnotationComposer,
          $$CategoriaTransacoesTableCreateCompanionBuilder,
          $$CategoriaTransacoesTableUpdateCompanionBuilder,
          (
            CategoriaTransacoe,
            BaseReferences<
              _$AppDatabase,
              $CategoriaTransacoesTable,
              CategoriaTransacoe
            >,
          ),
          CategoriaTransacoe,
          PrefetchHooks Function()
        > {
  $$CategoriaTransacoesTableTableManager(
    _$AppDatabase db,
    $CategoriaTransacoesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriaTransacoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriaTransacoesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CategoriaTransacoesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> icone = const Value.absent(),
                Value<String> corHex = const Value.absent(),
                Value<String> userId = const Value.absent(),
              }) => CategoriaTransacoesCompanion(
                id: id,
                remoteId: remoteId,
                nome: nome,
                icone: icone,
                corHex: corHex,
                userId: userId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String nome,
                Value<String?> icone = const Value.absent(),
                required String corHex,
                required String userId,
              }) => CategoriaTransacoesCompanion.insert(
                id: id,
                remoteId: remoteId,
                nome: nome,
                icone: icone,
                corHex: corHex,
                userId: userId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriaTransacoesTable, CategoriaTransacoe>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoriaTransacoesTable,
                    CategoriaTransacoe
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriaTransacoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriaTransacoesTable,
      CategoriaTransacoe,
      $$CategoriaTransacoesTableFilterComposer,
      $$CategoriaTransacoesTableOrderingComposer,
      $$CategoriaTransacoesTableAnnotationComposer,
      $$CategoriaTransacoesTableCreateCompanionBuilder,
      $$CategoriaTransacoesTableUpdateCompanionBuilder,
      (
        CategoriaTransacoe,
        BaseReferences<
          _$AppDatabase,
          $CategoriaTransacoesTable,
          CategoriaTransacoe
        >,
      ),
      CategoriaTransacoe,
      PrefetchHooks Function()
    >;
typedef $$CartoesCreditoTableCreateCompanionBuilder =
    CartoesCreditoCompanion Function({
      Value<int> id,
      required String remoteId,
      required String userId,
      required String nome,
      Value<String> modoFechamento,
      Value<int> diaFechamento,
      Value<int> diaVencimento,
      Value<double?> limite,
      Value<String?> contaPagamentoId,
      Value<String?> corHex,
      Value<bool> arquivado,
    });
typedef $$CartoesCreditoTableUpdateCompanionBuilder =
    CartoesCreditoCompanion Function({
      Value<int> id,
      Value<String> remoteId,
      Value<String> userId,
      Value<String> nome,
      Value<String> modoFechamento,
      Value<int> diaFechamento,
      Value<int> diaVencimento,
      Value<double?> limite,
      Value<String?> contaPagamentoId,
      Value<String?> corHex,
      Value<bool> arquivado,
    });

class $$CartoesCreditoTableFilterComposer
    extends Composer<_$AppDatabase, $CartoesCreditoTable> {
  $$CartoesCreditoTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modoFechamento => $composableBuilder(
    column: $table.modoFechamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diaFechamento => $composableBuilder(
    column: $table.diaFechamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diaVencimento => $composableBuilder(
    column: $table.diaVencimento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get limite => $composableBuilder(
    column: $table.limite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contaPagamentoId => $composableBuilder(
    column: $table.contaPagamentoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corHex => $composableBuilder(
    column: $table.corHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CartoesCreditoTableOrderingComposer
    extends Composer<_$AppDatabase, $CartoesCreditoTable> {
  $$CartoesCreditoTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modoFechamento => $composableBuilder(
    column: $table.modoFechamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaFechamento => $composableBuilder(
    column: $table.diaFechamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaVencimento => $composableBuilder(
    column: $table.diaVencimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get limite => $composableBuilder(
    column: $table.limite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contaPagamentoId => $composableBuilder(
    column: $table.contaPagamentoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corHex => $composableBuilder(
    column: $table.corHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CartoesCreditoTableAnnotationComposer
    extends Composer<_$AppDatabase, $CartoesCreditoTable> {
  $$CartoesCreditoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get modoFechamento => $composableBuilder(
    column: $table.modoFechamento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diaFechamento => $composableBuilder(
    column: $table.diaFechamento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diaVencimento => $composableBuilder(
    column: $table.diaVencimento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get limite =>
      $composableBuilder(column: $table.limite, builder: (column) => column);

  GeneratedColumn<String> get contaPagamentoId => $composableBuilder(
    column: $table.contaPagamentoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get corHex =>
      $composableBuilder(column: $table.corHex, builder: (column) => column);

  GeneratedColumn<bool> get arquivado =>
      $composableBuilder(column: $table.arquivado, builder: (column) => column);
}

class $$CartoesCreditoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CartoesCreditoTable,
          CartoesCreditoData,
          $$CartoesCreditoTableFilterComposer,
          $$CartoesCreditoTableOrderingComposer,
          $$CartoesCreditoTableAnnotationComposer,
          $$CartoesCreditoTableCreateCompanionBuilder,
          $$CartoesCreditoTableUpdateCompanionBuilder,
          (
            CartoesCreditoData,
            BaseReferences<
              _$AppDatabase,
              $CartoesCreditoTable,
              CartoesCreditoData
            >,
          ),
          CartoesCreditoData,
          PrefetchHooks Function()
        > {
  $$CartoesCreditoTableTableManager(
    _$AppDatabase db,
    $CartoesCreditoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartoesCreditoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CartoesCreditoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CartoesCreditoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> modoFechamento = const Value.absent(),
                Value<int> diaFechamento = const Value.absent(),
                Value<int> diaVencimento = const Value.absent(),
                Value<double?> limite = const Value.absent(),
                Value<String?> contaPagamentoId = const Value.absent(),
                Value<String?> corHex = const Value.absent(),
                Value<bool> arquivado = const Value.absent(),
              }) => CartoesCreditoCompanion(
                id: id,
                remoteId: remoteId,
                userId: userId,
                nome: nome,
                modoFechamento: modoFechamento,
                diaFechamento: diaFechamento,
                diaVencimento: diaVencimento,
                limite: limite,
                contaPagamentoId: contaPagamentoId,
                corHex: corHex,
                arquivado: arquivado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String userId,
                required String nome,
                Value<String> modoFechamento = const Value.absent(),
                Value<int> diaFechamento = const Value.absent(),
                Value<int> diaVencimento = const Value.absent(),
                Value<double?> limite = const Value.absent(),
                Value<String?> contaPagamentoId = const Value.absent(),
                Value<String?> corHex = const Value.absent(),
                Value<bool> arquivado = const Value.absent(),
              }) => CartoesCreditoCompanion.insert(
                id: id,
                remoteId: remoteId,
                userId: userId,
                nome: nome,
                modoFechamento: modoFechamento,
                diaFechamento: diaFechamento,
                diaVencimento: diaVencimento,
                limite: limite,
                contaPagamentoId: contaPagamentoId,
                corHex: corHex,
                arquivado: arquivado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CartoesCreditoTable, CartoesCreditoData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CartoesCreditoTable,
                    CartoesCreditoData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CartoesCreditoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CartoesCreditoTable,
      CartoesCreditoData,
      $$CartoesCreditoTableFilterComposer,
      $$CartoesCreditoTableOrderingComposer,
      $$CartoesCreditoTableAnnotationComposer,
      $$CartoesCreditoTableCreateCompanionBuilder,
      $$CartoesCreditoTableUpdateCompanionBuilder,
      (
        CartoesCreditoData,
        BaseReferences<_$AppDatabase, $CartoesCreditoTable, CartoesCreditoData>,
      ),
      CartoesCreditoData,
      PrefetchHooks Function()
    >;
typedef $$FaturasTableCreateCompanionBuilder = FaturasCompanion Function({
  Value<int> id,
  required String remoteId,
  required String userId,
  required String cartaoId,
  required int ano,
  required int mes,
  required DateTime dataFechamento,
  required DateTime dataVencimento,
  Value<String> status,
  Value<double> valorTotal,
  Value<double> valorPago,
});
typedef $$FaturasTableUpdateCompanionBuilder = FaturasCompanion Function({
  Value<int> id,
  Value<String> remoteId,
  Value<String> userId,
  Value<String> cartaoId,
  Value<int> ano,
  Value<int> mes,
  Value<DateTime> dataFechamento,
  Value<DateTime> dataVencimento,
  Value<String> status,
  Value<double> valorTotal,
  Value<double> valorPago,
});

class $$FaturasTableFilterComposer
    extends Composer<_$AppDatabase, $FaturasTable> {
  $$FaturasTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cartaoId => $composableBuilder(
    column: $table.cartaoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ano => $composableBuilder(
    column: $table.ano,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mes => $composableBuilder(
    column: $table.mes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataVencimento => $composableBuilder(
    column: $table.dataVencimento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valorPago => $composableBuilder(
    column: $table.valorPago,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FaturasTableOrderingComposer
    extends Composer<_$AppDatabase, $FaturasTable> {
  $$FaturasTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cartaoId => $composableBuilder(
    column: $table.cartaoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ano => $composableBuilder(
    column: $table.ano,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mes => $composableBuilder(
    column: $table.mes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataVencimento => $composableBuilder(
    column: $table.dataVencimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valorPago => $composableBuilder(
    column: $table.valorPago,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FaturasTableAnnotationComposer
    extends Composer<_$AppDatabase, $FaturasTable> {
  $$FaturasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get cartaoId =>
      $composableBuilder(column: $table.cartaoId, builder: (column) => column);

  GeneratedColumn<int> get ano =>
      $composableBuilder(column: $table.ano, builder: (column) => column);

  GeneratedColumn<int> get mes =>
      $composableBuilder(column: $table.mes, builder: (column) => column);

  GeneratedColumn<DateTime> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dataVencimento => $composableBuilder(
    column: $table.dataVencimento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valorPago =>
      $composableBuilder(column: $table.valorPago, builder: (column) => column);
}

class $$FaturasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FaturasTable,
          Fatura,
          $$FaturasTableFilterComposer,
          $$FaturasTableOrderingComposer,
          $$FaturasTableAnnotationComposer,
          $$FaturasTableCreateCompanionBuilder,
          $$FaturasTableUpdateCompanionBuilder,
          (Fatura, BaseReferences<_$AppDatabase, $FaturasTable, Fatura>),
          Fatura,
          PrefetchHooks Function()
        > {
  $$FaturasTableTableManager(_$AppDatabase db, $FaturasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FaturasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FaturasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FaturasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> cartaoId = const Value.absent(),
                Value<int> ano = const Value.absent(),
                Value<int> mes = const Value.absent(),
                Value<DateTime> dataFechamento = const Value.absent(),
                Value<DateTime> dataVencimento = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> valorTotal = const Value.absent(),
                Value<double> valorPago = const Value.absent(),
              }) => FaturasCompanion(
                id: id,
                remoteId: remoteId,
                userId: userId,
                cartaoId: cartaoId,
                ano: ano,
                mes: mes,
                dataFechamento: dataFechamento,
                dataVencimento: dataVencimento,
                status: status,
                valorTotal: valorTotal,
                valorPago: valorPago,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String userId,
                required String cartaoId,
                required int ano,
                required int mes,
                required DateTime dataFechamento,
                required DateTime dataVencimento,
                Value<String> status = const Value.absent(),
                Value<double> valorTotal = const Value.absent(),
                Value<double> valorPago = const Value.absent(),
              }) => FaturasCompanion.insert(
                id: id,
                remoteId: remoteId,
                userId: userId,
                cartaoId: cartaoId,
                ano: ano,
                mes: mes,
                dataFechamento: dataFechamento,
                dataVencimento: dataVencimento,
                status: status,
                valorTotal: valorTotal,
                valorPago: valorPago,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FaturasTable, Fatura>(table),
                  BaseReferences<_$AppDatabase, $FaturasTable, Fatura>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FaturasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FaturasTable,
      Fatura,
      $$FaturasTableFilterComposer,
      $$FaturasTableOrderingComposer,
      $$FaturasTableAnnotationComposer,
      $$FaturasTableCreateCompanionBuilder,
      $$FaturasTableUpdateCompanionBuilder,
      (Fatura, BaseReferences<_$AppDatabase, $FaturasTable, Fatura>),
      Fatura,
      PrefetchHooks Function()
    >;
typedef $$TransacaosTableCreateCompanionBuilder = TransacaosCompanion Function({
  Value<int> id,
  required String remoteId,
  required String descricao,
  required double valor,
  required String tipo,
  required DateTime dataCompetencia,
  Value<DateTime?> dataCompra,
  Value<bool> consolidada,
  Value<String?> contaId,
  Value<String?> contaDestinoId,
  Value<String?> cartaoCreditoId,
  Value<String?> faturaId,
  Value<String?> categoriaId,
  Value<String?> devedorContatoId,
  Value<String?> credorContatoId,
  required List<DivisaoTransacaoModel> divisoes,
  Value<TransacaoRecorrenciaModel?> recorrencia,
});
typedef $$TransacaosTableUpdateCompanionBuilder = TransacaosCompanion Function({
  Value<int> id,
  Value<String> remoteId,
  Value<String> descricao,
  Value<double> valor,
  Value<String> tipo,
  Value<DateTime> dataCompetencia,
  Value<DateTime?> dataCompra,
  Value<bool> consolidada,
  Value<String?> contaId,
  Value<String?> contaDestinoId,
  Value<String?> cartaoCreditoId,
  Value<String?> faturaId,
  Value<String?> categoriaId,
  Value<String?> devedorContatoId,
  Value<String?> credorContatoId,
  Value<List<DivisaoTransacaoModel>> divisoes,
  Value<TransacaoRecorrenciaModel?> recorrencia,
});

class $$TransacaosTableFilterComposer
    extends Composer<_$AppDatabase, $TransacaosTable> {
  $$TransacaosTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataCompetencia => $composableBuilder(
    column: $table.dataCompetencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataCompra => $composableBuilder(
    column: $table.dataCompra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get consolidada => $composableBuilder(
    column: $table.consolidada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contaId => $composableBuilder(
    column: $table.contaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contaDestinoId => $composableBuilder(
    column: $table.contaDestinoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cartaoCreditoId => $composableBuilder(
    column: $table.cartaoCreditoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faturaId => $composableBuilder(
    column: $table.faturaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoriaId => $composableBuilder(
    column: $table.categoriaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get devedorContatoId => $composableBuilder(
    column: $table.devedorContatoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get credorContatoId => $composableBuilder(
    column: $table.credorContatoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<DivisaoTransacaoModel>,
    List<DivisaoTransacaoModel>,
    String
  >
  get divisoes => $composableBuilder(
    column: $table.divisoes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    TransacaoRecorrenciaModel?,
    TransacaoRecorrenciaModel,
    String
  >
  get recorrencia => $composableBuilder(
    column: $table.recorrencia,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$TransacaosTableOrderingComposer
    extends Composer<_$AppDatabase, $TransacaosTable> {
  $$TransacaosTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataCompetencia => $composableBuilder(
    column: $table.dataCompetencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataCompra => $composableBuilder(
    column: $table.dataCompra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get consolidada => $composableBuilder(
    column: $table.consolidada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contaId => $composableBuilder(
    column: $table.contaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contaDestinoId => $composableBuilder(
    column: $table.contaDestinoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cartaoCreditoId => $composableBuilder(
    column: $table.cartaoCreditoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faturaId => $composableBuilder(
    column: $table.faturaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriaId => $composableBuilder(
    column: $table.categoriaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get devedorContatoId => $composableBuilder(
    column: $table.devedorContatoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get credorContatoId => $composableBuilder(
    column: $table.credorContatoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get divisoes => $composableBuilder(
    column: $table.divisoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recorrencia => $composableBuilder(
    column: $table.recorrencia,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransacaosTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransacaosTable> {
  $$TransacaosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<double> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<DateTime> get dataCompetencia => $composableBuilder(
    column: $table.dataCompetencia,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dataCompra => $composableBuilder(
    column: $table.dataCompra,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get consolidada => $composableBuilder(
    column: $table.consolidada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contaId =>
      $composableBuilder(column: $table.contaId, builder: (column) => column);

  GeneratedColumn<String> get contaDestinoId => $composableBuilder(
    column: $table.contaDestinoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cartaoCreditoId => $composableBuilder(
    column: $table.cartaoCreditoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get faturaId =>
      $composableBuilder(column: $table.faturaId, builder: (column) => column);

  GeneratedColumn<String> get categoriaId => $composableBuilder(
    column: $table.categoriaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get devedorContatoId => $composableBuilder(
    column: $table.devedorContatoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get credorContatoId => $composableBuilder(
    column: $table.credorContatoId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<DivisaoTransacaoModel>, String>
  get divisoes =>
      $composableBuilder(column: $table.divisoes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransacaoRecorrenciaModel?, String>
  get recorrencia => $composableBuilder(
    column: $table.recorrencia,
    builder: (column) => column,
  );
}

class $$TransacaosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransacaosTable,
          Transacao,
          $$TransacaosTableFilterComposer,
          $$TransacaosTableOrderingComposer,
          $$TransacaosTableAnnotationComposer,
          $$TransacaosTableCreateCompanionBuilder,
          $$TransacaosTableUpdateCompanionBuilder,
          (
            Transacao,
            BaseReferences<_$AppDatabase, $TransacaosTable, Transacao>,
          ),
          Transacao,
          PrefetchHooks Function()
        > {
  $$TransacaosTableTableManager(_$AppDatabase db, $TransacaosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransacaosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransacaosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransacaosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<double> valor = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<DateTime> dataCompetencia = const Value.absent(),
                Value<DateTime?> dataCompra = const Value.absent(),
                Value<bool> consolidada = const Value.absent(),
                Value<String?> contaId = const Value.absent(),
                Value<String?> contaDestinoId = const Value.absent(),
                Value<String?> cartaoCreditoId = const Value.absent(),
                Value<String?> faturaId = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> devedorContatoId = const Value.absent(),
                Value<String?> credorContatoId = const Value.absent(),
                Value<List<DivisaoTransacaoModel>> divisoes =
                    const Value.absent(),
                Value<TransacaoRecorrenciaModel?> recorrencia =
                    const Value.absent(),
              }) => TransacaosCompanion(
                id: id,
                remoteId: remoteId,
                descricao: descricao,
                valor: valor,
                tipo: tipo,
                dataCompetencia: dataCompetencia,
                dataCompra: dataCompra,
                consolidada: consolidada,
                contaId: contaId,
                contaDestinoId: contaDestinoId,
                cartaoCreditoId: cartaoCreditoId,
                faturaId: faturaId,
                categoriaId: categoriaId,
                devedorContatoId: devedorContatoId,
                credorContatoId: credorContatoId,
                divisoes: divisoes,
                recorrencia: recorrencia,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String remoteId,
                required String descricao,
                required double valor,
                required String tipo,
                required DateTime dataCompetencia,
                Value<DateTime?> dataCompra = const Value.absent(),
                Value<bool> consolidada = const Value.absent(),
                Value<String?> contaId = const Value.absent(),
                Value<String?> contaDestinoId = const Value.absent(),
                Value<String?> cartaoCreditoId = const Value.absent(),
                Value<String?> faturaId = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> devedorContatoId = const Value.absent(),
                Value<String?> credorContatoId = const Value.absent(),
                required List<DivisaoTransacaoModel> divisoes,
                Value<TransacaoRecorrenciaModel?> recorrencia =
                    const Value.absent(),
              }) => TransacaosCompanion.insert(
                id: id,
                remoteId: remoteId,
                descricao: descricao,
                valor: valor,
                tipo: tipo,
                dataCompetencia: dataCompetencia,
                dataCompra: dataCompra,
                consolidada: consolidada,
                contaId: contaId,
                contaDestinoId: contaDestinoId,
                cartaoCreditoId: cartaoCreditoId,
                faturaId: faturaId,
                categoriaId: categoriaId,
                devedorContatoId: devedorContatoId,
                credorContatoId: credorContatoId,
                divisoes: divisoes,
                recorrencia: recorrencia,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransacaosTable, Transacao>(table),
                  BaseReferences<_$AppDatabase, $TransacaosTable, Transacao>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransacaosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransacaosTable,
      Transacao,
      $$TransacaosTableFilterComposer,
      $$TransacaosTableOrderingComposer,
      $$TransacaosTableAnnotationComposer,
      $$TransacaosTableCreateCompanionBuilder,
      $$TransacaosTableUpdateCompanionBuilder,
      (Transacao, BaseReferences<_$AppDatabase, $TransacaosTable, Transacao>),
      Transacao,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$TarefaHabitosTableTableManager get tarefaHabitos =>
      $$TarefaHabitosTableTableManager(_db, _db.tarefaHabitos);
  $$HistoricoTarefasHabitosTableTableManager get historicoTarefasHabitos =>
      $$HistoricoTarefasHabitosTableTableManager(
        _db,
        _db.historicoTarefasHabitos,
      );
  $$ContasTableTableManager get contas =>
      $$ContasTableTableManager(_db, _db.contas);
  $$ContatosTableTableManager get contatos =>
      $$ContatosTableTableManager(_db, _db.contatos);
  $$CategoriaTransacoesTableTableManager get categoriaTransacoes =>
      $$CategoriaTransacoesTableTableManager(_db, _db.categoriaTransacoes);
  $$CartoesCreditoTableTableManager get cartoesCredito =>
      $$CartoesCreditoTableTableManager(_db, _db.cartoesCredito);
  $$FaturasTableTableManager get faturas =>
      $$FaturasTableTableManager(_db, _db.faturas);
  $$TransacaosTableTableManager get transacaos =>
      $$TransacaosTableTableManager(_db, _db.transacaos);
}
