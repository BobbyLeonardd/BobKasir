// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StoresTable extends Stores with TableInfo<$StoresTable, Store> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _deletionRequestedAtMeta =
      const VerificationMeta('deletionRequestedAt');
  @override
  late final GeneratedColumn<DateTime> deletionRequestedAt =
      GeneratedColumn<DateTime>(
        'deletion_requested_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deletionScheduledAtMeta =
      const VerificationMeta('deletionScheduledAt');
  @override
  late final GeneratedColumn<DateTime> deletionScheduledAt =
      GeneratedColumn<DateTime>(
        'deletion_scheduled_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    status,
    deletionRequestedAt,
    deletionScheduledAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Store> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('deletion_requested_at')) {
      context.handle(
        _deletionRequestedAtMeta,
        deletionRequestedAt.isAcceptableOrUnknown(
          data['deletion_requested_at']!,
          _deletionRequestedAtMeta,
        ),
      );
    }
    if (data.containsKey('deletion_scheduled_at')) {
      context.handle(
        _deletionScheduledAtMeta,
        deletionScheduledAt.isAcceptableOrUnknown(
          data['deletion_scheduled_at']!,
          _deletionScheduledAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Store map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Store(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      deletionRequestedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletion_requested_at'],
      ),
      deletionScheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletion_scheduled_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StoresTable createAlias(String alias) {
    return $StoresTable(attachedDatabase, alias);
  }
}

class Store extends DataClass implements Insertable<Store> {
  final String id;
  final String name;
  final String status;
  final DateTime? deletionRequestedAt;
  final DateTime? deletionScheduledAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Store({
    required this.id,
    required this.name,
    required this.status,
    this.deletionRequestedAt,
    this.deletionScheduledAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || deletionRequestedAt != null) {
      map['deletion_requested_at'] = Variable<DateTime>(deletionRequestedAt);
    }
    if (!nullToAbsent || deletionScheduledAt != null) {
      map['deletion_scheduled_at'] = Variable<DateTime>(deletionScheduledAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      name: Value(name),
      status: Value(status),
      deletionRequestedAt: deletionRequestedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletionRequestedAt),
      deletionScheduledAt: deletionScheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletionScheduledAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Store.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Store(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      status: serializer.fromJson<String>(json['status']),
      deletionRequestedAt: serializer.fromJson<DateTime?>(
        json['deletionRequestedAt'],
      ),
      deletionScheduledAt: serializer.fromJson<DateTime?>(
        json['deletionScheduledAt'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'status': serializer.toJson<String>(status),
      'deletionRequestedAt': serializer.toJson<DateTime?>(deletionRequestedAt),
      'deletionScheduledAt': serializer.toJson<DateTime?>(deletionScheduledAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Store copyWith({
    String? id,
    String? name,
    String? status,
    Value<DateTime?> deletionRequestedAt = const Value.absent(),
    Value<DateTime?> deletionScheduledAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Store(
    id: id ?? this.id,
    name: name ?? this.name,
    status: status ?? this.status,
    deletionRequestedAt: deletionRequestedAt.present
        ? deletionRequestedAt.value
        : this.deletionRequestedAt,
    deletionScheduledAt: deletionScheduledAt.present
        ? deletionScheduledAt.value
        : this.deletionScheduledAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Store copyWithCompanion(StoresCompanion data) {
    return Store(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      status: data.status.present ? data.status.value : this.status,
      deletionRequestedAt: data.deletionRequestedAt.present
          ? data.deletionRequestedAt.value
          : this.deletionRequestedAt,
      deletionScheduledAt: data.deletionScheduledAt.present
          ? data.deletionScheduledAt.value
          : this.deletionScheduledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Store(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('deletionRequestedAt: $deletionRequestedAt, ')
          ..write('deletionScheduledAt: $deletionScheduledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    status,
    deletionRequestedAt,
    deletionScheduledAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Store &&
          other.id == this.id &&
          other.name == this.name &&
          other.status == this.status &&
          other.deletionRequestedAt == this.deletionRequestedAt &&
          other.deletionScheduledAt == this.deletionScheduledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StoresCompanion extends UpdateCompanion<Store> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> status;
  final Value<DateTime?> deletionRequestedAt;
  final Value<DateTime?> deletionScheduledAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.status = const Value.absent(),
    this.deletionRequestedAt = const Value.absent(),
    this.deletionScheduledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoresCompanion.insert({
    required String id,
    required String name,
    this.status = const Value.absent(),
    this.deletionRequestedAt = const Value.absent(),
    this.deletionScheduledAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Store> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? status,
    Expression<DateTime>? deletionRequestedAt,
    Expression<DateTime>? deletionScheduledAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (status != null) 'status': status,
      if (deletionRequestedAt != null)
        'deletion_requested_at': deletionRequestedAt,
      if (deletionScheduledAt != null)
        'deletion_scheduled_at': deletionScheduledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoresCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? status,
    Value<DateTime?>? deletionRequestedAt,
    Value<DateTime?>? deletionScheduledAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      deletionRequestedAt: deletionRequestedAt ?? this.deletionRequestedAt,
      deletionScheduledAt: deletionScheduledAt ?? this.deletionScheduledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (deletionRequestedAt.present) {
      map['deletion_requested_at'] = Variable<DateTime>(
        deletionRequestedAt.value,
      );
    }
    if (deletionScheduledAt.present) {
      map['deletion_scheduled_at'] = Variable<DateTime>(
        deletionScheduledAt.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('deletionRequestedAt: $deletionRequestedAt, ')
          ..write('deletionScheduledAt: $deletionScheduledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSessionsTable extends LocalSessions
    with TableInfo<$LocalSessionsTable, LocalSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _activeStoreIdMeta = const VerificationMeta(
    'activeStoreId',
  );
  @override
  late final GeneratedColumn<String> activeStoreId = GeneratedColumn<String>(
    'active_store_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeUserIdMeta = const VerificationMeta(
    'activeUserId',
  );
  @override
  late final GeneratedColumn<String> activeUserId = GeneratedColumn<String>(
    'active_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeDeviceIdMeta = const VerificationMeta(
    'activeDeviceId',
  );
  @override
  late final GeneratedColumn<String> activeDeviceId = GeneratedColumn<String>(
    'active_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeUserRoleMeta = const VerificationMeta(
    'activeUserRole',
  );
  @override
  late final GeneratedColumn<String> activeUserRole = GeneratedColumn<String>(
    'active_user_role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeUserNameMeta = const VerificationMeta(
    'activeUserName',
  );
  @override
  late final GeneratedColumn<String> activeUserName = GeneratedColumn<String>(
    'active_user_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeStoreNameMeta = const VerificationMeta(
    'activeStoreName',
  );
  @override
  late final GeneratedColumn<String> activeStoreName = GeneratedColumn<String>(
    'active_store_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeUserEmailMeta = const VerificationMeta(
    'activeUserEmail',
  );
  @override
  late final GeneratedColumn<String> activeUserEmail = GeneratedColumn<String>(
    'active_user_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subscriptionTokenMeta = const VerificationMeta(
    'subscriptionToken',
  );
  @override
  late final GeneratedColumn<String> subscriptionToken =
      GeneratedColumn<String>(
        'subscription_token',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _subscriptionPlanMeta = const VerificationMeta(
    'subscriptionPlan',
  );
  @override
  late final GeneratedColumn<String> subscriptionPlan = GeneratedColumn<String>(
    'subscription_plan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subscriptionStatusMeta =
      const VerificationMeta('subscriptionStatus');
  @override
  late final GeneratedColumn<String> subscriptionStatus =
      GeneratedColumn<String>(
        'subscription_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trialEndsAtIsoMeta = const VerificationMeta(
    'trialEndsAtIso',
  );
  @override
  late final GeneratedColumn<String> trialEndsAtIso = GeneratedColumn<String>(
    'trial_ends_at_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentPeriodEndsAtIsoMeta =
      const VerificationMeta('currentPeriodEndsAtIso');
  @override
  late final GeneratedColumn<String> currentPeriodEndsAtIso =
      GeneratedColumn<String>(
        'current_period_ends_at_iso',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _graceEndsAtIsoMeta = const VerificationMeta(
    'graceEndsAtIso',
  );
  @override
  late final GeneratedColumn<String> graceEndsAtIso = GeneratedColumn<String>(
    'grace_ends_at_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storeStatusMeta = const VerificationMeta(
    'storeStatus',
  );
  @override
  late final GeneratedColumn<String> storeStatus = GeneratedColumn<String>(
    'store_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduledDeleteAtIsoMeta =
      const VerificationMeta('scheduledDeleteAtIso');
  @override
  late final GeneratedColumn<String> scheduledDeleteAtIso =
      GeneratedColumn<String>(
        'scheduled_delete_at_iso',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastServerTimeIsoMeta = const VerificationMeta(
    'lastServerTimeIso',
  );
  @override
  late final GeneratedColumn<String> lastServerTimeIso =
      GeneratedColumn<String>(
        'last_server_time_iso',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastOnlineAtIsoMeta = const VerificationMeta(
    'lastOnlineAtIso',
  );
  @override
  late final GeneratedColumn<String> lastOnlineAtIso = GeneratedColumn<String>(
    'last_online_at_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastObservedWallIsoMeta =
      const VerificationMeta('lastObservedWallIso');
  @override
  late final GeneratedColumn<String> lastObservedWallIso =
      GeneratedColumn<String>(
        'last_observed_wall_iso',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSyncSeqMeta = const VerificationMeta(
    'lastSyncSeq',
  );
  @override
  late final GeneratedColumn<int> lastSyncSeq = GeneratedColumn<int>(
    'last_sync_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hppHydratedMeta = const VerificationMeta(
    'hppHydrated',
  );
  @override
  late final GeneratedColumn<bool> hppHydrated = GeneratedColumn<bool>(
    'hpp_hydrated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hpp_hydrated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activeStoreId,
    activeUserId,
    activeDeviceId,
    activeUserRole,
    activeUserName,
    activeStoreName,
    activeUserEmail,
    subscriptionToken,
    subscriptionPlan,
    subscriptionStatus,
    trialEndsAtIso,
    currentPeriodEndsAtIso,
    graceEndsAtIso,
    storeStatus,
    scheduledDeleteAtIso,
    lastServerTimeIso,
    lastOnlineAtIso,
    lastObservedWallIso,
    lastSyncSeq,
    hppHydrated,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('active_store_id')) {
      context.handle(
        _activeStoreIdMeta,
        activeStoreId.isAcceptableOrUnknown(
          data['active_store_id']!,
          _activeStoreIdMeta,
        ),
      );
    }
    if (data.containsKey('active_user_id')) {
      context.handle(
        _activeUserIdMeta,
        activeUserId.isAcceptableOrUnknown(
          data['active_user_id']!,
          _activeUserIdMeta,
        ),
      );
    }
    if (data.containsKey('active_device_id')) {
      context.handle(
        _activeDeviceIdMeta,
        activeDeviceId.isAcceptableOrUnknown(
          data['active_device_id']!,
          _activeDeviceIdMeta,
        ),
      );
    }
    if (data.containsKey('active_user_role')) {
      context.handle(
        _activeUserRoleMeta,
        activeUserRole.isAcceptableOrUnknown(
          data['active_user_role']!,
          _activeUserRoleMeta,
        ),
      );
    }
    if (data.containsKey('active_user_name')) {
      context.handle(
        _activeUserNameMeta,
        activeUserName.isAcceptableOrUnknown(
          data['active_user_name']!,
          _activeUserNameMeta,
        ),
      );
    }
    if (data.containsKey('active_store_name')) {
      context.handle(
        _activeStoreNameMeta,
        activeStoreName.isAcceptableOrUnknown(
          data['active_store_name']!,
          _activeStoreNameMeta,
        ),
      );
    }
    if (data.containsKey('active_user_email')) {
      context.handle(
        _activeUserEmailMeta,
        activeUserEmail.isAcceptableOrUnknown(
          data['active_user_email']!,
          _activeUserEmailMeta,
        ),
      );
    }
    if (data.containsKey('subscription_token')) {
      context.handle(
        _subscriptionTokenMeta,
        subscriptionToken.isAcceptableOrUnknown(
          data['subscription_token']!,
          _subscriptionTokenMeta,
        ),
      );
    }
    if (data.containsKey('subscription_plan')) {
      context.handle(
        _subscriptionPlanMeta,
        subscriptionPlan.isAcceptableOrUnknown(
          data['subscription_plan']!,
          _subscriptionPlanMeta,
        ),
      );
    }
    if (data.containsKey('subscription_status')) {
      context.handle(
        _subscriptionStatusMeta,
        subscriptionStatus.isAcceptableOrUnknown(
          data['subscription_status']!,
          _subscriptionStatusMeta,
        ),
      );
    }
    if (data.containsKey('trial_ends_at_iso')) {
      context.handle(
        _trialEndsAtIsoMeta,
        trialEndsAtIso.isAcceptableOrUnknown(
          data['trial_ends_at_iso']!,
          _trialEndsAtIsoMeta,
        ),
      );
    }
    if (data.containsKey('current_period_ends_at_iso')) {
      context.handle(
        _currentPeriodEndsAtIsoMeta,
        currentPeriodEndsAtIso.isAcceptableOrUnknown(
          data['current_period_ends_at_iso']!,
          _currentPeriodEndsAtIsoMeta,
        ),
      );
    }
    if (data.containsKey('grace_ends_at_iso')) {
      context.handle(
        _graceEndsAtIsoMeta,
        graceEndsAtIso.isAcceptableOrUnknown(
          data['grace_ends_at_iso']!,
          _graceEndsAtIsoMeta,
        ),
      );
    }
    if (data.containsKey('store_status')) {
      context.handle(
        _storeStatusMeta,
        storeStatus.isAcceptableOrUnknown(
          data['store_status']!,
          _storeStatusMeta,
        ),
      );
    }
    if (data.containsKey('scheduled_delete_at_iso')) {
      context.handle(
        _scheduledDeleteAtIsoMeta,
        scheduledDeleteAtIso.isAcceptableOrUnknown(
          data['scheduled_delete_at_iso']!,
          _scheduledDeleteAtIsoMeta,
        ),
      );
    }
    if (data.containsKey('last_server_time_iso')) {
      context.handle(
        _lastServerTimeIsoMeta,
        lastServerTimeIso.isAcceptableOrUnknown(
          data['last_server_time_iso']!,
          _lastServerTimeIsoMeta,
        ),
      );
    }
    if (data.containsKey('last_online_at_iso')) {
      context.handle(
        _lastOnlineAtIsoMeta,
        lastOnlineAtIso.isAcceptableOrUnknown(
          data['last_online_at_iso']!,
          _lastOnlineAtIsoMeta,
        ),
      );
    }
    if (data.containsKey('last_observed_wall_iso')) {
      context.handle(
        _lastObservedWallIsoMeta,
        lastObservedWallIso.isAcceptableOrUnknown(
          data['last_observed_wall_iso']!,
          _lastObservedWallIsoMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_seq')) {
      context.handle(
        _lastSyncSeqMeta,
        lastSyncSeq.isAcceptableOrUnknown(
          data['last_sync_seq']!,
          _lastSyncSeqMeta,
        ),
      );
    }
    if (data.containsKey('hpp_hydrated')) {
      context.handle(
        _hppHydratedMeta,
        hppHydrated.isAcceptableOrUnknown(
          data['hpp_hydrated']!,
          _hppHydratedMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      activeStoreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_store_id'],
      ),
      activeUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_user_id'],
      ),
      activeDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_device_id'],
      ),
      activeUserRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_user_role'],
      ),
      activeUserName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_user_name'],
      ),
      activeStoreName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_store_name'],
      ),
      activeUserEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_user_email'],
      ),
      subscriptionToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_token'],
      ),
      subscriptionPlan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_plan'],
      ),
      subscriptionStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_status'],
      ),
      trialEndsAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trial_ends_at_iso'],
      ),
      currentPeriodEndsAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_period_ends_at_iso'],
      ),
      graceEndsAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grace_ends_at_iso'],
      ),
      storeStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_status'],
      ),
      scheduledDeleteAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_delete_at_iso'],
      ),
      lastServerTimeIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_server_time_iso'],
      ),
      lastOnlineAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_online_at_iso'],
      ),
      lastObservedWallIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_observed_wall_iso'],
      ),
      lastSyncSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sync_seq'],
      )!,
      hppHydrated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hpp_hydrated'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalSessionsTable createAlias(String alias) {
    return $LocalSessionsTable(attachedDatabase, alias);
  }
}

class LocalSession extends DataClass implements Insertable<LocalSession> {
  final String id;
  final String? activeStoreId;
  final String? activeUserId;
  final String? activeDeviceId;
  final String? activeUserRole;
  final String? activeUserName;
  final String? activeStoreName;
  final String? activeUserEmail;
  final String? subscriptionToken;
  final String? subscriptionPlan;
  final String? subscriptionStatus;
  final String? trialEndsAtIso;
  final String? currentPeriodEndsAtIso;
  final String? graceEndsAtIso;
  final String? storeStatus;
  final String? scheduledDeleteAtIso;
  final String? lastServerTimeIso;
  final String? lastOnlineAtIso;
  final String? lastObservedWallIso;
  final int lastSyncSeq;
  final bool hppHydrated;
  final DateTime updatedAt;
  const LocalSession({
    required this.id,
    this.activeStoreId,
    this.activeUserId,
    this.activeDeviceId,
    this.activeUserRole,
    this.activeUserName,
    this.activeStoreName,
    this.activeUserEmail,
    this.subscriptionToken,
    this.subscriptionPlan,
    this.subscriptionStatus,
    this.trialEndsAtIso,
    this.currentPeriodEndsAtIso,
    this.graceEndsAtIso,
    this.storeStatus,
    this.scheduledDeleteAtIso,
    this.lastServerTimeIso,
    this.lastOnlineAtIso,
    this.lastObservedWallIso,
    required this.lastSyncSeq,
    required this.hppHydrated,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || activeStoreId != null) {
      map['active_store_id'] = Variable<String>(activeStoreId);
    }
    if (!nullToAbsent || activeUserId != null) {
      map['active_user_id'] = Variable<String>(activeUserId);
    }
    if (!nullToAbsent || activeDeviceId != null) {
      map['active_device_id'] = Variable<String>(activeDeviceId);
    }
    if (!nullToAbsent || activeUserRole != null) {
      map['active_user_role'] = Variable<String>(activeUserRole);
    }
    if (!nullToAbsent || activeUserName != null) {
      map['active_user_name'] = Variable<String>(activeUserName);
    }
    if (!nullToAbsent || activeStoreName != null) {
      map['active_store_name'] = Variable<String>(activeStoreName);
    }
    if (!nullToAbsent || activeUserEmail != null) {
      map['active_user_email'] = Variable<String>(activeUserEmail);
    }
    if (!nullToAbsent || subscriptionToken != null) {
      map['subscription_token'] = Variable<String>(subscriptionToken);
    }
    if (!nullToAbsent || subscriptionPlan != null) {
      map['subscription_plan'] = Variable<String>(subscriptionPlan);
    }
    if (!nullToAbsent || subscriptionStatus != null) {
      map['subscription_status'] = Variable<String>(subscriptionStatus);
    }
    if (!nullToAbsent || trialEndsAtIso != null) {
      map['trial_ends_at_iso'] = Variable<String>(trialEndsAtIso);
    }
    if (!nullToAbsent || currentPeriodEndsAtIso != null) {
      map['current_period_ends_at_iso'] = Variable<String>(
        currentPeriodEndsAtIso,
      );
    }
    if (!nullToAbsent || graceEndsAtIso != null) {
      map['grace_ends_at_iso'] = Variable<String>(graceEndsAtIso);
    }
    if (!nullToAbsent || storeStatus != null) {
      map['store_status'] = Variable<String>(storeStatus);
    }
    if (!nullToAbsent || scheduledDeleteAtIso != null) {
      map['scheduled_delete_at_iso'] = Variable<String>(scheduledDeleteAtIso);
    }
    if (!nullToAbsent || lastServerTimeIso != null) {
      map['last_server_time_iso'] = Variable<String>(lastServerTimeIso);
    }
    if (!nullToAbsent || lastOnlineAtIso != null) {
      map['last_online_at_iso'] = Variable<String>(lastOnlineAtIso);
    }
    if (!nullToAbsent || lastObservedWallIso != null) {
      map['last_observed_wall_iso'] = Variable<String>(lastObservedWallIso);
    }
    map['last_sync_seq'] = Variable<int>(lastSyncSeq);
    map['hpp_hydrated'] = Variable<bool>(hppHydrated);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalSessionsCompanion toCompanion(bool nullToAbsent) {
    return LocalSessionsCompanion(
      id: Value(id),
      activeStoreId: activeStoreId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeStoreId),
      activeUserId: activeUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeUserId),
      activeDeviceId: activeDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeDeviceId),
      activeUserRole: activeUserRole == null && nullToAbsent
          ? const Value.absent()
          : Value(activeUserRole),
      activeUserName: activeUserName == null && nullToAbsent
          ? const Value.absent()
          : Value(activeUserName),
      activeStoreName: activeStoreName == null && nullToAbsent
          ? const Value.absent()
          : Value(activeStoreName),
      activeUserEmail: activeUserEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(activeUserEmail),
      subscriptionToken: subscriptionToken == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionToken),
      subscriptionPlan: subscriptionPlan == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionPlan),
      subscriptionStatus: subscriptionStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionStatus),
      trialEndsAtIso: trialEndsAtIso == null && nullToAbsent
          ? const Value.absent()
          : Value(trialEndsAtIso),
      currentPeriodEndsAtIso: currentPeriodEndsAtIso == null && nullToAbsent
          ? const Value.absent()
          : Value(currentPeriodEndsAtIso),
      graceEndsAtIso: graceEndsAtIso == null && nullToAbsent
          ? const Value.absent()
          : Value(graceEndsAtIso),
      storeStatus: storeStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(storeStatus),
      scheduledDeleteAtIso: scheduledDeleteAtIso == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledDeleteAtIso),
      lastServerTimeIso: lastServerTimeIso == null && nullToAbsent
          ? const Value.absent()
          : Value(lastServerTimeIso),
      lastOnlineAtIso: lastOnlineAtIso == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOnlineAtIso),
      lastObservedWallIso: lastObservedWallIso == null && nullToAbsent
          ? const Value.absent()
          : Value(lastObservedWallIso),
      lastSyncSeq: Value(lastSyncSeq),
      hppHydrated: Value(hppHydrated),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSession(
      id: serializer.fromJson<String>(json['id']),
      activeStoreId: serializer.fromJson<String?>(json['activeStoreId']),
      activeUserId: serializer.fromJson<String?>(json['activeUserId']),
      activeDeviceId: serializer.fromJson<String?>(json['activeDeviceId']),
      activeUserRole: serializer.fromJson<String?>(json['activeUserRole']),
      activeUserName: serializer.fromJson<String?>(json['activeUserName']),
      activeStoreName: serializer.fromJson<String?>(json['activeStoreName']),
      activeUserEmail: serializer.fromJson<String?>(json['activeUserEmail']),
      subscriptionToken: serializer.fromJson<String?>(
        json['subscriptionToken'],
      ),
      subscriptionPlan: serializer.fromJson<String?>(json['subscriptionPlan']),
      subscriptionStatus: serializer.fromJson<String?>(
        json['subscriptionStatus'],
      ),
      trialEndsAtIso: serializer.fromJson<String?>(json['trialEndsAtIso']),
      currentPeriodEndsAtIso: serializer.fromJson<String?>(
        json['currentPeriodEndsAtIso'],
      ),
      graceEndsAtIso: serializer.fromJson<String?>(json['graceEndsAtIso']),
      storeStatus: serializer.fromJson<String?>(json['storeStatus']),
      scheduledDeleteAtIso: serializer.fromJson<String?>(
        json['scheduledDeleteAtIso'],
      ),
      lastServerTimeIso: serializer.fromJson<String?>(
        json['lastServerTimeIso'],
      ),
      lastOnlineAtIso: serializer.fromJson<String?>(json['lastOnlineAtIso']),
      lastObservedWallIso: serializer.fromJson<String?>(
        json['lastObservedWallIso'],
      ),
      lastSyncSeq: serializer.fromJson<int>(json['lastSyncSeq']),
      hppHydrated: serializer.fromJson<bool>(json['hppHydrated']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'activeStoreId': serializer.toJson<String?>(activeStoreId),
      'activeUserId': serializer.toJson<String?>(activeUserId),
      'activeDeviceId': serializer.toJson<String?>(activeDeviceId),
      'activeUserRole': serializer.toJson<String?>(activeUserRole),
      'activeUserName': serializer.toJson<String?>(activeUserName),
      'activeStoreName': serializer.toJson<String?>(activeStoreName),
      'activeUserEmail': serializer.toJson<String?>(activeUserEmail),
      'subscriptionToken': serializer.toJson<String?>(subscriptionToken),
      'subscriptionPlan': serializer.toJson<String?>(subscriptionPlan),
      'subscriptionStatus': serializer.toJson<String?>(subscriptionStatus),
      'trialEndsAtIso': serializer.toJson<String?>(trialEndsAtIso),
      'currentPeriodEndsAtIso': serializer.toJson<String?>(
        currentPeriodEndsAtIso,
      ),
      'graceEndsAtIso': serializer.toJson<String?>(graceEndsAtIso),
      'storeStatus': serializer.toJson<String?>(storeStatus),
      'scheduledDeleteAtIso': serializer.toJson<String?>(scheduledDeleteAtIso),
      'lastServerTimeIso': serializer.toJson<String?>(lastServerTimeIso),
      'lastOnlineAtIso': serializer.toJson<String?>(lastOnlineAtIso),
      'lastObservedWallIso': serializer.toJson<String?>(lastObservedWallIso),
      'lastSyncSeq': serializer.toJson<int>(lastSyncSeq),
      'hppHydrated': serializer.toJson<bool>(hppHydrated),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalSession copyWith({
    String? id,
    Value<String?> activeStoreId = const Value.absent(),
    Value<String?> activeUserId = const Value.absent(),
    Value<String?> activeDeviceId = const Value.absent(),
    Value<String?> activeUserRole = const Value.absent(),
    Value<String?> activeUserName = const Value.absent(),
    Value<String?> activeStoreName = const Value.absent(),
    Value<String?> activeUserEmail = const Value.absent(),
    Value<String?> subscriptionToken = const Value.absent(),
    Value<String?> subscriptionPlan = const Value.absent(),
    Value<String?> subscriptionStatus = const Value.absent(),
    Value<String?> trialEndsAtIso = const Value.absent(),
    Value<String?> currentPeriodEndsAtIso = const Value.absent(),
    Value<String?> graceEndsAtIso = const Value.absent(),
    Value<String?> storeStatus = const Value.absent(),
    Value<String?> scheduledDeleteAtIso = const Value.absent(),
    Value<String?> lastServerTimeIso = const Value.absent(),
    Value<String?> lastOnlineAtIso = const Value.absent(),
    Value<String?> lastObservedWallIso = const Value.absent(),
    int? lastSyncSeq,
    bool? hppHydrated,
    DateTime? updatedAt,
  }) => LocalSession(
    id: id ?? this.id,
    activeStoreId: activeStoreId.present
        ? activeStoreId.value
        : this.activeStoreId,
    activeUserId: activeUserId.present ? activeUserId.value : this.activeUserId,
    activeDeviceId: activeDeviceId.present
        ? activeDeviceId.value
        : this.activeDeviceId,
    activeUserRole: activeUserRole.present
        ? activeUserRole.value
        : this.activeUserRole,
    activeUserName: activeUserName.present
        ? activeUserName.value
        : this.activeUserName,
    activeStoreName: activeStoreName.present
        ? activeStoreName.value
        : this.activeStoreName,
    activeUserEmail: activeUserEmail.present
        ? activeUserEmail.value
        : this.activeUserEmail,
    subscriptionToken: subscriptionToken.present
        ? subscriptionToken.value
        : this.subscriptionToken,
    subscriptionPlan: subscriptionPlan.present
        ? subscriptionPlan.value
        : this.subscriptionPlan,
    subscriptionStatus: subscriptionStatus.present
        ? subscriptionStatus.value
        : this.subscriptionStatus,
    trialEndsAtIso: trialEndsAtIso.present
        ? trialEndsAtIso.value
        : this.trialEndsAtIso,
    currentPeriodEndsAtIso: currentPeriodEndsAtIso.present
        ? currentPeriodEndsAtIso.value
        : this.currentPeriodEndsAtIso,
    graceEndsAtIso: graceEndsAtIso.present
        ? graceEndsAtIso.value
        : this.graceEndsAtIso,
    storeStatus: storeStatus.present ? storeStatus.value : this.storeStatus,
    scheduledDeleteAtIso: scheduledDeleteAtIso.present
        ? scheduledDeleteAtIso.value
        : this.scheduledDeleteAtIso,
    lastServerTimeIso: lastServerTimeIso.present
        ? lastServerTimeIso.value
        : this.lastServerTimeIso,
    lastOnlineAtIso: lastOnlineAtIso.present
        ? lastOnlineAtIso.value
        : this.lastOnlineAtIso,
    lastObservedWallIso: lastObservedWallIso.present
        ? lastObservedWallIso.value
        : this.lastObservedWallIso,
    lastSyncSeq: lastSyncSeq ?? this.lastSyncSeq,
    hppHydrated: hppHydrated ?? this.hppHydrated,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalSession copyWithCompanion(LocalSessionsCompanion data) {
    return LocalSession(
      id: data.id.present ? data.id.value : this.id,
      activeStoreId: data.activeStoreId.present
          ? data.activeStoreId.value
          : this.activeStoreId,
      activeUserId: data.activeUserId.present
          ? data.activeUserId.value
          : this.activeUserId,
      activeDeviceId: data.activeDeviceId.present
          ? data.activeDeviceId.value
          : this.activeDeviceId,
      activeUserRole: data.activeUserRole.present
          ? data.activeUserRole.value
          : this.activeUserRole,
      activeUserName: data.activeUserName.present
          ? data.activeUserName.value
          : this.activeUserName,
      activeStoreName: data.activeStoreName.present
          ? data.activeStoreName.value
          : this.activeStoreName,
      activeUserEmail: data.activeUserEmail.present
          ? data.activeUserEmail.value
          : this.activeUserEmail,
      subscriptionToken: data.subscriptionToken.present
          ? data.subscriptionToken.value
          : this.subscriptionToken,
      subscriptionPlan: data.subscriptionPlan.present
          ? data.subscriptionPlan.value
          : this.subscriptionPlan,
      subscriptionStatus: data.subscriptionStatus.present
          ? data.subscriptionStatus.value
          : this.subscriptionStatus,
      trialEndsAtIso: data.trialEndsAtIso.present
          ? data.trialEndsAtIso.value
          : this.trialEndsAtIso,
      currentPeriodEndsAtIso: data.currentPeriodEndsAtIso.present
          ? data.currentPeriodEndsAtIso.value
          : this.currentPeriodEndsAtIso,
      graceEndsAtIso: data.graceEndsAtIso.present
          ? data.graceEndsAtIso.value
          : this.graceEndsAtIso,
      storeStatus: data.storeStatus.present
          ? data.storeStatus.value
          : this.storeStatus,
      scheduledDeleteAtIso: data.scheduledDeleteAtIso.present
          ? data.scheduledDeleteAtIso.value
          : this.scheduledDeleteAtIso,
      lastServerTimeIso: data.lastServerTimeIso.present
          ? data.lastServerTimeIso.value
          : this.lastServerTimeIso,
      lastOnlineAtIso: data.lastOnlineAtIso.present
          ? data.lastOnlineAtIso.value
          : this.lastOnlineAtIso,
      lastObservedWallIso: data.lastObservedWallIso.present
          ? data.lastObservedWallIso.value
          : this.lastObservedWallIso,
      lastSyncSeq: data.lastSyncSeq.present
          ? data.lastSyncSeq.value
          : this.lastSyncSeq,
      hppHydrated: data.hppHydrated.present
          ? data.hppHydrated.value
          : this.hppHydrated,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSession(')
          ..write('id: $id, ')
          ..write('activeStoreId: $activeStoreId, ')
          ..write('activeUserId: $activeUserId, ')
          ..write('activeDeviceId: $activeDeviceId, ')
          ..write('activeUserRole: $activeUserRole, ')
          ..write('activeUserName: $activeUserName, ')
          ..write('activeStoreName: $activeStoreName, ')
          ..write('activeUserEmail: $activeUserEmail, ')
          ..write('subscriptionToken: $subscriptionToken, ')
          ..write('subscriptionPlan: $subscriptionPlan, ')
          ..write('subscriptionStatus: $subscriptionStatus, ')
          ..write('trialEndsAtIso: $trialEndsAtIso, ')
          ..write('currentPeriodEndsAtIso: $currentPeriodEndsAtIso, ')
          ..write('graceEndsAtIso: $graceEndsAtIso, ')
          ..write('storeStatus: $storeStatus, ')
          ..write('scheduledDeleteAtIso: $scheduledDeleteAtIso, ')
          ..write('lastServerTimeIso: $lastServerTimeIso, ')
          ..write('lastOnlineAtIso: $lastOnlineAtIso, ')
          ..write('lastObservedWallIso: $lastObservedWallIso, ')
          ..write('lastSyncSeq: $lastSyncSeq, ')
          ..write('hppHydrated: $hppHydrated, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    activeStoreId,
    activeUserId,
    activeDeviceId,
    activeUserRole,
    activeUserName,
    activeStoreName,
    activeUserEmail,
    subscriptionToken,
    subscriptionPlan,
    subscriptionStatus,
    trialEndsAtIso,
    currentPeriodEndsAtIso,
    graceEndsAtIso,
    storeStatus,
    scheduledDeleteAtIso,
    lastServerTimeIso,
    lastOnlineAtIso,
    lastObservedWallIso,
    lastSyncSeq,
    hppHydrated,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSession &&
          other.id == this.id &&
          other.activeStoreId == this.activeStoreId &&
          other.activeUserId == this.activeUserId &&
          other.activeDeviceId == this.activeDeviceId &&
          other.activeUserRole == this.activeUserRole &&
          other.activeUserName == this.activeUserName &&
          other.activeStoreName == this.activeStoreName &&
          other.activeUserEmail == this.activeUserEmail &&
          other.subscriptionToken == this.subscriptionToken &&
          other.subscriptionPlan == this.subscriptionPlan &&
          other.subscriptionStatus == this.subscriptionStatus &&
          other.trialEndsAtIso == this.trialEndsAtIso &&
          other.currentPeriodEndsAtIso == this.currentPeriodEndsAtIso &&
          other.graceEndsAtIso == this.graceEndsAtIso &&
          other.storeStatus == this.storeStatus &&
          other.scheduledDeleteAtIso == this.scheduledDeleteAtIso &&
          other.lastServerTimeIso == this.lastServerTimeIso &&
          other.lastOnlineAtIso == this.lastOnlineAtIso &&
          other.lastObservedWallIso == this.lastObservedWallIso &&
          other.lastSyncSeq == this.lastSyncSeq &&
          other.hppHydrated == this.hppHydrated &&
          other.updatedAt == this.updatedAt);
}

class LocalSessionsCompanion extends UpdateCompanion<LocalSession> {
  final Value<String> id;
  final Value<String?> activeStoreId;
  final Value<String?> activeUserId;
  final Value<String?> activeDeviceId;
  final Value<String?> activeUserRole;
  final Value<String?> activeUserName;
  final Value<String?> activeStoreName;
  final Value<String?> activeUserEmail;
  final Value<String?> subscriptionToken;
  final Value<String?> subscriptionPlan;
  final Value<String?> subscriptionStatus;
  final Value<String?> trialEndsAtIso;
  final Value<String?> currentPeriodEndsAtIso;
  final Value<String?> graceEndsAtIso;
  final Value<String?> storeStatus;
  final Value<String?> scheduledDeleteAtIso;
  final Value<String?> lastServerTimeIso;
  final Value<String?> lastOnlineAtIso;
  final Value<String?> lastObservedWallIso;
  final Value<int> lastSyncSeq;
  final Value<bool> hppHydrated;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalSessionsCompanion({
    this.id = const Value.absent(),
    this.activeStoreId = const Value.absent(),
    this.activeUserId = const Value.absent(),
    this.activeDeviceId = const Value.absent(),
    this.activeUserRole = const Value.absent(),
    this.activeUserName = const Value.absent(),
    this.activeStoreName = const Value.absent(),
    this.activeUserEmail = const Value.absent(),
    this.subscriptionToken = const Value.absent(),
    this.subscriptionPlan = const Value.absent(),
    this.subscriptionStatus = const Value.absent(),
    this.trialEndsAtIso = const Value.absent(),
    this.currentPeriodEndsAtIso = const Value.absent(),
    this.graceEndsAtIso = const Value.absent(),
    this.storeStatus = const Value.absent(),
    this.scheduledDeleteAtIso = const Value.absent(),
    this.lastServerTimeIso = const Value.absent(),
    this.lastOnlineAtIso = const Value.absent(),
    this.lastObservedWallIso = const Value.absent(),
    this.lastSyncSeq = const Value.absent(),
    this.hppHydrated = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.activeStoreId = const Value.absent(),
    this.activeUserId = const Value.absent(),
    this.activeDeviceId = const Value.absent(),
    this.activeUserRole = const Value.absent(),
    this.activeUserName = const Value.absent(),
    this.activeStoreName = const Value.absent(),
    this.activeUserEmail = const Value.absent(),
    this.subscriptionToken = const Value.absent(),
    this.subscriptionPlan = const Value.absent(),
    this.subscriptionStatus = const Value.absent(),
    this.trialEndsAtIso = const Value.absent(),
    this.currentPeriodEndsAtIso = const Value.absent(),
    this.graceEndsAtIso = const Value.absent(),
    this.storeStatus = const Value.absent(),
    this.scheduledDeleteAtIso = const Value.absent(),
    this.lastServerTimeIso = const Value.absent(),
    this.lastOnlineAtIso = const Value.absent(),
    this.lastObservedWallIso = const Value.absent(),
    this.lastSyncSeq = const Value.absent(),
    this.hppHydrated = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<LocalSession> custom({
    Expression<String>? id,
    Expression<String>? activeStoreId,
    Expression<String>? activeUserId,
    Expression<String>? activeDeviceId,
    Expression<String>? activeUserRole,
    Expression<String>? activeUserName,
    Expression<String>? activeStoreName,
    Expression<String>? activeUserEmail,
    Expression<String>? subscriptionToken,
    Expression<String>? subscriptionPlan,
    Expression<String>? subscriptionStatus,
    Expression<String>? trialEndsAtIso,
    Expression<String>? currentPeriodEndsAtIso,
    Expression<String>? graceEndsAtIso,
    Expression<String>? storeStatus,
    Expression<String>? scheduledDeleteAtIso,
    Expression<String>? lastServerTimeIso,
    Expression<String>? lastOnlineAtIso,
    Expression<String>? lastObservedWallIso,
    Expression<int>? lastSyncSeq,
    Expression<bool>? hppHydrated,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activeStoreId != null) 'active_store_id': activeStoreId,
      if (activeUserId != null) 'active_user_id': activeUserId,
      if (activeDeviceId != null) 'active_device_id': activeDeviceId,
      if (activeUserRole != null) 'active_user_role': activeUserRole,
      if (activeUserName != null) 'active_user_name': activeUserName,
      if (activeStoreName != null) 'active_store_name': activeStoreName,
      if (activeUserEmail != null) 'active_user_email': activeUserEmail,
      if (subscriptionToken != null) 'subscription_token': subscriptionToken,
      if (subscriptionPlan != null) 'subscription_plan': subscriptionPlan,
      if (subscriptionStatus != null) 'subscription_status': subscriptionStatus,
      if (trialEndsAtIso != null) 'trial_ends_at_iso': trialEndsAtIso,
      if (currentPeriodEndsAtIso != null)
        'current_period_ends_at_iso': currentPeriodEndsAtIso,
      if (graceEndsAtIso != null) 'grace_ends_at_iso': graceEndsAtIso,
      if (storeStatus != null) 'store_status': storeStatus,
      if (scheduledDeleteAtIso != null)
        'scheduled_delete_at_iso': scheduledDeleteAtIso,
      if (lastServerTimeIso != null) 'last_server_time_iso': lastServerTimeIso,
      if (lastOnlineAtIso != null) 'last_online_at_iso': lastOnlineAtIso,
      if (lastObservedWallIso != null)
        'last_observed_wall_iso': lastObservedWallIso,
      if (lastSyncSeq != null) 'last_sync_seq': lastSyncSeq,
      if (hppHydrated != null) 'hpp_hydrated': hppHydrated,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSessionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? activeStoreId,
    Value<String?>? activeUserId,
    Value<String?>? activeDeviceId,
    Value<String?>? activeUserRole,
    Value<String?>? activeUserName,
    Value<String?>? activeStoreName,
    Value<String?>? activeUserEmail,
    Value<String?>? subscriptionToken,
    Value<String?>? subscriptionPlan,
    Value<String?>? subscriptionStatus,
    Value<String?>? trialEndsAtIso,
    Value<String?>? currentPeriodEndsAtIso,
    Value<String?>? graceEndsAtIso,
    Value<String?>? storeStatus,
    Value<String?>? scheduledDeleteAtIso,
    Value<String?>? lastServerTimeIso,
    Value<String?>? lastOnlineAtIso,
    Value<String?>? lastObservedWallIso,
    Value<int>? lastSyncSeq,
    Value<bool>? hppHydrated,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalSessionsCompanion(
      id: id ?? this.id,
      activeStoreId: activeStoreId ?? this.activeStoreId,
      activeUserId: activeUserId ?? this.activeUserId,
      activeDeviceId: activeDeviceId ?? this.activeDeviceId,
      activeUserRole: activeUserRole ?? this.activeUserRole,
      activeUserName: activeUserName ?? this.activeUserName,
      activeStoreName: activeStoreName ?? this.activeStoreName,
      activeUserEmail: activeUserEmail ?? this.activeUserEmail,
      subscriptionToken: subscriptionToken ?? this.subscriptionToken,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      trialEndsAtIso: trialEndsAtIso ?? this.trialEndsAtIso,
      currentPeriodEndsAtIso:
          currentPeriodEndsAtIso ?? this.currentPeriodEndsAtIso,
      graceEndsAtIso: graceEndsAtIso ?? this.graceEndsAtIso,
      storeStatus: storeStatus ?? this.storeStatus,
      scheduledDeleteAtIso: scheduledDeleteAtIso ?? this.scheduledDeleteAtIso,
      lastServerTimeIso: lastServerTimeIso ?? this.lastServerTimeIso,
      lastOnlineAtIso: lastOnlineAtIso ?? this.lastOnlineAtIso,
      lastObservedWallIso: lastObservedWallIso ?? this.lastObservedWallIso,
      lastSyncSeq: lastSyncSeq ?? this.lastSyncSeq,
      hppHydrated: hppHydrated ?? this.hppHydrated,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (activeStoreId.present) {
      map['active_store_id'] = Variable<String>(activeStoreId.value);
    }
    if (activeUserId.present) {
      map['active_user_id'] = Variable<String>(activeUserId.value);
    }
    if (activeDeviceId.present) {
      map['active_device_id'] = Variable<String>(activeDeviceId.value);
    }
    if (activeUserRole.present) {
      map['active_user_role'] = Variable<String>(activeUserRole.value);
    }
    if (activeUserName.present) {
      map['active_user_name'] = Variable<String>(activeUserName.value);
    }
    if (activeStoreName.present) {
      map['active_store_name'] = Variable<String>(activeStoreName.value);
    }
    if (activeUserEmail.present) {
      map['active_user_email'] = Variable<String>(activeUserEmail.value);
    }
    if (subscriptionToken.present) {
      map['subscription_token'] = Variable<String>(subscriptionToken.value);
    }
    if (subscriptionPlan.present) {
      map['subscription_plan'] = Variable<String>(subscriptionPlan.value);
    }
    if (subscriptionStatus.present) {
      map['subscription_status'] = Variable<String>(subscriptionStatus.value);
    }
    if (trialEndsAtIso.present) {
      map['trial_ends_at_iso'] = Variable<String>(trialEndsAtIso.value);
    }
    if (currentPeriodEndsAtIso.present) {
      map['current_period_ends_at_iso'] = Variable<String>(
        currentPeriodEndsAtIso.value,
      );
    }
    if (graceEndsAtIso.present) {
      map['grace_ends_at_iso'] = Variable<String>(graceEndsAtIso.value);
    }
    if (storeStatus.present) {
      map['store_status'] = Variable<String>(storeStatus.value);
    }
    if (scheduledDeleteAtIso.present) {
      map['scheduled_delete_at_iso'] = Variable<String>(
        scheduledDeleteAtIso.value,
      );
    }
    if (lastServerTimeIso.present) {
      map['last_server_time_iso'] = Variable<String>(lastServerTimeIso.value);
    }
    if (lastOnlineAtIso.present) {
      map['last_online_at_iso'] = Variable<String>(lastOnlineAtIso.value);
    }
    if (lastObservedWallIso.present) {
      map['last_observed_wall_iso'] = Variable<String>(
        lastObservedWallIso.value,
      );
    }
    if (lastSyncSeq.present) {
      map['last_sync_seq'] = Variable<int>(lastSyncSeq.value);
    }
    if (hppHydrated.present) {
      map['hpp_hydrated'] = Variable<bool>(hppHydrated.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSessionsCompanion(')
          ..write('id: $id, ')
          ..write('activeStoreId: $activeStoreId, ')
          ..write('activeUserId: $activeUserId, ')
          ..write('activeDeviceId: $activeDeviceId, ')
          ..write('activeUserRole: $activeUserRole, ')
          ..write('activeUserName: $activeUserName, ')
          ..write('activeStoreName: $activeStoreName, ')
          ..write('activeUserEmail: $activeUserEmail, ')
          ..write('subscriptionToken: $subscriptionToken, ')
          ..write('subscriptionPlan: $subscriptionPlan, ')
          ..write('subscriptionStatus: $subscriptionStatus, ')
          ..write('trialEndsAtIso: $trialEndsAtIso, ')
          ..write('currentPeriodEndsAtIso: $currentPeriodEndsAtIso, ')
          ..write('graceEndsAtIso: $graceEndsAtIso, ')
          ..write('storeStatus: $storeStatus, ')
          ..write('scheduledDeleteAtIso: $scheduledDeleteAtIso, ')
          ..write('lastServerTimeIso: $lastServerTimeIso, ')
          ..write('lastOnlineAtIso: $lastOnlineAtIso, ')
          ..write('lastObservedWallIso: $lastObservedWallIso, ')
          ..write('lastSyncSeq: $lastSyncSeq, ')
          ..write('hppHydrated: $hppHydrated, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StaffDirectoryTable extends StaffDirectory
    with TableInfo<$StaffDirectoryTable, StaffDirectoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaffDirectoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _pinOfflineVerifierMeta =
      const VerificationMeta('pinOfflineVerifier');
  @override
  late final GeneratedColumn<String> pinOfflineVerifier =
      GeneratedColumn<String>(
        'pin_offline_verifier',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    name,
    email,
    role,
    status,
    pinOfflineVerifier,
    avatarUrl,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staff_directory';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaffDirectoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('pin_offline_verifier')) {
      context.handle(
        _pinOfflineVerifierMeta,
        pinOfflineVerifier.isAcceptableOrUnknown(
          data['pin_offline_verifier']!,
          _pinOfflineVerifierMeta,
        ),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StaffDirectoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaffDirectoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      pinOfflineVerifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_offline_verifier'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $StaffDirectoryTable createAlias(String alias) {
    return $StaffDirectoryTable(attachedDatabase, alias);
  }
}

class StaffDirectoryData extends DataClass
    implements Insertable<StaffDirectoryData> {
  final String id;
  final String storeId;
  final String name;
  final String? email;
  final String role;
  final String status;
  final String? pinOfflineVerifier;
  final String? avatarUrl;
  final DateTime? updatedAt;
  const StaffDirectoryData({
    required this.id,
    required this.storeId,
    required this.name,
    this.email,
    required this.role,
    required this.status,
    this.pinOfflineVerifier,
    this.avatarUrl,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['role'] = Variable<String>(role);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || pinOfflineVerifier != null) {
      map['pin_offline_verifier'] = Variable<String>(pinOfflineVerifier);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  StaffDirectoryCompanion toCompanion(bool nullToAbsent) {
    return StaffDirectoryCompanion(
      id: Value(id),
      storeId: Value(storeId),
      name: Value(name),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      role: Value(role),
      status: Value(status),
      pinOfflineVerifier: pinOfflineVerifier == null && nullToAbsent
          ? const Value.absent()
          : Value(pinOfflineVerifier),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory StaffDirectoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaffDirectoryData(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String?>(json['email']),
      role: serializer.fromJson<String>(json['role']),
      status: serializer.fromJson<String>(json['status']),
      pinOfflineVerifier: serializer.fromJson<String?>(
        json['pinOfflineVerifier'],
      ),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String?>(email),
      'role': serializer.toJson<String>(role),
      'status': serializer.toJson<String>(status),
      'pinOfflineVerifier': serializer.toJson<String?>(pinOfflineVerifier),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  StaffDirectoryData copyWith({
    String? id,
    String? storeId,
    String? name,
    Value<String?> email = const Value.absent(),
    String? role,
    String? status,
    Value<String?> pinOfflineVerifier = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => StaffDirectoryData(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    name: name ?? this.name,
    email: email.present ? email.value : this.email,
    role: role ?? this.role,
    status: status ?? this.status,
    pinOfflineVerifier: pinOfflineVerifier.present
        ? pinOfflineVerifier.value
        : this.pinOfflineVerifier,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  StaffDirectoryData copyWithCompanion(StaffDirectoryCompanion data) {
    return StaffDirectoryData(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      role: data.role.present ? data.role.value : this.role,
      status: data.status.present ? data.status.value : this.status,
      pinOfflineVerifier: data.pinOfflineVerifier.present
          ? data.pinOfflineVerifier.value
          : this.pinOfflineVerifier,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaffDirectoryData(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('pinOfflineVerifier: $pinOfflineVerifier, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    name,
    email,
    role,
    status,
    pinOfflineVerifier,
    avatarUrl,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaffDirectoryData &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.name == this.name &&
          other.email == this.email &&
          other.role == this.role &&
          other.status == this.status &&
          other.pinOfflineVerifier == this.pinOfflineVerifier &&
          other.avatarUrl == this.avatarUrl &&
          other.updatedAt == this.updatedAt);
}

class StaffDirectoryCompanion extends UpdateCompanion<StaffDirectoryData> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> name;
  final Value<String?> email;
  final Value<String> role;
  final Value<String> status;
  final Value<String?> pinOfflineVerifier;
  final Value<String?> avatarUrl;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const StaffDirectoryCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    this.pinOfflineVerifier = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StaffDirectoryCompanion.insert({
    required String id,
    required String storeId,
    required String name,
    this.email = const Value.absent(),
    required String role,
    this.status = const Value.absent(),
    this.pinOfflineVerifier = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       name = Value(name),
       role = Value(role);
  static Insertable<StaffDirectoryData> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? role,
    Expression<String>? status,
    Expression<String>? pinOfflineVerifier,
    Expression<String>? avatarUrl,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (pinOfflineVerifier != null)
        'pin_offline_verifier': pinOfflineVerifier,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StaffDirectoryCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? name,
    Value<String?>? email,
    Value<String>? role,
    Value<String>? status,
    Value<String?>? pinOfflineVerifier,
    Value<String?>? avatarUrl,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return StaffDirectoryCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      pinOfflineVerifier: pinOfflineVerifier ?? this.pinOfflineVerifier,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (pinOfflineVerifier.present) {
      map['pin_offline_verifier'] = Variable<String>(pinOfflineVerifier.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StaffDirectoryCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('pinOfflineVerifier: $pinOfflineVerifier, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    name,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String storeId;
  final String name;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Category({
    required this.id,
    required this.storeId,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      storeId: Value(storeId),
      name: Value(name),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Category copyWith({
    String? id,
    String? storeId,
    String? name,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Category(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storeId, name, sortOrder, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String storeId,
    required String name,
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VariantGroupsTable extends VariantGroups
    with TableInfo<$VariantGroupsTable, VariantGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VariantGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _isRequiredMeta = const VerificationMeta(
    'isRequired',
  );
  @override
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
    'is_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _selectionTypeMeta = const VerificationMeta(
    'selectionType',
  );
  @override
  late final GeneratedColumn<String> selectionType = GeneratedColumn<String>(
    'selection_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('single'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    name,
    isRequired,
    selectionType,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'variant_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<VariantGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_required')) {
      context.handle(
        _isRequiredMeta,
        isRequired.isAcceptableOrUnknown(data['is_required']!, _isRequiredMeta),
      );
    }
    if (data.containsKey('selection_type')) {
      context.handle(
        _selectionTypeMeta,
        selectionType.isAcceptableOrUnknown(
          data['selection_type']!,
          _selectionTypeMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VariantGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VariantGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_required'],
      )!,
      selectionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selection_type'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VariantGroupsTable createAlias(String alias) {
    return $VariantGroupsTable(attachedDatabase, alias);
  }
}

class VariantGroup extends DataClass implements Insertable<VariantGroup> {
  final String id;
  final String storeId;
  final String name;
  final bool isRequired;
  final String selectionType;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const VariantGroup({
    required this.id,
    required this.storeId,
    required this.name,
    required this.isRequired,
    required this.selectionType,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['name'] = Variable<String>(name);
    map['is_required'] = Variable<bool>(isRequired);
    map['selection_type'] = Variable<String>(selectionType);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  VariantGroupsCompanion toCompanion(bool nullToAbsent) {
    return VariantGroupsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      name: Value(name),
      isRequired: Value(isRequired),
      selectionType: Value(selectionType),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory VariantGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VariantGroup(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      name: serializer.fromJson<String>(json['name']),
      isRequired: serializer.fromJson<bool>(json['isRequired']),
      selectionType: serializer.fromJson<String>(json['selectionType']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'name': serializer.toJson<String>(name),
      'isRequired': serializer.toJson<bool>(isRequired),
      'selectionType': serializer.toJson<String>(selectionType),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  VariantGroup copyWith({
    String? id,
    String? storeId,
    String? name,
    bool? isRequired,
    String? selectionType,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => VariantGroup(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    name: name ?? this.name,
    isRequired: isRequired ?? this.isRequired,
    selectionType: selectionType ?? this.selectionType,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VariantGroup copyWithCompanion(VariantGroupsCompanion data) {
    return VariantGroup(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      name: data.name.present ? data.name.value : this.name,
      isRequired: data.isRequired.present
          ? data.isRequired.value
          : this.isRequired,
      selectionType: data.selectionType.present
          ? data.selectionType.value
          : this.selectionType,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VariantGroup(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('isRequired: $isRequired, ')
          ..write('selectionType: $selectionType, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    name,
    isRequired,
    selectionType,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VariantGroup &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.name == this.name &&
          other.isRequired == this.isRequired &&
          other.selectionType == this.selectionType &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class VariantGroupsCompanion extends UpdateCompanion<VariantGroup> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> name;
  final Value<bool> isRequired;
  final Value<String> selectionType;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const VariantGroupsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.name = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.selectionType = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VariantGroupsCompanion.insert({
    required String id,
    required String storeId,
    required String name,
    this.isRequired = const Value.absent(),
    this.selectionType = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<VariantGroup> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? name,
    Expression<bool>? isRequired,
    Expression<String>? selectionType,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (name != null) 'name': name,
      if (isRequired != null) 'is_required': isRequired,
      if (selectionType != null) 'selection_type': selectionType,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VariantGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? name,
    Value<bool>? isRequired,
    Value<String>? selectionType,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return VariantGroupsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      isRequired: isRequired ?? this.isRequired,
      selectionType: selectionType ?? this.selectionType,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (selectionType.present) {
      map['selection_type'] = Variable<String>(selectionType.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VariantGroupsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('isRequired: $isRequired, ')
          ..write('selectionType: $selectionType, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VariantOptionsTable extends VariantOptions
    with TableInfo<$VariantOptionsTable, VariantOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VariantOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _extraPriceMeta = const VerificationMeta(
    'extraPrice',
  );
  @override
  late final GeneratedColumn<int> extraPrice = GeneratedColumn<int>(
    'extra_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _extraCostPriceMeta = const VerificationMeta(
    'extraCostPrice',
  );
  @override
  late final GeneratedColumn<int> extraCostPrice = GeneratedColumn<int>(
    'extra_cost_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    groupId,
    name,
    extraPrice,
    extraCostPrice,
    isAvailable,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'variant_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<VariantOption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('extra_price')) {
      context.handle(
        _extraPriceMeta,
        extraPrice.isAcceptableOrUnknown(data['extra_price']!, _extraPriceMeta),
      );
    }
    if (data.containsKey('extra_cost_price')) {
      context.handle(
        _extraCostPriceMeta,
        extraCostPrice.isAcceptableOrUnknown(
          data['extra_cost_price']!,
          _extraCostPriceMeta,
        ),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VariantOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VariantOption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      extraPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extra_price'],
      )!,
      extraCostPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extra_cost_price'],
      ),
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VariantOptionsTable createAlias(String alias) {
    return $VariantOptionsTable(attachedDatabase, alias);
  }
}

class VariantOption extends DataClass implements Insertable<VariantOption> {
  final String id;
  final String storeId;
  final String groupId;
  final String name;
  final int extraPrice;
  final int? extraCostPrice;
  final bool isAvailable;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const VariantOption({
    required this.id,
    required this.storeId,
    required this.groupId,
    required this.name,
    required this.extraPrice,
    this.extraCostPrice,
    required this.isAvailable,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['group_id'] = Variable<String>(groupId);
    map['name'] = Variable<String>(name);
    map['extra_price'] = Variable<int>(extraPrice);
    if (!nullToAbsent || extraCostPrice != null) {
      map['extra_cost_price'] = Variable<int>(extraCostPrice);
    }
    map['is_available'] = Variable<bool>(isAvailable);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  VariantOptionsCompanion toCompanion(bool nullToAbsent) {
    return VariantOptionsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      groupId: Value(groupId),
      name: Value(name),
      extraPrice: Value(extraPrice),
      extraCostPrice: extraCostPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(extraCostPrice),
      isAvailable: Value(isAvailable),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory VariantOption.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VariantOption(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      groupId: serializer.fromJson<String>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      extraPrice: serializer.fromJson<int>(json['extraPrice']),
      extraCostPrice: serializer.fromJson<int?>(json['extraCostPrice']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'groupId': serializer.toJson<String>(groupId),
      'name': serializer.toJson<String>(name),
      'extraPrice': serializer.toJson<int>(extraPrice),
      'extraCostPrice': serializer.toJson<int?>(extraCostPrice),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  VariantOption copyWith({
    String? id,
    String? storeId,
    String? groupId,
    String? name,
    int? extraPrice,
    Value<int?> extraCostPrice = const Value.absent(),
    bool? isAvailable,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => VariantOption(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    extraPrice: extraPrice ?? this.extraPrice,
    extraCostPrice: extraCostPrice.present
        ? extraCostPrice.value
        : this.extraCostPrice,
    isAvailable: isAvailable ?? this.isAvailable,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VariantOption copyWithCompanion(VariantOptionsCompanion data) {
    return VariantOption(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      extraPrice: data.extraPrice.present
          ? data.extraPrice.value
          : this.extraPrice,
      extraCostPrice: data.extraCostPrice.present
          ? data.extraCostPrice.value
          : this.extraCostPrice,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VariantOption(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('extraPrice: $extraPrice, ')
          ..write('extraCostPrice: $extraCostPrice, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    groupId,
    name,
    extraPrice,
    extraCostPrice,
    isAvailable,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VariantOption &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.extraPrice == this.extraPrice &&
          other.extraCostPrice == this.extraCostPrice &&
          other.isAvailable == this.isAvailable &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class VariantOptionsCompanion extends UpdateCompanion<VariantOption> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> groupId;
  final Value<String> name;
  final Value<int> extraPrice;
  final Value<int?> extraCostPrice;
  final Value<bool> isAvailable;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const VariantOptionsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.extraPrice = const Value.absent(),
    this.extraCostPrice = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VariantOptionsCompanion.insert({
    required String id,
    required String storeId,
    required String groupId,
    required String name,
    this.extraPrice = const Value.absent(),
    this.extraCostPrice = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       groupId = Value(groupId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<VariantOption> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<int>? extraPrice,
    Expression<int>? extraCostPrice,
    Expression<bool>? isAvailable,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (extraPrice != null) 'extra_price': extraPrice,
      if (extraCostPrice != null) 'extra_cost_price': extraCostPrice,
      if (isAvailable != null) 'is_available': isAvailable,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VariantOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? groupId,
    Value<String>? name,
    Value<int>? extraPrice,
    Value<int?>? extraCostPrice,
    Value<bool>? isAvailable,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return VariantOptionsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      extraPrice: extraPrice ?? this.extraPrice,
      extraCostPrice: extraCostPrice ?? this.extraCostPrice,
      isAvailable: isAvailable ?? this.isAvailable,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (extraPrice.present) {
      map['extra_price'] = Variable<int>(extraPrice.value);
    }
    if (extraCostPrice.present) {
      map['extra_cost_price'] = Variable<int>(extraCostPrice.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VariantOptionsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('extraPrice: $extraPrice, ')
          ..write('extraCostPrice: $extraCostPrice, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _sellPriceMeta = const VerificationMeta(
    'sellPrice',
  );
  @override
  late final GeneratedColumn<int> sellPrice = GeneratedColumn<int>(
    'sell_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<int> costPrice = GeneratedColumn<int>(
    'cost_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOpenPriceMeta = const VerificationMeta(
    'isOpenPrice',
  );
  @override
  late final GeneratedColumn<bool> isOpenPrice = GeneratedColumn<bool>(
    'is_open_price',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_open_price" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pcs'),
  );
  static const VerificationMeta _allowDecimalQtyMeta = const VerificationMeta(
    'allowDecimalQty',
  );
  @override
  late final GeneratedColumn<bool> allowDecimalQty = GeneratedColumn<bool>(
    'allow_decimal_qty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_decimal_qty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trackStockMeta = const VerificationMeta(
    'trackStock',
  );
  @override
  late final GeneratedColumn<bool> trackStock = GeneratedColumn<bool>(
    'track_stock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("track_stock" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _stockQtyMeta = const VerificationMeta(
    'stockQty',
  );
  @override
  late final GeneratedColumn<double> stockQty = GeneratedColumn<double>(
    'stock_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('available'),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localImagePathMeta = const VerificationMeta(
    'localImagePath',
  );
  @override
  late final GeneratedColumn<String> localImagePath = GeneratedColumn<String>(
    'local_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    categoryId,
    name,
    sellPrice,
    costPrice,
    isOpenPrice,
    sku,
    unit,
    allowDecimalQty,
    trackStock,
    stockQty,
    status,
    imageUrl,
    localImagePath,
    description,
    deletedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sell_price')) {
      context.handle(
        _sellPriceMeta,
        sellPrice.isAcceptableOrUnknown(data['sell_price']!, _sellPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_sellPriceMeta);
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    }
    if (data.containsKey('is_open_price')) {
      context.handle(
        _isOpenPriceMeta,
        isOpenPrice.isAcceptableOrUnknown(
          data['is_open_price']!,
          _isOpenPriceMeta,
        ),
      );
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('allow_decimal_qty')) {
      context.handle(
        _allowDecimalQtyMeta,
        allowDecimalQty.isAcceptableOrUnknown(
          data['allow_decimal_qty']!,
          _allowDecimalQtyMeta,
        ),
      );
    }
    if (data.containsKey('track_stock')) {
      context.handle(
        _trackStockMeta,
        trackStock.isAcceptableOrUnknown(data['track_stock']!, _trackStockMeta),
      );
    }
    if (data.containsKey('stock_qty')) {
      context.handle(
        _stockQtyMeta,
        stockQty.isAcceptableOrUnknown(data['stock_qty']!, _stockQtyMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('local_image_path')) {
      context.handle(
        _localImagePathMeta,
        localImagePath.isAcceptableOrUnknown(
          data['local_image_path']!,
          _localImagePathMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sellPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sell_price'],
      )!,
      costPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_price'],
      ),
      isOpenPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_open_price'],
      )!,
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      allowDecimalQty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_decimal_qty'],
      )!,
      trackStock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}track_stock'],
      )!,
      stockQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stock_qty'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      localImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_image_path'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String storeId;
  final String? categoryId;
  final String name;
  final int sellPrice;
  final int? costPrice;
  final bool isOpenPrice;
  final String? sku;
  final String unit;
  final bool allowDecimalQty;
  final bool trackStock;
  final double stockQty;
  final String status;
  final String? imageUrl;
  final String? localImagePath;
  final String? description;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Product({
    required this.id,
    required this.storeId,
    this.categoryId,
    required this.name,
    required this.sellPrice,
    this.costPrice,
    required this.isOpenPrice,
    this.sku,
    required this.unit,
    required this.allowDecimalQty,
    required this.trackStock,
    required this.stockQty,
    required this.status,
    this.imageUrl,
    this.localImagePath,
    this.description,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['name'] = Variable<String>(name);
    map['sell_price'] = Variable<int>(sellPrice);
    if (!nullToAbsent || costPrice != null) {
      map['cost_price'] = Variable<int>(costPrice);
    }
    map['is_open_price'] = Variable<bool>(isOpenPrice);
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    map['unit'] = Variable<String>(unit);
    map['allow_decimal_qty'] = Variable<bool>(allowDecimalQty);
    map['track_stock'] = Variable<bool>(trackStock);
    map['stock_qty'] = Variable<double>(stockQty);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || localImagePath != null) {
      map['local_image_path'] = Variable<String>(localImagePath);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      name: Value(name),
      sellPrice: Value(sellPrice),
      costPrice: costPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(costPrice),
      isOpenPrice: Value(isOpenPrice),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      unit: Value(unit),
      allowDecimalQty: Value(allowDecimalQty),
      trackStock: Value(trackStock),
      stockQty: Value(stockQty),
      status: Value(status),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      localImagePath: localImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localImagePath),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      name: serializer.fromJson<String>(json['name']),
      sellPrice: serializer.fromJson<int>(json['sellPrice']),
      costPrice: serializer.fromJson<int?>(json['costPrice']),
      isOpenPrice: serializer.fromJson<bool>(json['isOpenPrice']),
      sku: serializer.fromJson<String?>(json['sku']),
      unit: serializer.fromJson<String>(json['unit']),
      allowDecimalQty: serializer.fromJson<bool>(json['allowDecimalQty']),
      trackStock: serializer.fromJson<bool>(json['trackStock']),
      stockQty: serializer.fromJson<double>(json['stockQty']),
      status: serializer.fromJson<String>(json['status']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      localImagePath: serializer.fromJson<String?>(json['localImagePath']),
      description: serializer.fromJson<String?>(json['description']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'name': serializer.toJson<String>(name),
      'sellPrice': serializer.toJson<int>(sellPrice),
      'costPrice': serializer.toJson<int?>(costPrice),
      'isOpenPrice': serializer.toJson<bool>(isOpenPrice),
      'sku': serializer.toJson<String?>(sku),
      'unit': serializer.toJson<String>(unit),
      'allowDecimalQty': serializer.toJson<bool>(allowDecimalQty),
      'trackStock': serializer.toJson<bool>(trackStock),
      'stockQty': serializer.toJson<double>(stockQty),
      'status': serializer.toJson<String>(status),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'localImagePath': serializer.toJson<String?>(localImagePath),
      'description': serializer.toJson<String?>(description),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Product copyWith({
    String? id,
    String? storeId,
    Value<String?> categoryId = const Value.absent(),
    String? name,
    int? sellPrice,
    Value<int?> costPrice = const Value.absent(),
    bool? isOpenPrice,
    Value<String?> sku = const Value.absent(),
    String? unit,
    bool? allowDecimalQty,
    bool? trackStock,
    double? stockQty,
    String? status,
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> localImagePath = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Product(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    name: name ?? this.name,
    sellPrice: sellPrice ?? this.sellPrice,
    costPrice: costPrice.present ? costPrice.value : this.costPrice,
    isOpenPrice: isOpenPrice ?? this.isOpenPrice,
    sku: sku.present ? sku.value : this.sku,
    unit: unit ?? this.unit,
    allowDecimalQty: allowDecimalQty ?? this.allowDecimalQty,
    trackStock: trackStock ?? this.trackStock,
    stockQty: stockQty ?? this.stockQty,
    status: status ?? this.status,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    localImagePath: localImagePath.present
        ? localImagePath.value
        : this.localImagePath,
    description: description.present ? description.value : this.description,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
      sellPrice: data.sellPrice.present ? data.sellPrice.value : this.sellPrice,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      isOpenPrice: data.isOpenPrice.present
          ? data.isOpenPrice.value
          : this.isOpenPrice,
      sku: data.sku.present ? data.sku.value : this.sku,
      unit: data.unit.present ? data.unit.value : this.unit,
      allowDecimalQty: data.allowDecimalQty.present
          ? data.allowDecimalQty.value
          : this.allowDecimalQty,
      trackStock: data.trackStock.present
          ? data.trackStock.value
          : this.trackStock,
      stockQty: data.stockQty.present ? data.stockQty.value : this.stockQty,
      status: data.status.present ? data.status.value : this.status,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      localImagePath: data.localImagePath.present
          ? data.localImagePath.value
          : this.localImagePath,
      description: data.description.present
          ? data.description.value
          : this.description,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('sellPrice: $sellPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('isOpenPrice: $isOpenPrice, ')
          ..write('sku: $sku, ')
          ..write('unit: $unit, ')
          ..write('allowDecimalQty: $allowDecimalQty, ')
          ..write('trackStock: $trackStock, ')
          ..write('stockQty: $stockQty, ')
          ..write('status: $status, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('description: $description, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    categoryId,
    name,
    sellPrice,
    costPrice,
    isOpenPrice,
    sku,
    unit,
    allowDecimalQty,
    trackStock,
    stockQty,
    status,
    imageUrl,
    localImagePath,
    description,
    deletedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.categoryId == this.categoryId &&
          other.name == this.name &&
          other.sellPrice == this.sellPrice &&
          other.costPrice == this.costPrice &&
          other.isOpenPrice == this.isOpenPrice &&
          other.sku == this.sku &&
          other.unit == this.unit &&
          other.allowDecimalQty == this.allowDecimalQty &&
          other.trackStock == this.trackStock &&
          other.stockQty == this.stockQty &&
          other.status == this.status &&
          other.imageUrl == this.imageUrl &&
          other.localImagePath == this.localImagePath &&
          other.description == this.description &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String?> categoryId;
  final Value<String> name;
  final Value<int> sellPrice;
  final Value<int?> costPrice;
  final Value<bool> isOpenPrice;
  final Value<String?> sku;
  final Value<String> unit;
  final Value<bool> allowDecimalQty;
  final Value<bool> trackStock;
  final Value<double> stockQty;
  final Value<String> status;
  final Value<String?> imageUrl;
  final Value<String?> localImagePath;
  final Value<String?> description;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.sellPrice = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.isOpenPrice = const Value.absent(),
    this.sku = const Value.absent(),
    this.unit = const Value.absent(),
    this.allowDecimalQty = const Value.absent(),
    this.trackStock = const Value.absent(),
    this.stockQty = const Value.absent(),
    this.status = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.description = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String storeId,
    this.categoryId = const Value.absent(),
    required String name,
    required int sellPrice,
    this.costPrice = const Value.absent(),
    this.isOpenPrice = const Value.absent(),
    this.sku = const Value.absent(),
    this.unit = const Value.absent(),
    this.allowDecimalQty = const Value.absent(),
    this.trackStock = const Value.absent(),
    this.stockQty = const Value.absent(),
    this.status = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.description = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       name = Value(name),
       sellPrice = Value(sellPrice),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? categoryId,
    Expression<String>? name,
    Expression<int>? sellPrice,
    Expression<int>? costPrice,
    Expression<bool>? isOpenPrice,
    Expression<String>? sku,
    Expression<String>? unit,
    Expression<bool>? allowDecimalQty,
    Expression<bool>? trackStock,
    Expression<double>? stockQty,
    Expression<String>? status,
    Expression<String>? imageUrl,
    Expression<String>? localImagePath,
    Expression<String>? description,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
      if (sellPrice != null) 'sell_price': sellPrice,
      if (costPrice != null) 'cost_price': costPrice,
      if (isOpenPrice != null) 'is_open_price': isOpenPrice,
      if (sku != null) 'sku': sku,
      if (unit != null) 'unit': unit,
      if (allowDecimalQty != null) 'allow_decimal_qty': allowDecimalQty,
      if (trackStock != null) 'track_stock': trackStock,
      if (stockQty != null) 'stock_qty': stockQty,
      if (status != null) 'status': status,
      if (imageUrl != null) 'image_url': imageUrl,
      if (localImagePath != null) 'local_image_path': localImagePath,
      if (description != null) 'description': description,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String?>? categoryId,
    Value<String>? name,
    Value<int>? sellPrice,
    Value<int?>? costPrice,
    Value<bool>? isOpenPrice,
    Value<String?>? sku,
    Value<String>? unit,
    Value<bool>? allowDecimalQty,
    Value<bool>? trackStock,
    Value<double>? stockQty,
    Value<String>? status,
    Value<String?>? imageUrl,
    Value<String?>? localImagePath,
    Value<String?>? description,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      sellPrice: sellPrice ?? this.sellPrice,
      costPrice: costPrice ?? this.costPrice,
      isOpenPrice: isOpenPrice ?? this.isOpenPrice,
      sku: sku ?? this.sku,
      unit: unit ?? this.unit,
      allowDecimalQty: allowDecimalQty ?? this.allowDecimalQty,
      trackStock: trackStock ?? this.trackStock,
      stockQty: stockQty ?? this.stockQty,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      localImagePath: localImagePath ?? this.localImagePath,
      description: description ?? this.description,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sellPrice.present) {
      map['sell_price'] = Variable<int>(sellPrice.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<int>(costPrice.value);
    }
    if (isOpenPrice.present) {
      map['is_open_price'] = Variable<bool>(isOpenPrice.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (allowDecimalQty.present) {
      map['allow_decimal_qty'] = Variable<bool>(allowDecimalQty.value);
    }
    if (trackStock.present) {
      map['track_stock'] = Variable<bool>(trackStock.value);
    }
    if (stockQty.present) {
      map['stock_qty'] = Variable<double>(stockQty.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (localImagePath.present) {
      map['local_image_path'] = Variable<String>(localImagePath.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('sellPrice: $sellPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('isOpenPrice: $isOpenPrice, ')
          ..write('sku: $sku, ')
          ..write('unit: $unit, ')
          ..write('allowDecimalQty: $allowDecimalQty, ')
          ..write('trackStock: $trackStock, ')
          ..write('stockQty: $stockQty, ')
          ..write('status: $status, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('description: $description, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductVariantGroupsTable extends ProductVariantGroups
    with TableInfo<$ProductVariantGroupsTable, ProductVariantGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductVariantGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantGroupIdMeta = const VerificationMeta(
    'variantGroupId',
  );
  @override
  late final GeneratedColumn<String> variantGroupId = GeneratedColumn<String>(
    'variant_group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    productId,
    variantGroupId,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_variant_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductVariantGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('variant_group_id')) {
      context.handle(
        _variantGroupIdMeta,
        variantGroupId.isAcceptableOrUnknown(
          data['variant_group_id']!,
          _variantGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variantGroupIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductVariantGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductVariantGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      variantGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_group_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ProductVariantGroupsTable createAlias(String alias) {
    return $ProductVariantGroupsTable(attachedDatabase, alias);
  }
}

class ProductVariantGroup extends DataClass
    implements Insertable<ProductVariantGroup> {
  final String id;
  final String storeId;
  final String productId;
  final String variantGroupId;
  final int sortOrder;
  const ProductVariantGroup({
    required this.id,
    required this.storeId,
    required this.productId,
    required this.variantGroupId,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['product_id'] = Variable<String>(productId);
    map['variant_group_id'] = Variable<String>(variantGroupId);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ProductVariantGroupsCompanion toCompanion(bool nullToAbsent) {
    return ProductVariantGroupsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      productId: Value(productId),
      variantGroupId: Value(variantGroupId),
      sortOrder: Value(sortOrder),
    );
  }

  factory ProductVariantGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductVariantGroup(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      productId: serializer.fromJson<String>(json['productId']),
      variantGroupId: serializer.fromJson<String>(json['variantGroupId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'productId': serializer.toJson<String>(productId),
      'variantGroupId': serializer.toJson<String>(variantGroupId),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ProductVariantGroup copyWith({
    String? id,
    String? storeId,
    String? productId,
    String? variantGroupId,
    int? sortOrder,
  }) => ProductVariantGroup(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    productId: productId ?? this.productId,
    variantGroupId: variantGroupId ?? this.variantGroupId,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ProductVariantGroup copyWithCompanion(ProductVariantGroupsCompanion data) {
    return ProductVariantGroup(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      productId: data.productId.present ? data.productId.value : this.productId,
      variantGroupId: data.variantGroupId.present
          ? data.variantGroupId.value
          : this.variantGroupId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantGroup(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('variantGroupId: $variantGroupId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storeId, productId, variantGroupId, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductVariantGroup &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.productId == this.productId &&
          other.variantGroupId == this.variantGroupId &&
          other.sortOrder == this.sortOrder);
}

class ProductVariantGroupsCompanion
    extends UpdateCompanion<ProductVariantGroup> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> productId;
  final Value<String> variantGroupId;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ProductVariantGroupsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.productId = const Value.absent(),
    this.variantGroupId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductVariantGroupsCompanion.insert({
    required String id,
    required String storeId,
    required String productId,
    required String variantGroupId,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       productId = Value(productId),
       variantGroupId = Value(variantGroupId);
  static Insertable<ProductVariantGroup> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? productId,
    Expression<String>? variantGroupId,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (productId != null) 'product_id': productId,
      if (variantGroupId != null) 'variant_group_id': variantGroupId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductVariantGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? productId,
    Value<String>? variantGroupId,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ProductVariantGroupsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      productId: productId ?? this.productId,
      variantGroupId: variantGroupId ?? this.variantGroupId,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (variantGroupId.present) {
      map['variant_group_id'] = Variable<String>(variantGroupId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantGroupsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('variantGroupId: $variantGroupId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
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
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deltaQtyMeta = const VerificationMeta(
    'deltaQty',
  );
  @override
  late final GeneratedColumn<double> deltaQty = GeneratedColumn<double>(
    'delta_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceAfterMeta = const VerificationMeta(
    'balanceAfter',
  );
  @override
  late final GeneratedColumn<double> balanceAfter = GeneratedColumn<double>(
    'balance_after',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    storeId,
    productId,
    userId,
    orderId,
    type,
    deltaQty,
    balanceAfter,
    reason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('delta_qty')) {
      context.handle(
        _deltaQtyMeta,
        deltaQty.isAcceptableOrUnknown(data['delta_qty']!, _deltaQtyMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaQtyMeta);
    }
    if (data.containsKey('balance_after')) {
      context.handle(
        _balanceAfterMeta,
        balanceAfter.isAcceptableOrUnknown(
          data['balance_after']!,
          _balanceAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balanceAfterMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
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
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      deltaQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}delta_qty'],
      )!,
      balanceAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}balance_after'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final String id;
  final String storeId;
  final String productId;
  final String userId;
  final String? orderId;
  final String type;
  final double deltaQty;
  final double balanceAfter;
  final String? reason;
  final DateTime createdAt;
  const StockMovement({
    required this.id,
    required this.storeId,
    required this.productId,
    required this.userId,
    this.orderId,
    required this.type,
    required this.deltaQty,
    required this.balanceAfter,
    this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['product_id'] = Variable<String>(productId);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<String>(orderId);
    }
    map['type'] = Variable<String>(type);
    map['delta_qty'] = Variable<double>(deltaQty);
    map['balance_after'] = Variable<double>(balanceAfter);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      productId: Value(productId),
      userId: Value(userId),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      type: Value(type),
      deltaQty: Value(deltaQty),
      balanceAfter: Value(balanceAfter),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      productId: serializer.fromJson<String>(json['productId']),
      userId: serializer.fromJson<String>(json['userId']),
      orderId: serializer.fromJson<String?>(json['orderId']),
      type: serializer.fromJson<String>(json['type']),
      deltaQty: serializer.fromJson<double>(json['deltaQty']),
      balanceAfter: serializer.fromJson<double>(json['balanceAfter']),
      reason: serializer.fromJson<String?>(json['reason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'productId': serializer.toJson<String>(productId),
      'userId': serializer.toJson<String>(userId),
      'orderId': serializer.toJson<String?>(orderId),
      'type': serializer.toJson<String>(type),
      'deltaQty': serializer.toJson<double>(deltaQty),
      'balanceAfter': serializer.toJson<double>(balanceAfter),
      'reason': serializer.toJson<String?>(reason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockMovement copyWith({
    String? id,
    String? storeId,
    String? productId,
    String? userId,
    Value<String?> orderId = const Value.absent(),
    String? type,
    double? deltaQty,
    double? balanceAfter,
    Value<String?> reason = const Value.absent(),
    DateTime? createdAt,
  }) => StockMovement(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    productId: productId ?? this.productId,
    userId: userId ?? this.userId,
    orderId: orderId.present ? orderId.value : this.orderId,
    type: type ?? this.type,
    deltaQty: deltaQty ?? this.deltaQty,
    balanceAfter: balanceAfter ?? this.balanceAfter,
    reason: reason.present ? reason.value : this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      productId: data.productId.present ? data.productId.value : this.productId,
      userId: data.userId.present ? data.userId.value : this.userId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      type: data.type.present ? data.type.value : this.type,
      deltaQty: data.deltaQty.present ? data.deltaQty.value : this.deltaQty,
      balanceAfter: data.balanceAfter.present
          ? data.balanceAfter.value
          : this.balanceAfter,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('userId: $userId, ')
          ..write('orderId: $orderId, ')
          ..write('type: $type, ')
          ..write('deltaQty: $deltaQty, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    productId,
    userId,
    orderId,
    type,
    deltaQty,
    balanceAfter,
    reason,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.productId == this.productId &&
          other.userId == this.userId &&
          other.orderId == this.orderId &&
          other.type == this.type &&
          other.deltaQty == this.deltaQty &&
          other.balanceAfter == this.balanceAfter &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> productId;
  final Value<String> userId;
  final Value<String?> orderId;
  final Value<String> type;
  final Value<double> deltaQty;
  final Value<double> balanceAfter;
  final Value<String?> reason;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.productId = const Value.absent(),
    this.userId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.type = const Value.absent(),
    this.deltaQty = const Value.absent(),
    this.balanceAfter = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    required String id,
    required String storeId,
    required String productId,
    required String userId,
    this.orderId = const Value.absent(),
    required String type,
    required double deltaQty,
    required double balanceAfter,
    this.reason = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       productId = Value(productId),
       userId = Value(userId),
       type = Value(type),
       deltaQty = Value(deltaQty),
       balanceAfter = Value(balanceAfter),
       createdAt = Value(createdAt);
  static Insertable<StockMovement> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? productId,
    Expression<String>? userId,
    Expression<String>? orderId,
    Expression<String>? type,
    Expression<double>? deltaQty,
    Expression<double>? balanceAfter,
    Expression<String>? reason,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (productId != null) 'product_id': productId,
      if (userId != null) 'user_id': userId,
      if (orderId != null) 'order_id': orderId,
      if (type != null) 'type': type,
      if (deltaQty != null) 'delta_qty': deltaQty,
      if (balanceAfter != null) 'balance_after': balanceAfter,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? productId,
    Value<String>? userId,
    Value<String?>? orderId,
    Value<String>? type,
    Value<double>? deltaQty,
    Value<double>? balanceAfter,
    Value<String?>? reason,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      productId: productId ?? this.productId,
      userId: userId ?? this.userId,
      orderId: orderId ?? this.orderId,
      type: type ?? this.type,
      deltaQty: deltaQty ?? this.deltaQty,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (deltaQty.present) {
      map['delta_qty'] = Variable<double>(deltaQty.value);
    }
    if (balanceAfter.present) {
      map['balance_after'] = Variable<double>(balanceAfter.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('userId: $userId, ')
          ..write('orderId: $orderId, ')
          ..write('type: $type, ')
          ..write('deltaQty: $deltaQty, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShiftsTable extends Shifts with TableInfo<$ShiftsTable, Shift> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShiftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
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
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingCashMeta = const VerificationMeta(
    'openingCash',
  );
  @override
  late final GeneratedColumn<int> openingCash = GeneratedColumn<int>(
    'opening_cash',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countedCashMeta = const VerificationMeta(
    'countedCash',
  );
  @override
  late final GeneratedColumn<int> countedCash = GeneratedColumn<int>(
    'counted_cash',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedCashMeta = const VerificationMeta(
    'expectedCash',
  );
  @override
  late final GeneratedColumn<int> expectedCash = GeneratedColumn<int>(
    'expected_cash',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashDifferenceMeta = const VerificationMeta(
    'cashDifference',
  );
  @override
  late final GeneratedColumn<int> cashDifference = GeneratedColumn<int>(
    'cash_difference',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    userId,
    deviceId,
    openingCash,
    openedAt,
    closedAt,
    countedCash,
    expectedCash,
    cashDifference,
    status,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shifts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Shift> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('opening_cash')) {
      context.handle(
        _openingCashMeta,
        openingCash.isAcceptableOrUnknown(
          data['opening_cash']!,
          _openingCashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingCashMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('counted_cash')) {
      context.handle(
        _countedCashMeta,
        countedCash.isAcceptableOrUnknown(
          data['counted_cash']!,
          _countedCashMeta,
        ),
      );
    }
    if (data.containsKey('expected_cash')) {
      context.handle(
        _expectedCashMeta,
        expectedCash.isAcceptableOrUnknown(
          data['expected_cash']!,
          _expectedCashMeta,
        ),
      );
    }
    if (data.containsKey('cash_difference')) {
      context.handle(
        _cashDifferenceMeta,
        cashDifference.isAcceptableOrUnknown(
          data['cash_difference']!,
          _cashDifferenceMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Shift map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Shift(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      openingCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_cash'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      countedCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_cash'],
      ),
      expectedCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_cash'],
      ),
      cashDifference: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_difference'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $ShiftsTable createAlias(String alias) {
    return $ShiftsTable(attachedDatabase, alias);
  }
}

class Shift extends DataClass implements Insertable<Shift> {
  final String id;
  final String storeId;
  final String userId;
  final String deviceId;
  final int openingCash;
  final DateTime openedAt;
  final DateTime? closedAt;
  final int? countedCash;
  final int? expectedCash;
  final int? cashDifference;
  final String status;
  final String? notes;
  const Shift({
    required this.id,
    required this.storeId,
    required this.userId,
    required this.deviceId,
    required this.openingCash,
    required this.openedAt,
    this.closedAt,
    this.countedCash,
    this.expectedCash,
    this.cashDifference,
    required this.status,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['user_id'] = Variable<String>(userId);
    map['device_id'] = Variable<String>(deviceId);
    map['opening_cash'] = Variable<int>(openingCash);
    map['opened_at'] = Variable<DateTime>(openedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    if (!nullToAbsent || countedCash != null) {
      map['counted_cash'] = Variable<int>(countedCash);
    }
    if (!nullToAbsent || expectedCash != null) {
      map['expected_cash'] = Variable<int>(expectedCash);
    }
    if (!nullToAbsent || cashDifference != null) {
      map['cash_difference'] = Variable<int>(cashDifference);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  ShiftsCompanion toCompanion(bool nullToAbsent) {
    return ShiftsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      userId: Value(userId),
      deviceId: Value(deviceId),
      openingCash: Value(openingCash),
      openedAt: Value(openedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      countedCash: countedCash == null && nullToAbsent
          ? const Value.absent()
          : Value(countedCash),
      expectedCash: expectedCash == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedCash),
      cashDifference: cashDifference == null && nullToAbsent
          ? const Value.absent()
          : Value(cashDifference),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory Shift.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Shift(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      userId: serializer.fromJson<String>(json['userId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      openingCash: serializer.fromJson<int>(json['openingCash']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      countedCash: serializer.fromJson<int?>(json['countedCash']),
      expectedCash: serializer.fromJson<int?>(json['expectedCash']),
      cashDifference: serializer.fromJson<int?>(json['cashDifference']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'userId': serializer.toJson<String>(userId),
      'deviceId': serializer.toJson<String>(deviceId),
      'openingCash': serializer.toJson<int>(openingCash),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'countedCash': serializer.toJson<int?>(countedCash),
      'expectedCash': serializer.toJson<int?>(expectedCash),
      'cashDifference': serializer.toJson<int?>(cashDifference),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  Shift copyWith({
    String? id,
    String? storeId,
    String? userId,
    String? deviceId,
    int? openingCash,
    DateTime? openedAt,
    Value<DateTime?> closedAt = const Value.absent(),
    Value<int?> countedCash = const Value.absent(),
    Value<int?> expectedCash = const Value.absent(),
    Value<int?> cashDifference = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
  }) => Shift(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    userId: userId ?? this.userId,
    deviceId: deviceId ?? this.deviceId,
    openingCash: openingCash ?? this.openingCash,
    openedAt: openedAt ?? this.openedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    countedCash: countedCash.present ? countedCash.value : this.countedCash,
    expectedCash: expectedCash.present ? expectedCash.value : this.expectedCash,
    cashDifference: cashDifference.present
        ? cashDifference.value
        : this.cashDifference,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
  );
  Shift copyWithCompanion(ShiftsCompanion data) {
    return Shift(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      userId: data.userId.present ? data.userId.value : this.userId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      openingCash: data.openingCash.present
          ? data.openingCash.value
          : this.openingCash,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      countedCash: data.countedCash.present
          ? data.countedCash.value
          : this.countedCash,
      expectedCash: data.expectedCash.present
          ? data.expectedCash.value
          : this.expectedCash,
      cashDifference: data.cashDifference.present
          ? data.cashDifference.value
          : this.cashDifference,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Shift(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('userId: $userId, ')
          ..write('deviceId: $deviceId, ')
          ..write('openingCash: $openingCash, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('countedCash: $countedCash, ')
          ..write('expectedCash: $expectedCash, ')
          ..write('cashDifference: $cashDifference, ')
          ..write('status: $status, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    userId,
    deviceId,
    openingCash,
    openedAt,
    closedAt,
    countedCash,
    expectedCash,
    cashDifference,
    status,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Shift &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.userId == this.userId &&
          other.deviceId == this.deviceId &&
          other.openingCash == this.openingCash &&
          other.openedAt == this.openedAt &&
          other.closedAt == this.closedAt &&
          other.countedCash == this.countedCash &&
          other.expectedCash == this.expectedCash &&
          other.cashDifference == this.cashDifference &&
          other.status == this.status &&
          other.notes == this.notes);
}

class ShiftsCompanion extends UpdateCompanion<Shift> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> userId;
  final Value<String> deviceId;
  final Value<int> openingCash;
  final Value<DateTime> openedAt;
  final Value<DateTime?> closedAt;
  final Value<int?> countedCash;
  final Value<int?> expectedCash;
  final Value<int?> cashDifference;
  final Value<String> status;
  final Value<String?> notes;
  final Value<int> rowid;
  const ShiftsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.userId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.openingCash = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.countedCash = const Value.absent(),
    this.expectedCash = const Value.absent(),
    this.cashDifference = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShiftsCompanion.insert({
    required String id,
    required String storeId,
    required String userId,
    required String deviceId,
    required int openingCash,
    required DateTime openedAt,
    this.closedAt = const Value.absent(),
    this.countedCash = const Value.absent(),
    this.expectedCash = const Value.absent(),
    this.cashDifference = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       userId = Value(userId),
       deviceId = Value(deviceId),
       openingCash = Value(openingCash),
       openedAt = Value(openedAt);
  static Insertable<Shift> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? userId,
    Expression<String>? deviceId,
    Expression<int>? openingCash,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? closedAt,
    Expression<int>? countedCash,
    Expression<int>? expectedCash,
    Expression<int>? cashDifference,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (userId != null) 'user_id': userId,
      if (deviceId != null) 'device_id': deviceId,
      if (openingCash != null) 'opening_cash': openingCash,
      if (openedAt != null) 'opened_at': openedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (countedCash != null) 'counted_cash': countedCash,
      if (expectedCash != null) 'expected_cash': expectedCash,
      if (cashDifference != null) 'cash_difference': cashDifference,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShiftsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? userId,
    Value<String>? deviceId,
    Value<int>? openingCash,
    Value<DateTime>? openedAt,
    Value<DateTime?>? closedAt,
    Value<int?>? countedCash,
    Value<int?>? expectedCash,
    Value<int?>? cashDifference,
    Value<String>? status,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return ShiftsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      userId: userId ?? this.userId,
      deviceId: deviceId ?? this.deviceId,
      openingCash: openingCash ?? this.openingCash,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      countedCash: countedCash ?? this.countedCash,
      expectedCash: expectedCash ?? this.expectedCash,
      cashDifference: cashDifference ?? this.cashDifference,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (openingCash.present) {
      map['opening_cash'] = Variable<int>(openingCash.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (countedCash.present) {
      map['counted_cash'] = Variable<int>(countedCash.value);
    }
    if (expectedCash.present) {
      map['expected_cash'] = Variable<int>(expectedCash.value);
    }
    if (cashDifference.present) {
      map['cash_difference'] = Variable<int>(cashDifference.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShiftsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('userId: $userId, ')
          ..write('deviceId: $deviceId, ')
          ..write('openingCash: $openingCash, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('countedCash: $countedCash, ')
          ..write('expectedCash: $expectedCash, ')
          ..write('cashDifference: $cashDifference, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashMovementsTable extends CashMovements
    with TableInfo<$CashMovementsTable, CashMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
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
    storeId,
    shiftId,
    userId,
    orderId,
    type,
    amount,
    reason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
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
  CashMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CashMovementsTable createAlias(String alias) {
    return $CashMovementsTable(attachedDatabase, alias);
  }
}

class CashMovement extends DataClass implements Insertable<CashMovement> {
  final String id;
  final String storeId;
  final String? shiftId;
  final String userId;
  final String? orderId;
  final String type;
  final int amount;
  final String reason;
  final DateTime createdAt;
  const CashMovement({
    required this.id,
    required this.storeId,
    this.shiftId,
    required this.userId,
    this.orderId,
    required this.type,
    required this.amount,
    required this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    if (!nullToAbsent || shiftId != null) {
      map['shift_id'] = Variable<String>(shiftId);
    }
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<String>(orderId);
    }
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<int>(amount);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CashMovementsCompanion toCompanion(bool nullToAbsent) {
    return CashMovementsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      shiftId: shiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftId),
      userId: Value(userId),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      type: Value(type),
      amount: Value(amount),
      reason: Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory CashMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMovement(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      shiftId: serializer.fromJson<String?>(json['shiftId']),
      userId: serializer.fromJson<String>(json['userId']),
      orderId: serializer.fromJson<String?>(json['orderId']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'shiftId': serializer.toJson<String?>(shiftId),
      'userId': serializer.toJson<String>(userId),
      'orderId': serializer.toJson<String?>(orderId),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<int>(amount),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CashMovement copyWith({
    String? id,
    String? storeId,
    Value<String?> shiftId = const Value.absent(),
    String? userId,
    Value<String?> orderId = const Value.absent(),
    String? type,
    int? amount,
    String? reason,
    DateTime? createdAt,
  }) => CashMovement(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    shiftId: shiftId.present ? shiftId.value : this.shiftId,
    userId: userId ?? this.userId,
    orderId: orderId.present ? orderId.value : this.orderId,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  CashMovement copyWithCompanion(CashMovementsCompanion data) {
    return CashMovement(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      userId: data.userId.present ? data.userId.value : this.userId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMovement(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('shiftId: $shiftId, ')
          ..write('userId: $userId, ')
          ..write('orderId: $orderId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    shiftId,
    userId,
    orderId,
    type,
    amount,
    reason,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovement &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.shiftId == this.shiftId &&
          other.userId == this.userId &&
          other.orderId == this.orderId &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class CashMovementsCompanion extends UpdateCompanion<CashMovement> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String?> shiftId;
  final Value<String> userId;
  final Value<String?> orderId;
  final Value<String> type;
  final Value<int> amount;
  final Value<String> reason;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CashMovementsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.userId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashMovementsCompanion.insert({
    required String id,
    required String storeId,
    this.shiftId = const Value.absent(),
    required String userId,
    this.orderId = const Value.absent(),
    required String type,
    required int amount,
    required String reason,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       userId = Value(userId),
       type = Value(type),
       amount = Value(amount),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<CashMovement> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? shiftId,
    Expression<String>? userId,
    Expression<String>? orderId,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<String>? reason,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (shiftId != null) 'shift_id': shiftId,
      if (userId != null) 'user_id': userId,
      if (orderId != null) 'order_id': orderId,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String?>? shiftId,
    Value<String>? userId,
    Value<String?>? orderId,
    Value<String>? type,
    Value<int>? amount,
    Value<String>? reason,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CashMovementsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      shiftId: shiftId ?? this.shiftId,
      userId: userId ?? this.userId,
      orderId: orderId ?? this.orderId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('shiftId: $shiftId, ')
          ..write('userId: $userId, ')
          ..write('orderId: $orderId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReservationsTable extends Reservations
    with TableInfo<$ReservationsTable, Reservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reservedAtMeta = const VerificationMeta(
    'reservedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reservedAt = GeneratedColumn<DateTime>(
    'reserved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partySizeMeta = const VerificationMeta(
    'partySize',
  );
  @override
  late final GeneratedColumn<int> partySize = GeneratedColumn<int>(
    'party_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tableNumberMeta = const VerificationMeta(
    'tableNumber',
  );
  @override
  late final GeneratedColumn<String> tableNumber = GeneratedColumn<String>(
    'table_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dpAmountMeta = const VerificationMeta(
    'dpAmount',
  );
  @override
  late final GeneratedColumn<int> dpAmount = GeneratedColumn<int>(
    'dp_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dpPaymentMethodMeta = const VerificationMeta(
    'dpPaymentMethod',
  );
  @override
  late final GeneratedColumn<String> dpPaymentMethod = GeneratedColumn<String>(
    'dp_payment_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dpShiftIdMeta = const VerificationMeta(
    'dpShiftId',
  );
  @override
  late final GeneratedColumn<String> dpShiftId = GeneratedColumn<String>(
    'dp_shift_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    customerName,
    phone,
    reservedAt,
    partySize,
    tableNumber,
    notes,
    dpAmount,
    dpPaymentMethod,
    dpShiftId,
    status,
    orderId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reservations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('reserved_at')) {
      context.handle(
        _reservedAtMeta,
        reservedAt.isAcceptableOrUnknown(data['reserved_at']!, _reservedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reservedAtMeta);
    }
    if (data.containsKey('party_size')) {
      context.handle(
        _partySizeMeta,
        partySize.isAcceptableOrUnknown(data['party_size']!, _partySizeMeta),
      );
    } else if (isInserting) {
      context.missing(_partySizeMeta);
    }
    if (data.containsKey('table_number')) {
      context.handle(
        _tableNumberMeta,
        tableNumber.isAcceptableOrUnknown(
          data['table_number']!,
          _tableNumberMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('dp_amount')) {
      context.handle(
        _dpAmountMeta,
        dpAmount.isAcceptableOrUnknown(data['dp_amount']!, _dpAmountMeta),
      );
    }
    if (data.containsKey('dp_payment_method')) {
      context.handle(
        _dpPaymentMethodMeta,
        dpPaymentMethod.isAcceptableOrUnknown(
          data['dp_payment_method']!,
          _dpPaymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('dp_shift_id')) {
      context.handle(
        _dpShiftIdMeta,
        dpShiftId.isAcceptableOrUnknown(data['dp_shift_id']!, _dpShiftIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reservation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      reservedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reserved_at'],
      )!,
      partySize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}party_size'],
      )!,
      tableNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_number'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      dpAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dp_amount'],
      )!,
      dpPaymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dp_payment_method'],
      ),
      dpShiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dp_shift_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReservationsTable createAlias(String alias) {
    return $ReservationsTable(attachedDatabase, alias);
  }
}

class Reservation extends DataClass implements Insertable<Reservation> {
  final String id;
  final String storeId;
  final String customerName;
  final String phone;
  final DateTime reservedAt;
  final int partySize;
  final String? tableNumber;
  final String? notes;
  final int dpAmount;
  final String? dpPaymentMethod;
  final String? dpShiftId;
  final String status;
  final String? orderId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Reservation({
    required this.id,
    required this.storeId,
    required this.customerName,
    required this.phone,
    required this.reservedAt,
    required this.partySize,
    this.tableNumber,
    this.notes,
    required this.dpAmount,
    this.dpPaymentMethod,
    this.dpShiftId,
    required this.status,
    this.orderId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['customer_name'] = Variable<String>(customerName);
    map['phone'] = Variable<String>(phone);
    map['reserved_at'] = Variable<DateTime>(reservedAt);
    map['party_size'] = Variable<int>(partySize);
    if (!nullToAbsent || tableNumber != null) {
      map['table_number'] = Variable<String>(tableNumber);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['dp_amount'] = Variable<int>(dpAmount);
    if (!nullToAbsent || dpPaymentMethod != null) {
      map['dp_payment_method'] = Variable<String>(dpPaymentMethod);
    }
    if (!nullToAbsent || dpShiftId != null) {
      map['dp_shift_id'] = Variable<String>(dpShiftId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<String>(orderId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReservationsCompanion toCompanion(bool nullToAbsent) {
    return ReservationsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      customerName: Value(customerName),
      phone: Value(phone),
      reservedAt: Value(reservedAt),
      partySize: Value(partySize),
      tableNumber: tableNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(tableNumber),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      dpAmount: Value(dpAmount),
      dpPaymentMethod: dpPaymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(dpPaymentMethod),
      dpShiftId: dpShiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(dpShiftId),
      status: Value(status),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Reservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reservation(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      customerName: serializer.fromJson<String>(json['customerName']),
      phone: serializer.fromJson<String>(json['phone']),
      reservedAt: serializer.fromJson<DateTime>(json['reservedAt']),
      partySize: serializer.fromJson<int>(json['partySize']),
      tableNumber: serializer.fromJson<String?>(json['tableNumber']),
      notes: serializer.fromJson<String?>(json['notes']),
      dpAmount: serializer.fromJson<int>(json['dpAmount']),
      dpPaymentMethod: serializer.fromJson<String?>(json['dpPaymentMethod']),
      dpShiftId: serializer.fromJson<String?>(json['dpShiftId']),
      status: serializer.fromJson<String>(json['status']),
      orderId: serializer.fromJson<String?>(json['orderId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'customerName': serializer.toJson<String>(customerName),
      'phone': serializer.toJson<String>(phone),
      'reservedAt': serializer.toJson<DateTime>(reservedAt),
      'partySize': serializer.toJson<int>(partySize),
      'tableNumber': serializer.toJson<String?>(tableNumber),
      'notes': serializer.toJson<String?>(notes),
      'dpAmount': serializer.toJson<int>(dpAmount),
      'dpPaymentMethod': serializer.toJson<String?>(dpPaymentMethod),
      'dpShiftId': serializer.toJson<String?>(dpShiftId),
      'status': serializer.toJson<String>(status),
      'orderId': serializer.toJson<String?>(orderId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Reservation copyWith({
    String? id,
    String? storeId,
    String? customerName,
    String? phone,
    DateTime? reservedAt,
    int? partySize,
    Value<String?> tableNumber = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? dpAmount,
    Value<String?> dpPaymentMethod = const Value.absent(),
    Value<String?> dpShiftId = const Value.absent(),
    String? status,
    Value<String?> orderId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Reservation(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    customerName: customerName ?? this.customerName,
    phone: phone ?? this.phone,
    reservedAt: reservedAt ?? this.reservedAt,
    partySize: partySize ?? this.partySize,
    tableNumber: tableNumber.present ? tableNumber.value : this.tableNumber,
    notes: notes.present ? notes.value : this.notes,
    dpAmount: dpAmount ?? this.dpAmount,
    dpPaymentMethod: dpPaymentMethod.present
        ? dpPaymentMethod.value
        : this.dpPaymentMethod,
    dpShiftId: dpShiftId.present ? dpShiftId.value : this.dpShiftId,
    status: status ?? this.status,
    orderId: orderId.present ? orderId.value : this.orderId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Reservation copyWithCompanion(ReservationsCompanion data) {
    return Reservation(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      phone: data.phone.present ? data.phone.value : this.phone,
      reservedAt: data.reservedAt.present
          ? data.reservedAt.value
          : this.reservedAt,
      partySize: data.partySize.present ? data.partySize.value : this.partySize,
      tableNumber: data.tableNumber.present
          ? data.tableNumber.value
          : this.tableNumber,
      notes: data.notes.present ? data.notes.value : this.notes,
      dpAmount: data.dpAmount.present ? data.dpAmount.value : this.dpAmount,
      dpPaymentMethod: data.dpPaymentMethod.present
          ? data.dpPaymentMethod.value
          : this.dpPaymentMethod,
      dpShiftId: data.dpShiftId.present ? data.dpShiftId.value : this.dpShiftId,
      status: data.status.present ? data.status.value : this.status,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reservation(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('customerName: $customerName, ')
          ..write('phone: $phone, ')
          ..write('reservedAt: $reservedAt, ')
          ..write('partySize: $partySize, ')
          ..write('tableNumber: $tableNumber, ')
          ..write('notes: $notes, ')
          ..write('dpAmount: $dpAmount, ')
          ..write('dpPaymentMethod: $dpPaymentMethod, ')
          ..write('dpShiftId: $dpShiftId, ')
          ..write('status: $status, ')
          ..write('orderId: $orderId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    customerName,
    phone,
    reservedAt,
    partySize,
    tableNumber,
    notes,
    dpAmount,
    dpPaymentMethod,
    dpShiftId,
    status,
    orderId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reservation &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.customerName == this.customerName &&
          other.phone == this.phone &&
          other.reservedAt == this.reservedAt &&
          other.partySize == this.partySize &&
          other.tableNumber == this.tableNumber &&
          other.notes == this.notes &&
          other.dpAmount == this.dpAmount &&
          other.dpPaymentMethod == this.dpPaymentMethod &&
          other.dpShiftId == this.dpShiftId &&
          other.status == this.status &&
          other.orderId == this.orderId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ReservationsCompanion extends UpdateCompanion<Reservation> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> customerName;
  final Value<String> phone;
  final Value<DateTime> reservedAt;
  final Value<int> partySize;
  final Value<String?> tableNumber;
  final Value<String?> notes;
  final Value<int> dpAmount;
  final Value<String?> dpPaymentMethod;
  final Value<String?> dpShiftId;
  final Value<String> status;
  final Value<String?> orderId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReservationsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.phone = const Value.absent(),
    this.reservedAt = const Value.absent(),
    this.partySize = const Value.absent(),
    this.tableNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.dpAmount = const Value.absent(),
    this.dpPaymentMethod = const Value.absent(),
    this.dpShiftId = const Value.absent(),
    this.status = const Value.absent(),
    this.orderId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReservationsCompanion.insert({
    required String id,
    required String storeId,
    required String customerName,
    required String phone,
    required DateTime reservedAt,
    required int partySize,
    this.tableNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.dpAmount = const Value.absent(),
    this.dpPaymentMethod = const Value.absent(),
    this.dpShiftId = const Value.absent(),
    this.status = const Value.absent(),
    this.orderId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       customerName = Value(customerName),
       phone = Value(phone),
       reservedAt = Value(reservedAt),
       partySize = Value(partySize),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Reservation> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? customerName,
    Expression<String>? phone,
    Expression<DateTime>? reservedAt,
    Expression<int>? partySize,
    Expression<String>? tableNumber,
    Expression<String>? notes,
    Expression<int>? dpAmount,
    Expression<String>? dpPaymentMethod,
    Expression<String>? dpShiftId,
    Expression<String>? status,
    Expression<String>? orderId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (customerName != null) 'customer_name': customerName,
      if (phone != null) 'phone': phone,
      if (reservedAt != null) 'reserved_at': reservedAt,
      if (partySize != null) 'party_size': partySize,
      if (tableNumber != null) 'table_number': tableNumber,
      if (notes != null) 'notes': notes,
      if (dpAmount != null) 'dp_amount': dpAmount,
      if (dpPaymentMethod != null) 'dp_payment_method': dpPaymentMethod,
      if (dpShiftId != null) 'dp_shift_id': dpShiftId,
      if (status != null) 'status': status,
      if (orderId != null) 'order_id': orderId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? customerName,
    Value<String>? phone,
    Value<DateTime>? reservedAt,
    Value<int>? partySize,
    Value<String?>? tableNumber,
    Value<String?>? notes,
    Value<int>? dpAmount,
    Value<String?>? dpPaymentMethod,
    Value<String?>? dpShiftId,
    Value<String>? status,
    Value<String?>? orderId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReservationsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      reservedAt: reservedAt ?? this.reservedAt,
      partySize: partySize ?? this.partySize,
      tableNumber: tableNumber ?? this.tableNumber,
      notes: notes ?? this.notes,
      dpAmount: dpAmount ?? this.dpAmount,
      dpPaymentMethod: dpPaymentMethod ?? this.dpPaymentMethod,
      dpShiftId: dpShiftId ?? this.dpShiftId,
      status: status ?? this.status,
      orderId: orderId ?? this.orderId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (reservedAt.present) {
      map['reserved_at'] = Variable<DateTime>(reservedAt.value);
    }
    if (partySize.present) {
      map['party_size'] = Variable<int>(partySize.value);
    }
    if (tableNumber.present) {
      map['table_number'] = Variable<String>(tableNumber.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (dpAmount.present) {
      map['dp_amount'] = Variable<int>(dpAmount.value);
    }
    if (dpPaymentMethod.present) {
      map['dp_payment_method'] = Variable<String>(dpPaymentMethod.value);
    }
    if (dpShiftId.present) {
      map['dp_shift_id'] = Variable<String>(dpShiftId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservationsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('customerName: $customerName, ')
          ..write('phone: $phone, ')
          ..write('reservedAt: $reservedAt, ')
          ..write('partySize: $partySize, ')
          ..write('tableNumber: $tableNumber, ')
          ..write('notes: $notes, ')
          ..write('dpAmount: $dpAmount, ')
          ..write('dpPaymentMethod: $dpPaymentMethod, ')
          ..write('dpShiftId: $dpShiftId, ')
          ..write('status: $status, ')
          ..write('orderId: $orderId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrdersTable extends Orders with TableInfo<$OrdersTable, Order> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashierIdMeta = const VerificationMeta(
    'cashierId',
  );
  @override
  late final GeneratedColumn<String> cashierId = GeneratedColumn<String>(
    'cashier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reservationIdMeta = const VerificationMeta(
    'reservationId',
  );
  @override
  late final GeneratedColumn<String> reservationId = GeneratedColumn<String>(
    'reservation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptNumberMeta = const VerificationMeta(
    'receiptNumber',
  );
  @override
  late final GeneratedColumn<String> receiptNumber = GeneratedColumn<String>(
    'receipt_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _orderTypeMeta = const VerificationMeta(
    'orderType',
  );
  @override
  late final GeneratedColumn<String> orderType = GeneratedColumn<String>(
    'order_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tableNumberMeta = const VerificationMeta(
    'tableNumber',
  );
  @override
  late final GeneratedColumn<String> tableNumber = GeneratedColumn<String>(
    'table_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSavedOpenBillMeta = const VerificationMeta(
    'isSavedOpenBill',
  );
  @override
  late final GeneratedColumn<bool> isSavedOpenBill = GeneratedColumn<bool>(
    'is_saved_open_bill',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_saved_open_bill" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kitchenPrintedAtMeta = const VerificationMeta(
    'kitchenPrintedAt',
  );
  @override
  late final GeneratedColumn<DateTime> kitchenPrintedAt =
      GeneratedColumn<DateTime>(
        'kitchen_printed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountTypeMeta = const VerificationMeta(
    'discountType',
  );
  @override
  late final GeneratedColumn<String> discountType = GeneratedColumn<String>(
    'discount_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discountValueMeta = const VerificationMeta(
    'discountValue',
  );
  @override
  late final GeneratedColumn<int> discountValue = GeneratedColumn<int>(
    'discount_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountAmountMeta = const VerificationMeta(
    'discountAmount',
  );
  @override
  late final GeneratedColumn<int> discountAmount = GeneratedColumn<int>(
    'discount_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dpDeductionMeta = const VerificationMeta(
    'dpDeduction',
  );
  @override
  late final GeneratedColumn<int> dpDeduction = GeneratedColumn<int>(
    'dp_deduction',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serviceAmountMeta = const VerificationMeta(
    'serviceAmount',
  );
  @override
  late final GeneratedColumn<int> serviceAmount = GeneratedColumn<int>(
    'service_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _taxAmountMeta = const VerificationMeta(
    'taxAmount',
  );
  @override
  late final GeneratedColumn<int> taxAmount = GeneratedColumn<int>(
    'tax_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _taxInclusiveMeta = const VerificationMeta(
    'taxInclusive',
  );
  @override
  late final GeneratedColumn<bool> taxInclusive = GeneratedColumn<bool>(
    'tax_inclusive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tax_inclusive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _roundingAmountMeta = const VerificationMeta(
    'roundingAmount',
  );
  @override
  late final GeneratedColumn<int> roundingAmount = GeneratedColumn<int>(
    'rounding_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<int> totalAmount = GeneratedColumn<int>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _paidAmountMeta = const VerificationMeta(
    'paidAmount',
  );
  @override
  late final GeneratedColumn<int> paidAmount = GeneratedColumn<int>(
    'paid_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCostAmountMeta = const VerificationMeta(
    'totalCostAmount',
  );
  @override
  late final GeneratedColumn<int> totalCostAmount = GeneratedColumn<int>(
    'total_cost_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta(
    'cancelledAt',
  );
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    shiftId,
    cashierId,
    deviceId,
    reservationId,
    receiptNumber,
    status,
    orderType,
    tableNumber,
    customerName,
    notes,
    isSavedOpenBill,
    kitchenPrintedAt,
    subtotal,
    discountType,
    discountValue,
    discountAmount,
    dpDeduction,
    serviceAmount,
    taxAmount,
    taxInclusive,
    roundingAmount,
    totalAmount,
    paidAmount,
    totalCostAmount,
    completedAt,
    cancelledAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Order> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    }
    if (data.containsKey('cashier_id')) {
      context.handle(
        _cashierIdMeta,
        cashierId.isAcceptableOrUnknown(data['cashier_id']!, _cashierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cashierIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('reservation_id')) {
      context.handle(
        _reservationIdMeta,
        reservationId.isAcceptableOrUnknown(
          data['reservation_id']!,
          _reservationIdMeta,
        ),
      );
    }
    if (data.containsKey('receipt_number')) {
      context.handle(
        _receiptNumberMeta,
        receiptNumber.isAcceptableOrUnknown(
          data['receipt_number']!,
          _receiptNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_receiptNumberMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('order_type')) {
      context.handle(
        _orderTypeMeta,
        orderType.isAcceptableOrUnknown(data['order_type']!, _orderTypeMeta),
      );
    }
    if (data.containsKey('table_number')) {
      context.handle(
        _tableNumberMeta,
        tableNumber.isAcceptableOrUnknown(
          data['table_number']!,
          _tableNumberMeta,
        ),
      );
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_saved_open_bill')) {
      context.handle(
        _isSavedOpenBillMeta,
        isSavedOpenBill.isAcceptableOrUnknown(
          data['is_saved_open_bill']!,
          _isSavedOpenBillMeta,
        ),
      );
    }
    if (data.containsKey('kitchen_printed_at')) {
      context.handle(
        _kitchenPrintedAtMeta,
        kitchenPrintedAt.isAcceptableOrUnknown(
          data['kitchen_printed_at']!,
          _kitchenPrintedAtMeta,
        ),
      );
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    }
    if (data.containsKey('discount_type')) {
      context.handle(
        _discountTypeMeta,
        discountType.isAcceptableOrUnknown(
          data['discount_type']!,
          _discountTypeMeta,
        ),
      );
    }
    if (data.containsKey('discount_value')) {
      context.handle(
        _discountValueMeta,
        discountValue.isAcceptableOrUnknown(
          data['discount_value']!,
          _discountValueMeta,
        ),
      );
    }
    if (data.containsKey('discount_amount')) {
      context.handle(
        _discountAmountMeta,
        discountAmount.isAcceptableOrUnknown(
          data['discount_amount']!,
          _discountAmountMeta,
        ),
      );
    }
    if (data.containsKey('dp_deduction')) {
      context.handle(
        _dpDeductionMeta,
        dpDeduction.isAcceptableOrUnknown(
          data['dp_deduction']!,
          _dpDeductionMeta,
        ),
      );
    }
    if (data.containsKey('service_amount')) {
      context.handle(
        _serviceAmountMeta,
        serviceAmount.isAcceptableOrUnknown(
          data['service_amount']!,
          _serviceAmountMeta,
        ),
      );
    }
    if (data.containsKey('tax_amount')) {
      context.handle(
        _taxAmountMeta,
        taxAmount.isAcceptableOrUnknown(data['tax_amount']!, _taxAmountMeta),
      );
    }
    if (data.containsKey('tax_inclusive')) {
      context.handle(
        _taxInclusiveMeta,
        taxInclusive.isAcceptableOrUnknown(
          data['tax_inclusive']!,
          _taxInclusiveMeta,
        ),
      );
    }
    if (data.containsKey('rounding_amount')) {
      context.handle(
        _roundingAmountMeta,
        roundingAmount.isAcceptableOrUnknown(
          data['rounding_amount']!,
          _roundingAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    }
    if (data.containsKey('paid_amount')) {
      context.handle(
        _paidAmountMeta,
        paidAmount.isAcceptableOrUnknown(data['paid_amount']!, _paidAmountMeta),
      );
    }
    if (data.containsKey('total_cost_amount')) {
      context.handle(
        _totalCostAmountMeta,
        totalCostAmount.isAcceptableOrUnknown(
          data['total_cost_amount']!,
          _totalCostAmountMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
        _cancelledAtMeta,
        cancelledAt.isAcceptableOrUnknown(
          data['cancelled_at']!,
          _cancelledAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Order map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Order(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      ),
      cashierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cashier_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      reservationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reservation_id'],
      ),
      receiptNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_number'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      orderType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_type'],
      ),
      tableNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_number'],
      ),
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isSavedOpenBill: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_saved_open_bill'],
      )!,
      kitchenPrintedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}kitchen_printed_at'],
      ),
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
      discountType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discount_type'],
      ),
      discountValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_value'],
      )!,
      discountAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_amount'],
      )!,
      dpDeduction: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dp_deduction'],
      )!,
      serviceAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_amount'],
      )!,
      taxAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_amount'],
      )!,
      taxInclusive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tax_inclusive'],
      )!,
      roundingAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rounding_amount'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_amount'],
      )!,
      paidAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_amount'],
      )!,
      totalCostAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cost_amount'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      cancelledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cancelled_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OrdersTable createAlias(String alias) {
    return $OrdersTable(attachedDatabase, alias);
  }
}

class Order extends DataClass implements Insertable<Order> {
  final String id;
  final String storeId;
  final String? shiftId;
  final String cashierId;
  final String? deviceId;
  final String? reservationId;
  final String receiptNumber;
  final String status;
  final String? orderType;
  final String? tableNumber;
  final String? customerName;
  final String? notes;
  final bool isSavedOpenBill;
  final DateTime? kitchenPrintedAt;
  final int subtotal;
  final String? discountType;
  final int discountValue;
  final int discountAmount;
  final int dpDeduction;
  final int serviceAmount;
  final int taxAmount;
  final bool taxInclusive;
  final int roundingAmount;
  final int totalAmount;
  final int paidAmount;
  final int? totalCostAmount;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Order({
    required this.id,
    required this.storeId,
    this.shiftId,
    required this.cashierId,
    this.deviceId,
    this.reservationId,
    required this.receiptNumber,
    required this.status,
    this.orderType,
    this.tableNumber,
    this.customerName,
    this.notes,
    required this.isSavedOpenBill,
    this.kitchenPrintedAt,
    required this.subtotal,
    this.discountType,
    required this.discountValue,
    required this.discountAmount,
    required this.dpDeduction,
    required this.serviceAmount,
    required this.taxAmount,
    required this.taxInclusive,
    required this.roundingAmount,
    required this.totalAmount,
    required this.paidAmount,
    this.totalCostAmount,
    this.completedAt,
    this.cancelledAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    if (!nullToAbsent || shiftId != null) {
      map['shift_id'] = Variable<String>(shiftId);
    }
    map['cashier_id'] = Variable<String>(cashierId);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || reservationId != null) {
      map['reservation_id'] = Variable<String>(reservationId);
    }
    map['receipt_number'] = Variable<String>(receiptNumber);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || orderType != null) {
      map['order_type'] = Variable<String>(orderType);
    }
    if (!nullToAbsent || tableNumber != null) {
      map['table_number'] = Variable<String>(tableNumber);
    }
    if (!nullToAbsent || customerName != null) {
      map['customer_name'] = Variable<String>(customerName);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_saved_open_bill'] = Variable<bool>(isSavedOpenBill);
    if (!nullToAbsent || kitchenPrintedAt != null) {
      map['kitchen_printed_at'] = Variable<DateTime>(kitchenPrintedAt);
    }
    map['subtotal'] = Variable<int>(subtotal);
    if (!nullToAbsent || discountType != null) {
      map['discount_type'] = Variable<String>(discountType);
    }
    map['discount_value'] = Variable<int>(discountValue);
    map['discount_amount'] = Variable<int>(discountAmount);
    map['dp_deduction'] = Variable<int>(dpDeduction);
    map['service_amount'] = Variable<int>(serviceAmount);
    map['tax_amount'] = Variable<int>(taxAmount);
    map['tax_inclusive'] = Variable<bool>(taxInclusive);
    map['rounding_amount'] = Variable<int>(roundingAmount);
    map['total_amount'] = Variable<int>(totalAmount);
    map['paid_amount'] = Variable<int>(paidAmount);
    if (!nullToAbsent || totalCostAmount != null) {
      map['total_cost_amount'] = Variable<int>(totalCostAmount);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OrdersCompanion toCompanion(bool nullToAbsent) {
    return OrdersCompanion(
      id: Value(id),
      storeId: Value(storeId),
      shiftId: shiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftId),
      cashierId: Value(cashierId),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      reservationId: reservationId == null && nullToAbsent
          ? const Value.absent()
          : Value(reservationId),
      receiptNumber: Value(receiptNumber),
      status: Value(status),
      orderType: orderType == null && nullToAbsent
          ? const Value.absent()
          : Value(orderType),
      tableNumber: tableNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(tableNumber),
      customerName: customerName == null && nullToAbsent
          ? const Value.absent()
          : Value(customerName),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isSavedOpenBill: Value(isSavedOpenBill),
      kitchenPrintedAt: kitchenPrintedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(kitchenPrintedAt),
      subtotal: Value(subtotal),
      discountType: discountType == null && nullToAbsent
          ? const Value.absent()
          : Value(discountType),
      discountValue: Value(discountValue),
      discountAmount: Value(discountAmount),
      dpDeduction: Value(dpDeduction),
      serviceAmount: Value(serviceAmount),
      taxAmount: Value(taxAmount),
      taxInclusive: Value(taxInclusive),
      roundingAmount: Value(roundingAmount),
      totalAmount: Value(totalAmount),
      paidAmount: Value(paidAmount),
      totalCostAmount: totalCostAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCostAmount),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Order.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Order(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      shiftId: serializer.fromJson<String?>(json['shiftId']),
      cashierId: serializer.fromJson<String>(json['cashierId']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      reservationId: serializer.fromJson<String?>(json['reservationId']),
      receiptNumber: serializer.fromJson<String>(json['receiptNumber']),
      status: serializer.fromJson<String>(json['status']),
      orderType: serializer.fromJson<String?>(json['orderType']),
      tableNumber: serializer.fromJson<String?>(json['tableNumber']),
      customerName: serializer.fromJson<String?>(json['customerName']),
      notes: serializer.fromJson<String?>(json['notes']),
      isSavedOpenBill: serializer.fromJson<bool>(json['isSavedOpenBill']),
      kitchenPrintedAt: serializer.fromJson<DateTime?>(
        json['kitchenPrintedAt'],
      ),
      subtotal: serializer.fromJson<int>(json['subtotal']),
      discountType: serializer.fromJson<String?>(json['discountType']),
      discountValue: serializer.fromJson<int>(json['discountValue']),
      discountAmount: serializer.fromJson<int>(json['discountAmount']),
      dpDeduction: serializer.fromJson<int>(json['dpDeduction']),
      serviceAmount: serializer.fromJson<int>(json['serviceAmount']),
      taxAmount: serializer.fromJson<int>(json['taxAmount']),
      taxInclusive: serializer.fromJson<bool>(json['taxInclusive']),
      roundingAmount: serializer.fromJson<int>(json['roundingAmount']),
      totalAmount: serializer.fromJson<int>(json['totalAmount']),
      paidAmount: serializer.fromJson<int>(json['paidAmount']),
      totalCostAmount: serializer.fromJson<int?>(json['totalCostAmount']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'shiftId': serializer.toJson<String?>(shiftId),
      'cashierId': serializer.toJson<String>(cashierId),
      'deviceId': serializer.toJson<String?>(deviceId),
      'reservationId': serializer.toJson<String?>(reservationId),
      'receiptNumber': serializer.toJson<String>(receiptNumber),
      'status': serializer.toJson<String>(status),
      'orderType': serializer.toJson<String?>(orderType),
      'tableNumber': serializer.toJson<String?>(tableNumber),
      'customerName': serializer.toJson<String?>(customerName),
      'notes': serializer.toJson<String?>(notes),
      'isSavedOpenBill': serializer.toJson<bool>(isSavedOpenBill),
      'kitchenPrintedAt': serializer.toJson<DateTime?>(kitchenPrintedAt),
      'subtotal': serializer.toJson<int>(subtotal),
      'discountType': serializer.toJson<String?>(discountType),
      'discountValue': serializer.toJson<int>(discountValue),
      'discountAmount': serializer.toJson<int>(discountAmount),
      'dpDeduction': serializer.toJson<int>(dpDeduction),
      'serviceAmount': serializer.toJson<int>(serviceAmount),
      'taxAmount': serializer.toJson<int>(taxAmount),
      'taxInclusive': serializer.toJson<bool>(taxInclusive),
      'roundingAmount': serializer.toJson<int>(roundingAmount),
      'totalAmount': serializer.toJson<int>(totalAmount),
      'paidAmount': serializer.toJson<int>(paidAmount),
      'totalCostAmount': serializer.toJson<int?>(totalCostAmount),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Order copyWith({
    String? id,
    String? storeId,
    Value<String?> shiftId = const Value.absent(),
    String? cashierId,
    Value<String?> deviceId = const Value.absent(),
    Value<String?> reservationId = const Value.absent(),
    String? receiptNumber,
    String? status,
    Value<String?> orderType = const Value.absent(),
    Value<String?> tableNumber = const Value.absent(),
    Value<String?> customerName = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isSavedOpenBill,
    Value<DateTime?> kitchenPrintedAt = const Value.absent(),
    int? subtotal,
    Value<String?> discountType = const Value.absent(),
    int? discountValue,
    int? discountAmount,
    int? dpDeduction,
    int? serviceAmount,
    int? taxAmount,
    bool? taxInclusive,
    int? roundingAmount,
    int? totalAmount,
    int? paidAmount,
    Value<int?> totalCostAmount = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> cancelledAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Order(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    shiftId: shiftId.present ? shiftId.value : this.shiftId,
    cashierId: cashierId ?? this.cashierId,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    reservationId: reservationId.present
        ? reservationId.value
        : this.reservationId,
    receiptNumber: receiptNumber ?? this.receiptNumber,
    status: status ?? this.status,
    orderType: orderType.present ? orderType.value : this.orderType,
    tableNumber: tableNumber.present ? tableNumber.value : this.tableNumber,
    customerName: customerName.present ? customerName.value : this.customerName,
    notes: notes.present ? notes.value : this.notes,
    isSavedOpenBill: isSavedOpenBill ?? this.isSavedOpenBill,
    kitchenPrintedAt: kitchenPrintedAt.present
        ? kitchenPrintedAt.value
        : this.kitchenPrintedAt,
    subtotal: subtotal ?? this.subtotal,
    discountType: discountType.present ? discountType.value : this.discountType,
    discountValue: discountValue ?? this.discountValue,
    discountAmount: discountAmount ?? this.discountAmount,
    dpDeduction: dpDeduction ?? this.dpDeduction,
    serviceAmount: serviceAmount ?? this.serviceAmount,
    taxAmount: taxAmount ?? this.taxAmount,
    taxInclusive: taxInclusive ?? this.taxInclusive,
    roundingAmount: roundingAmount ?? this.roundingAmount,
    totalAmount: totalAmount ?? this.totalAmount,
    paidAmount: paidAmount ?? this.paidAmount,
    totalCostAmount: totalCostAmount.present
        ? totalCostAmount.value
        : this.totalCostAmount,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Order copyWithCompanion(OrdersCompanion data) {
    return Order(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      cashierId: data.cashierId.present ? data.cashierId.value : this.cashierId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      reservationId: data.reservationId.present
          ? data.reservationId.value
          : this.reservationId,
      receiptNumber: data.receiptNumber.present
          ? data.receiptNumber.value
          : this.receiptNumber,
      status: data.status.present ? data.status.value : this.status,
      orderType: data.orderType.present ? data.orderType.value : this.orderType,
      tableNumber: data.tableNumber.present
          ? data.tableNumber.value
          : this.tableNumber,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      notes: data.notes.present ? data.notes.value : this.notes,
      isSavedOpenBill: data.isSavedOpenBill.present
          ? data.isSavedOpenBill.value
          : this.isSavedOpenBill,
      kitchenPrintedAt: data.kitchenPrintedAt.present
          ? data.kitchenPrintedAt.value
          : this.kitchenPrintedAt,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      discountType: data.discountType.present
          ? data.discountType.value
          : this.discountType,
      discountValue: data.discountValue.present
          ? data.discountValue.value
          : this.discountValue,
      discountAmount: data.discountAmount.present
          ? data.discountAmount.value
          : this.discountAmount,
      dpDeduction: data.dpDeduction.present
          ? data.dpDeduction.value
          : this.dpDeduction,
      serviceAmount: data.serviceAmount.present
          ? data.serviceAmount.value
          : this.serviceAmount,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      taxInclusive: data.taxInclusive.present
          ? data.taxInclusive.value
          : this.taxInclusive,
      roundingAmount: data.roundingAmount.present
          ? data.roundingAmount.value
          : this.roundingAmount,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      paidAmount: data.paidAmount.present
          ? data.paidAmount.value
          : this.paidAmount,
      totalCostAmount: data.totalCostAmount.present
          ? data.totalCostAmount.value
          : this.totalCostAmount,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      cancelledAt: data.cancelledAt.present
          ? data.cancelledAt.value
          : this.cancelledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Order(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('shiftId: $shiftId, ')
          ..write('cashierId: $cashierId, ')
          ..write('deviceId: $deviceId, ')
          ..write('reservationId: $reservationId, ')
          ..write('receiptNumber: $receiptNumber, ')
          ..write('status: $status, ')
          ..write('orderType: $orderType, ')
          ..write('tableNumber: $tableNumber, ')
          ..write('customerName: $customerName, ')
          ..write('notes: $notes, ')
          ..write('isSavedOpenBill: $isSavedOpenBill, ')
          ..write('kitchenPrintedAt: $kitchenPrintedAt, ')
          ..write('subtotal: $subtotal, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('discountAmount: $discountAmount, ')
          ..write('dpDeduction: $dpDeduction, ')
          ..write('serviceAmount: $serviceAmount, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('taxInclusive: $taxInclusive, ')
          ..write('roundingAmount: $roundingAmount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('totalCostAmount: $totalCostAmount, ')
          ..write('completedAt: $completedAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    storeId,
    shiftId,
    cashierId,
    deviceId,
    reservationId,
    receiptNumber,
    status,
    orderType,
    tableNumber,
    customerName,
    notes,
    isSavedOpenBill,
    kitchenPrintedAt,
    subtotal,
    discountType,
    discountValue,
    discountAmount,
    dpDeduction,
    serviceAmount,
    taxAmount,
    taxInclusive,
    roundingAmount,
    totalAmount,
    paidAmount,
    totalCostAmount,
    completedAt,
    cancelledAt,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Order &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.shiftId == this.shiftId &&
          other.cashierId == this.cashierId &&
          other.deviceId == this.deviceId &&
          other.reservationId == this.reservationId &&
          other.receiptNumber == this.receiptNumber &&
          other.status == this.status &&
          other.orderType == this.orderType &&
          other.tableNumber == this.tableNumber &&
          other.customerName == this.customerName &&
          other.notes == this.notes &&
          other.isSavedOpenBill == this.isSavedOpenBill &&
          other.kitchenPrintedAt == this.kitchenPrintedAt &&
          other.subtotal == this.subtotal &&
          other.discountType == this.discountType &&
          other.discountValue == this.discountValue &&
          other.discountAmount == this.discountAmount &&
          other.dpDeduction == this.dpDeduction &&
          other.serviceAmount == this.serviceAmount &&
          other.taxAmount == this.taxAmount &&
          other.taxInclusive == this.taxInclusive &&
          other.roundingAmount == this.roundingAmount &&
          other.totalAmount == this.totalAmount &&
          other.paidAmount == this.paidAmount &&
          other.totalCostAmount == this.totalCostAmount &&
          other.completedAt == this.completedAt &&
          other.cancelledAt == this.cancelledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OrdersCompanion extends UpdateCompanion<Order> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String?> shiftId;
  final Value<String> cashierId;
  final Value<String?> deviceId;
  final Value<String?> reservationId;
  final Value<String> receiptNumber;
  final Value<String> status;
  final Value<String?> orderType;
  final Value<String?> tableNumber;
  final Value<String?> customerName;
  final Value<String?> notes;
  final Value<bool> isSavedOpenBill;
  final Value<DateTime?> kitchenPrintedAt;
  final Value<int> subtotal;
  final Value<String?> discountType;
  final Value<int> discountValue;
  final Value<int> discountAmount;
  final Value<int> dpDeduction;
  final Value<int> serviceAmount;
  final Value<int> taxAmount;
  final Value<bool> taxInclusive;
  final Value<int> roundingAmount;
  final Value<int> totalAmount;
  final Value<int> paidAmount;
  final Value<int?> totalCostAmount;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> cancelledAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OrdersCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.cashierId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.reservationId = const Value.absent(),
    this.receiptNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.orderType = const Value.absent(),
    this.tableNumber = const Value.absent(),
    this.customerName = const Value.absent(),
    this.notes = const Value.absent(),
    this.isSavedOpenBill = const Value.absent(),
    this.kitchenPrintedAt = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.discountAmount = const Value.absent(),
    this.dpDeduction = const Value.absent(),
    this.serviceAmount = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.taxInclusive = const Value.absent(),
    this.roundingAmount = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.totalCostAmount = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrdersCompanion.insert({
    required String id,
    required String storeId,
    this.shiftId = const Value.absent(),
    required String cashierId,
    this.deviceId = const Value.absent(),
    this.reservationId = const Value.absent(),
    required String receiptNumber,
    this.status = const Value.absent(),
    this.orderType = const Value.absent(),
    this.tableNumber = const Value.absent(),
    this.customerName = const Value.absent(),
    this.notes = const Value.absent(),
    this.isSavedOpenBill = const Value.absent(),
    this.kitchenPrintedAt = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.discountAmount = const Value.absent(),
    this.dpDeduction = const Value.absent(),
    this.serviceAmount = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.taxInclusive = const Value.absent(),
    this.roundingAmount = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.totalCostAmount = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       cashierId = Value(cashierId),
       receiptNumber = Value(receiptNumber),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Order> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? shiftId,
    Expression<String>? cashierId,
    Expression<String>? deviceId,
    Expression<String>? reservationId,
    Expression<String>? receiptNumber,
    Expression<String>? status,
    Expression<String>? orderType,
    Expression<String>? tableNumber,
    Expression<String>? customerName,
    Expression<String>? notes,
    Expression<bool>? isSavedOpenBill,
    Expression<DateTime>? kitchenPrintedAt,
    Expression<int>? subtotal,
    Expression<String>? discountType,
    Expression<int>? discountValue,
    Expression<int>? discountAmount,
    Expression<int>? dpDeduction,
    Expression<int>? serviceAmount,
    Expression<int>? taxAmount,
    Expression<bool>? taxInclusive,
    Expression<int>? roundingAmount,
    Expression<int>? totalAmount,
    Expression<int>? paidAmount,
    Expression<int>? totalCostAmount,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? cancelledAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (shiftId != null) 'shift_id': shiftId,
      if (cashierId != null) 'cashier_id': cashierId,
      if (deviceId != null) 'device_id': deviceId,
      if (reservationId != null) 'reservation_id': reservationId,
      if (receiptNumber != null) 'receipt_number': receiptNumber,
      if (status != null) 'status': status,
      if (orderType != null) 'order_type': orderType,
      if (tableNumber != null) 'table_number': tableNumber,
      if (customerName != null) 'customer_name': customerName,
      if (notes != null) 'notes': notes,
      if (isSavedOpenBill != null) 'is_saved_open_bill': isSavedOpenBill,
      if (kitchenPrintedAt != null) 'kitchen_printed_at': kitchenPrintedAt,
      if (subtotal != null) 'subtotal': subtotal,
      if (discountType != null) 'discount_type': discountType,
      if (discountValue != null) 'discount_value': discountValue,
      if (discountAmount != null) 'discount_amount': discountAmount,
      if (dpDeduction != null) 'dp_deduction': dpDeduction,
      if (serviceAmount != null) 'service_amount': serviceAmount,
      if (taxAmount != null) 'tax_amount': taxAmount,
      if (taxInclusive != null) 'tax_inclusive': taxInclusive,
      if (roundingAmount != null) 'rounding_amount': roundingAmount,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (paidAmount != null) 'paid_amount': paidAmount,
      if (totalCostAmount != null) 'total_cost_amount': totalCostAmount,
      if (completedAt != null) 'completed_at': completedAt,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrdersCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String?>? shiftId,
    Value<String>? cashierId,
    Value<String?>? deviceId,
    Value<String?>? reservationId,
    Value<String>? receiptNumber,
    Value<String>? status,
    Value<String?>? orderType,
    Value<String?>? tableNumber,
    Value<String?>? customerName,
    Value<String?>? notes,
    Value<bool>? isSavedOpenBill,
    Value<DateTime?>? kitchenPrintedAt,
    Value<int>? subtotal,
    Value<String?>? discountType,
    Value<int>? discountValue,
    Value<int>? discountAmount,
    Value<int>? dpDeduction,
    Value<int>? serviceAmount,
    Value<int>? taxAmount,
    Value<bool>? taxInclusive,
    Value<int>? roundingAmount,
    Value<int>? totalAmount,
    Value<int>? paidAmount,
    Value<int?>? totalCostAmount,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? cancelledAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OrdersCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      shiftId: shiftId ?? this.shiftId,
      cashierId: cashierId ?? this.cashierId,
      deviceId: deviceId ?? this.deviceId,
      reservationId: reservationId ?? this.reservationId,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      status: status ?? this.status,
      orderType: orderType ?? this.orderType,
      tableNumber: tableNumber ?? this.tableNumber,
      customerName: customerName ?? this.customerName,
      notes: notes ?? this.notes,
      isSavedOpenBill: isSavedOpenBill ?? this.isSavedOpenBill,
      kitchenPrintedAt: kitchenPrintedAt ?? this.kitchenPrintedAt,
      subtotal: subtotal ?? this.subtotal,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      discountAmount: discountAmount ?? this.discountAmount,
      dpDeduction: dpDeduction ?? this.dpDeduction,
      serviceAmount: serviceAmount ?? this.serviceAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      taxInclusive: taxInclusive ?? this.taxInclusive,
      roundingAmount: roundingAmount ?? this.roundingAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      totalCostAmount: totalCostAmount ?? this.totalCostAmount,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (cashierId.present) {
      map['cashier_id'] = Variable<String>(cashierId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (reservationId.present) {
      map['reservation_id'] = Variable<String>(reservationId.value);
    }
    if (receiptNumber.present) {
      map['receipt_number'] = Variable<String>(receiptNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (orderType.present) {
      map['order_type'] = Variable<String>(orderType.value);
    }
    if (tableNumber.present) {
      map['table_number'] = Variable<String>(tableNumber.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isSavedOpenBill.present) {
      map['is_saved_open_bill'] = Variable<bool>(isSavedOpenBill.value);
    }
    if (kitchenPrintedAt.present) {
      map['kitchen_printed_at'] = Variable<DateTime>(kitchenPrintedAt.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    if (discountType.present) {
      map['discount_type'] = Variable<String>(discountType.value);
    }
    if (discountValue.present) {
      map['discount_value'] = Variable<int>(discountValue.value);
    }
    if (discountAmount.present) {
      map['discount_amount'] = Variable<int>(discountAmount.value);
    }
    if (dpDeduction.present) {
      map['dp_deduction'] = Variable<int>(dpDeduction.value);
    }
    if (serviceAmount.present) {
      map['service_amount'] = Variable<int>(serviceAmount.value);
    }
    if (taxAmount.present) {
      map['tax_amount'] = Variable<int>(taxAmount.value);
    }
    if (taxInclusive.present) {
      map['tax_inclusive'] = Variable<bool>(taxInclusive.value);
    }
    if (roundingAmount.present) {
      map['rounding_amount'] = Variable<int>(roundingAmount.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<int>(totalAmount.value);
    }
    if (paidAmount.present) {
      map['paid_amount'] = Variable<int>(paidAmount.value);
    }
    if (totalCostAmount.present) {
      map['total_cost_amount'] = Variable<int>(totalCostAmount.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdersCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('shiftId: $shiftId, ')
          ..write('cashierId: $cashierId, ')
          ..write('deviceId: $deviceId, ')
          ..write('reservationId: $reservationId, ')
          ..write('receiptNumber: $receiptNumber, ')
          ..write('status: $status, ')
          ..write('orderType: $orderType, ')
          ..write('tableNumber: $tableNumber, ')
          ..write('customerName: $customerName, ')
          ..write('notes: $notes, ')
          ..write('isSavedOpenBill: $isSavedOpenBill, ')
          ..write('kitchenPrintedAt: $kitchenPrintedAt, ')
          ..write('subtotal: $subtotal, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('discountAmount: $discountAmount, ')
          ..write('dpDeduction: $dpDeduction, ')
          ..write('serviceAmount: $serviceAmount, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('taxInclusive: $taxInclusive, ')
          ..write('roundingAmount: $roundingAmount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('totalCostAmount: $totalCostAmount, ')
          ..write('completedAt: $completedAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderItemsTable extends OrderItems
    with TableInfo<$OrderItemsTable, OrderItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pcs'),
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<int> unitPrice = GeneratedColumn<int>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostPriceMeta = const VerificationMeta(
    'unitCostPrice',
  );
  @override
  late final GeneratedColumn<int> unitCostPrice = GeneratedColumn<int>(
    'unit_cost_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discountTypeMeta = const VerificationMeta(
    'discountType',
  );
  @override
  late final GeneratedColumn<String> discountType = GeneratedColumn<String>(
    'discount_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discountValueMeta = const VerificationMeta(
    'discountValue',
  );
  @override
  late final GeneratedColumn<int> discountValue = GeneratedColumn<int>(
    'discount_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountAmountMeta = const VerificationMeta(
    'discountAmount',
  );
  @override
  late final GeneratedColumn<int> discountAmount = GeneratedColumn<int>(
    'discount_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lineTotalMeta = const VerificationMeta(
    'lineTotal',
  );
  @override
  late final GeneratedColumn<int> lineTotal = GeneratedColumn<int>(
    'line_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineCostTotalMeta = const VerificationMeta(
    'lineCostTotal',
  );
  @override
  late final GeneratedColumn<int> lineCostTotal = GeneratedColumn<int>(
    'line_cost_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVoidedMeta = const VerificationMeta(
    'isVoided',
  );
  @override
  late final GeneratedColumn<bool> isVoided = GeneratedColumn<bool>(
    'is_voided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_voided" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _voidReasonMeta = const VerificationMeta(
    'voidReason',
  );
  @override
  late final GeneratedColumn<String> voidReason = GeneratedColumn<String>(
    'void_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voidedByIdMeta = const VerificationMeta(
    'voidedById',
  );
  @override
  late final GeneratedColumn<String> voidedById = GeneratedColumn<String>(
    'voided_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voidedAtMeta = const VerificationMeta(
    'voidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> voidedAt = GeneratedColumn<DateTime>(
    'voided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    orderId,
    productId,
    productName,
    unit,
    qty,
    unitPrice,
    unitCostPrice,
    discountType,
    discountValue,
    discountAmount,
    lineTotal,
    lineCostTotal,
    notes,
    isVoided,
    voidReason,
    voidedById,
    voidedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    if (data.containsKey('unit_cost_price')) {
      context.handle(
        _unitCostPriceMeta,
        unitCostPrice.isAcceptableOrUnknown(
          data['unit_cost_price']!,
          _unitCostPriceMeta,
        ),
      );
    }
    if (data.containsKey('discount_type')) {
      context.handle(
        _discountTypeMeta,
        discountType.isAcceptableOrUnknown(
          data['discount_type']!,
          _discountTypeMeta,
        ),
      );
    }
    if (data.containsKey('discount_value')) {
      context.handle(
        _discountValueMeta,
        discountValue.isAcceptableOrUnknown(
          data['discount_value']!,
          _discountValueMeta,
        ),
      );
    }
    if (data.containsKey('discount_amount')) {
      context.handle(
        _discountAmountMeta,
        discountAmount.isAcceptableOrUnknown(
          data['discount_amount']!,
          _discountAmountMeta,
        ),
      );
    }
    if (data.containsKey('line_total')) {
      context.handle(
        _lineTotalMeta,
        lineTotal.isAcceptableOrUnknown(data['line_total']!, _lineTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_lineTotalMeta);
    }
    if (data.containsKey('line_cost_total')) {
      context.handle(
        _lineCostTotalMeta,
        lineCostTotal.isAcceptableOrUnknown(
          data['line_cost_total']!,
          _lineCostTotalMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_voided')) {
      context.handle(
        _isVoidedMeta,
        isVoided.isAcceptableOrUnknown(data['is_voided']!, _isVoidedMeta),
      );
    }
    if (data.containsKey('void_reason')) {
      context.handle(
        _voidReasonMeta,
        voidReason.isAcceptableOrUnknown(data['void_reason']!, _voidReasonMeta),
      );
    }
    if (data.containsKey('voided_by_id')) {
      context.handle(
        _voidedByIdMeta,
        voidedById.isAcceptableOrUnknown(
          data['voided_by_id']!,
          _voidedByIdMeta,
        ),
      );
    }
    if (data.containsKey('voided_at')) {
      context.handle(
        _voidedAtMeta,
        voidedAt.isAcceptableOrUnknown(data['voided_at']!, _voidedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price'],
      )!,
      unitCostPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_price'],
      ),
      discountType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discount_type'],
      ),
      discountValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_value'],
      )!,
      discountAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_amount'],
      )!,
      lineTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_total'],
      )!,
      lineCostTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_cost_total'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isVoided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_voided'],
      )!,
      voidReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}void_reason'],
      ),
      voidedById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voided_by_id'],
      ),
      voidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}voided_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OrderItemsTable createAlias(String alias) {
    return $OrderItemsTable(attachedDatabase, alias);
  }
}

class OrderItem extends DataClass implements Insertable<OrderItem> {
  final String id;
  final String storeId;
  final String orderId;
  final String? productId;
  final String productName;
  final String unit;
  final double qty;
  final int unitPrice;
  final int? unitCostPrice;
  final String? discountType;
  final int discountValue;
  final int discountAmount;
  final int lineTotal;
  final int? lineCostTotal;
  final String? notes;
  final bool isVoided;
  final String? voidReason;
  final String? voidedById;
  final DateTime? voidedAt;
  final DateTime updatedAt;
  const OrderItem({
    required this.id,
    required this.storeId,
    required this.orderId,
    this.productId,
    required this.productName,
    required this.unit,
    required this.qty,
    required this.unitPrice,
    this.unitCostPrice,
    this.discountType,
    required this.discountValue,
    required this.discountAmount,
    required this.lineTotal,
    this.lineCostTotal,
    this.notes,
    required this.isVoided,
    this.voidReason,
    this.voidedById,
    this.voidedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['order_id'] = Variable<String>(orderId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['product_name'] = Variable<String>(productName);
    map['unit'] = Variable<String>(unit);
    map['qty'] = Variable<double>(qty);
    map['unit_price'] = Variable<int>(unitPrice);
    if (!nullToAbsent || unitCostPrice != null) {
      map['unit_cost_price'] = Variable<int>(unitCostPrice);
    }
    if (!nullToAbsent || discountType != null) {
      map['discount_type'] = Variable<String>(discountType);
    }
    map['discount_value'] = Variable<int>(discountValue);
    map['discount_amount'] = Variable<int>(discountAmount);
    map['line_total'] = Variable<int>(lineTotal);
    if (!nullToAbsent || lineCostTotal != null) {
      map['line_cost_total'] = Variable<int>(lineCostTotal);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_voided'] = Variable<bool>(isVoided);
    if (!nullToAbsent || voidReason != null) {
      map['void_reason'] = Variable<String>(voidReason);
    }
    if (!nullToAbsent || voidedById != null) {
      map['voided_by_id'] = Variable<String>(voidedById);
    }
    if (!nullToAbsent || voidedAt != null) {
      map['voided_at'] = Variable<DateTime>(voidedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OrderItemsCompanion toCompanion(bool nullToAbsent) {
    return OrderItemsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      orderId: Value(orderId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      productName: Value(productName),
      unit: Value(unit),
      qty: Value(qty),
      unitPrice: Value(unitPrice),
      unitCostPrice: unitCostPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCostPrice),
      discountType: discountType == null && nullToAbsent
          ? const Value.absent()
          : Value(discountType),
      discountValue: Value(discountValue),
      discountAmount: Value(discountAmount),
      lineTotal: Value(lineTotal),
      lineCostTotal: lineCostTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(lineCostTotal),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isVoided: Value(isVoided),
      voidReason: voidReason == null && nullToAbsent
          ? const Value.absent()
          : Value(voidReason),
      voidedById: voidedById == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedById),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory OrderItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderItem(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      productId: serializer.fromJson<String?>(json['productId']),
      productName: serializer.fromJson<String>(json['productName']),
      unit: serializer.fromJson<String>(json['unit']),
      qty: serializer.fromJson<double>(json['qty']),
      unitPrice: serializer.fromJson<int>(json['unitPrice']),
      unitCostPrice: serializer.fromJson<int?>(json['unitCostPrice']),
      discountType: serializer.fromJson<String?>(json['discountType']),
      discountValue: serializer.fromJson<int>(json['discountValue']),
      discountAmount: serializer.fromJson<int>(json['discountAmount']),
      lineTotal: serializer.fromJson<int>(json['lineTotal']),
      lineCostTotal: serializer.fromJson<int?>(json['lineCostTotal']),
      notes: serializer.fromJson<String?>(json['notes']),
      isVoided: serializer.fromJson<bool>(json['isVoided']),
      voidReason: serializer.fromJson<String?>(json['voidReason']),
      voidedById: serializer.fromJson<String?>(json['voidedById']),
      voidedAt: serializer.fromJson<DateTime?>(json['voidedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'orderId': serializer.toJson<String>(orderId),
      'productId': serializer.toJson<String?>(productId),
      'productName': serializer.toJson<String>(productName),
      'unit': serializer.toJson<String>(unit),
      'qty': serializer.toJson<double>(qty),
      'unitPrice': serializer.toJson<int>(unitPrice),
      'unitCostPrice': serializer.toJson<int?>(unitCostPrice),
      'discountType': serializer.toJson<String?>(discountType),
      'discountValue': serializer.toJson<int>(discountValue),
      'discountAmount': serializer.toJson<int>(discountAmount),
      'lineTotal': serializer.toJson<int>(lineTotal),
      'lineCostTotal': serializer.toJson<int?>(lineCostTotal),
      'notes': serializer.toJson<String?>(notes),
      'isVoided': serializer.toJson<bool>(isVoided),
      'voidReason': serializer.toJson<String?>(voidReason),
      'voidedById': serializer.toJson<String?>(voidedById),
      'voidedAt': serializer.toJson<DateTime?>(voidedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OrderItem copyWith({
    String? id,
    String? storeId,
    String? orderId,
    Value<String?> productId = const Value.absent(),
    String? productName,
    String? unit,
    double? qty,
    int? unitPrice,
    Value<int?> unitCostPrice = const Value.absent(),
    Value<String?> discountType = const Value.absent(),
    int? discountValue,
    int? discountAmount,
    int? lineTotal,
    Value<int?> lineCostTotal = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isVoided,
    Value<String?> voidReason = const Value.absent(),
    Value<String?> voidedById = const Value.absent(),
    Value<DateTime?> voidedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => OrderItem(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    orderId: orderId ?? this.orderId,
    productId: productId.present ? productId.value : this.productId,
    productName: productName ?? this.productName,
    unit: unit ?? this.unit,
    qty: qty ?? this.qty,
    unitPrice: unitPrice ?? this.unitPrice,
    unitCostPrice: unitCostPrice.present
        ? unitCostPrice.value
        : this.unitCostPrice,
    discountType: discountType.present ? discountType.value : this.discountType,
    discountValue: discountValue ?? this.discountValue,
    discountAmount: discountAmount ?? this.discountAmount,
    lineTotal: lineTotal ?? this.lineTotal,
    lineCostTotal: lineCostTotal.present
        ? lineCostTotal.value
        : this.lineCostTotal,
    notes: notes.present ? notes.value : this.notes,
    isVoided: isVoided ?? this.isVoided,
    voidReason: voidReason.present ? voidReason.value : this.voidReason,
    voidedById: voidedById.present ? voidedById.value : this.voidedById,
    voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OrderItem copyWithCompanion(OrderItemsCompanion data) {
    return OrderItem(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      productId: data.productId.present ? data.productId.value : this.productId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      unit: data.unit.present ? data.unit.value : this.unit,
      qty: data.qty.present ? data.qty.value : this.qty,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      unitCostPrice: data.unitCostPrice.present
          ? data.unitCostPrice.value
          : this.unitCostPrice,
      discountType: data.discountType.present
          ? data.discountType.value
          : this.discountType,
      discountValue: data.discountValue.present
          ? data.discountValue.value
          : this.discountValue,
      discountAmount: data.discountAmount.present
          ? data.discountAmount.value
          : this.discountAmount,
      lineTotal: data.lineTotal.present ? data.lineTotal.value : this.lineTotal,
      lineCostTotal: data.lineCostTotal.present
          ? data.lineCostTotal.value
          : this.lineCostTotal,
      notes: data.notes.present ? data.notes.value : this.notes,
      isVoided: data.isVoided.present ? data.isVoided.value : this.isVoided,
      voidReason: data.voidReason.present
          ? data.voidReason.value
          : this.voidReason,
      voidedById: data.voidedById.present
          ? data.voidedById.value
          : this.voidedById,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderItem(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('unit: $unit, ')
          ..write('qty: $qty, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('unitCostPrice: $unitCostPrice, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('discountAmount: $discountAmount, ')
          ..write('lineTotal: $lineTotal, ')
          ..write('lineCostTotal: $lineCostTotal, ')
          ..write('notes: $notes, ')
          ..write('isVoided: $isVoided, ')
          ..write('voidReason: $voidReason, ')
          ..write('voidedById: $voidedById, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    orderId,
    productId,
    productName,
    unit,
    qty,
    unitPrice,
    unitCostPrice,
    discountType,
    discountValue,
    discountAmount,
    lineTotal,
    lineCostTotal,
    notes,
    isVoided,
    voidReason,
    voidedById,
    voidedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderItem &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.orderId == this.orderId &&
          other.productId == this.productId &&
          other.productName == this.productName &&
          other.unit == this.unit &&
          other.qty == this.qty &&
          other.unitPrice == this.unitPrice &&
          other.unitCostPrice == this.unitCostPrice &&
          other.discountType == this.discountType &&
          other.discountValue == this.discountValue &&
          other.discountAmount == this.discountAmount &&
          other.lineTotal == this.lineTotal &&
          other.lineCostTotal == this.lineCostTotal &&
          other.notes == this.notes &&
          other.isVoided == this.isVoided &&
          other.voidReason == this.voidReason &&
          other.voidedById == this.voidedById &&
          other.voidedAt == this.voidedAt &&
          other.updatedAt == this.updatedAt);
}

class OrderItemsCompanion extends UpdateCompanion<OrderItem> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> orderId;
  final Value<String?> productId;
  final Value<String> productName;
  final Value<String> unit;
  final Value<double> qty;
  final Value<int> unitPrice;
  final Value<int?> unitCostPrice;
  final Value<String?> discountType;
  final Value<int> discountValue;
  final Value<int> discountAmount;
  final Value<int> lineTotal;
  final Value<int?> lineCostTotal;
  final Value<String?> notes;
  final Value<bool> isVoided;
  final Value<String?> voidReason;
  final Value<String?> voidedById;
  final Value<DateTime?> voidedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OrderItemsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.productId = const Value.absent(),
    this.productName = const Value.absent(),
    this.unit = const Value.absent(),
    this.qty = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.unitCostPrice = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.discountAmount = const Value.absent(),
    this.lineTotal = const Value.absent(),
    this.lineCostTotal = const Value.absent(),
    this.notes = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.voidedById = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderItemsCompanion.insert({
    required String id,
    required String storeId,
    required String orderId,
    this.productId = const Value.absent(),
    required String productName,
    this.unit = const Value.absent(),
    required double qty,
    required int unitPrice,
    this.unitCostPrice = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.discountAmount = const Value.absent(),
    required int lineTotal,
    this.lineCostTotal = const Value.absent(),
    this.notes = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.voidedById = const Value.absent(),
    this.voidedAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       orderId = Value(orderId),
       productName = Value(productName),
       qty = Value(qty),
       unitPrice = Value(unitPrice),
       lineTotal = Value(lineTotal),
       updatedAt = Value(updatedAt);
  static Insertable<OrderItem> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? orderId,
    Expression<String>? productId,
    Expression<String>? productName,
    Expression<String>? unit,
    Expression<double>? qty,
    Expression<int>? unitPrice,
    Expression<int>? unitCostPrice,
    Expression<String>? discountType,
    Expression<int>? discountValue,
    Expression<int>? discountAmount,
    Expression<int>? lineTotal,
    Expression<int>? lineCostTotal,
    Expression<String>? notes,
    Expression<bool>? isVoided,
    Expression<String>? voidReason,
    Expression<String>? voidedById,
    Expression<DateTime>? voidedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (orderId != null) 'order_id': orderId,
      if (productId != null) 'product_id': productId,
      if (productName != null) 'product_name': productName,
      if (unit != null) 'unit': unit,
      if (qty != null) 'qty': qty,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (unitCostPrice != null) 'unit_cost_price': unitCostPrice,
      if (discountType != null) 'discount_type': discountType,
      if (discountValue != null) 'discount_value': discountValue,
      if (discountAmount != null) 'discount_amount': discountAmount,
      if (lineTotal != null) 'line_total': lineTotal,
      if (lineCostTotal != null) 'line_cost_total': lineCostTotal,
      if (notes != null) 'notes': notes,
      if (isVoided != null) 'is_voided': isVoided,
      if (voidReason != null) 'void_reason': voidReason,
      if (voidedById != null) 'voided_by_id': voidedById,
      if (voidedAt != null) 'voided_at': voidedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? orderId,
    Value<String?>? productId,
    Value<String>? productName,
    Value<String>? unit,
    Value<double>? qty,
    Value<int>? unitPrice,
    Value<int?>? unitCostPrice,
    Value<String?>? discountType,
    Value<int>? discountValue,
    Value<int>? discountAmount,
    Value<int>? lineTotal,
    Value<int?>? lineCostTotal,
    Value<String?>? notes,
    Value<bool>? isVoided,
    Value<String?>? voidReason,
    Value<String?>? voidedById,
    Value<DateTime?>? voidedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OrderItemsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unit: unit ?? this.unit,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCostPrice: unitCostPrice ?? this.unitCostPrice,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      discountAmount: discountAmount ?? this.discountAmount,
      lineTotal: lineTotal ?? this.lineTotal,
      lineCostTotal: lineCostTotal ?? this.lineCostTotal,
      notes: notes ?? this.notes,
      isVoided: isVoided ?? this.isVoided,
      voidReason: voidReason ?? this.voidReason,
      voidedById: voidedById ?? this.voidedById,
      voidedAt: voidedAt ?? this.voidedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<int>(unitPrice.value);
    }
    if (unitCostPrice.present) {
      map['unit_cost_price'] = Variable<int>(unitCostPrice.value);
    }
    if (discountType.present) {
      map['discount_type'] = Variable<String>(discountType.value);
    }
    if (discountValue.present) {
      map['discount_value'] = Variable<int>(discountValue.value);
    }
    if (discountAmount.present) {
      map['discount_amount'] = Variable<int>(discountAmount.value);
    }
    if (lineTotal.present) {
      map['line_total'] = Variable<int>(lineTotal.value);
    }
    if (lineCostTotal.present) {
      map['line_cost_total'] = Variable<int>(lineCostTotal.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isVoided.present) {
      map['is_voided'] = Variable<bool>(isVoided.value);
    }
    if (voidReason.present) {
      map['void_reason'] = Variable<String>(voidReason.value);
    }
    if (voidedById.present) {
      map['voided_by_id'] = Variable<String>(voidedById.value);
    }
    if (voidedAt.present) {
      map['voided_at'] = Variable<DateTime>(voidedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderItemsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('unit: $unit, ')
          ..write('qty: $qty, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('unitCostPrice: $unitCostPrice, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('discountAmount: $discountAmount, ')
          ..write('lineTotal: $lineTotal, ')
          ..write('lineCostTotal: $lineCostTotal, ')
          ..write('notes: $notes, ')
          ..write('isVoided: $isVoided, ')
          ..write('voidReason: $voidReason, ')
          ..write('voidedById: $voidedById, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderItemOptionsTable extends OrderItemOptions
    with TableInfo<$OrderItemOptionsTable, OrderItemOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderItemOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderItemIdMeta = const VerificationMeta(
    'orderItemId',
  );
  @override
  late final GeneratedColumn<String> orderItemId = GeneratedColumn<String>(
    'order_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantGroupNameMeta = const VerificationMeta(
    'variantGroupName',
  );
  @override
  late final GeneratedColumn<String> variantGroupName = GeneratedColumn<String>(
    'variant_group_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantOptionNameMeta = const VerificationMeta(
    'variantOptionName',
  );
  @override
  late final GeneratedColumn<String> variantOptionName =
      GeneratedColumn<String>(
        'variant_option_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _extraPriceMeta = const VerificationMeta(
    'extraPrice',
  );
  @override
  late final GeneratedColumn<int> extraPrice = GeneratedColumn<int>(
    'extra_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _extraCostPriceMeta = const VerificationMeta(
    'extraCostPrice',
  );
  @override
  late final GeneratedColumn<int> extraCostPrice = GeneratedColumn<int>(
    'extra_cost_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    orderItemId,
    variantGroupName,
    variantOptionName,
    extraPrice,
    extraCostPrice,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_item_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderItemOption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('order_item_id')) {
      context.handle(
        _orderItemIdMeta,
        orderItemId.isAcceptableOrUnknown(
          data['order_item_id']!,
          _orderItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_orderItemIdMeta);
    }
    if (data.containsKey('variant_group_name')) {
      context.handle(
        _variantGroupNameMeta,
        variantGroupName.isAcceptableOrUnknown(
          data['variant_group_name']!,
          _variantGroupNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variantGroupNameMeta);
    }
    if (data.containsKey('variant_option_name')) {
      context.handle(
        _variantOptionNameMeta,
        variantOptionName.isAcceptableOrUnknown(
          data['variant_option_name']!,
          _variantOptionNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variantOptionNameMeta);
    }
    if (data.containsKey('extra_price')) {
      context.handle(
        _extraPriceMeta,
        extraPrice.isAcceptableOrUnknown(data['extra_price']!, _extraPriceMeta),
      );
    }
    if (data.containsKey('extra_cost_price')) {
      context.handle(
        _extraCostPriceMeta,
        extraCostPrice.isAcceptableOrUnknown(
          data['extra_cost_price']!,
          _extraCostPriceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderItemOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderItemOption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      orderItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_item_id'],
      )!,
      variantGroupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_group_name'],
      )!,
      variantOptionName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_option_name'],
      )!,
      extraPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extra_price'],
      )!,
      extraCostPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extra_cost_price'],
      ),
    );
  }

  @override
  $OrderItemOptionsTable createAlias(String alias) {
    return $OrderItemOptionsTable(attachedDatabase, alias);
  }
}

class OrderItemOption extends DataClass implements Insertable<OrderItemOption> {
  final String id;
  final String storeId;
  final String orderItemId;
  final String variantGroupName;
  final String variantOptionName;
  final int extraPrice;
  final int? extraCostPrice;
  const OrderItemOption({
    required this.id,
    required this.storeId,
    required this.orderItemId,
    required this.variantGroupName,
    required this.variantOptionName,
    required this.extraPrice,
    this.extraCostPrice,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['order_item_id'] = Variable<String>(orderItemId);
    map['variant_group_name'] = Variable<String>(variantGroupName);
    map['variant_option_name'] = Variable<String>(variantOptionName);
    map['extra_price'] = Variable<int>(extraPrice);
    if (!nullToAbsent || extraCostPrice != null) {
      map['extra_cost_price'] = Variable<int>(extraCostPrice);
    }
    return map;
  }

  OrderItemOptionsCompanion toCompanion(bool nullToAbsent) {
    return OrderItemOptionsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      orderItemId: Value(orderItemId),
      variantGroupName: Value(variantGroupName),
      variantOptionName: Value(variantOptionName),
      extraPrice: Value(extraPrice),
      extraCostPrice: extraCostPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(extraCostPrice),
    );
  }

  factory OrderItemOption.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderItemOption(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      orderItemId: serializer.fromJson<String>(json['orderItemId']),
      variantGroupName: serializer.fromJson<String>(json['variantGroupName']),
      variantOptionName: serializer.fromJson<String>(json['variantOptionName']),
      extraPrice: serializer.fromJson<int>(json['extraPrice']),
      extraCostPrice: serializer.fromJson<int?>(json['extraCostPrice']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'orderItemId': serializer.toJson<String>(orderItemId),
      'variantGroupName': serializer.toJson<String>(variantGroupName),
      'variantOptionName': serializer.toJson<String>(variantOptionName),
      'extraPrice': serializer.toJson<int>(extraPrice),
      'extraCostPrice': serializer.toJson<int?>(extraCostPrice),
    };
  }

  OrderItemOption copyWith({
    String? id,
    String? storeId,
    String? orderItemId,
    String? variantGroupName,
    String? variantOptionName,
    int? extraPrice,
    Value<int?> extraCostPrice = const Value.absent(),
  }) => OrderItemOption(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    orderItemId: orderItemId ?? this.orderItemId,
    variantGroupName: variantGroupName ?? this.variantGroupName,
    variantOptionName: variantOptionName ?? this.variantOptionName,
    extraPrice: extraPrice ?? this.extraPrice,
    extraCostPrice: extraCostPrice.present
        ? extraCostPrice.value
        : this.extraCostPrice,
  );
  OrderItemOption copyWithCompanion(OrderItemOptionsCompanion data) {
    return OrderItemOption(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      orderItemId: data.orderItemId.present
          ? data.orderItemId.value
          : this.orderItemId,
      variantGroupName: data.variantGroupName.present
          ? data.variantGroupName.value
          : this.variantGroupName,
      variantOptionName: data.variantOptionName.present
          ? data.variantOptionName.value
          : this.variantOptionName,
      extraPrice: data.extraPrice.present
          ? data.extraPrice.value
          : this.extraPrice,
      extraCostPrice: data.extraCostPrice.present
          ? data.extraCostPrice.value
          : this.extraCostPrice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderItemOption(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderItemId: $orderItemId, ')
          ..write('variantGroupName: $variantGroupName, ')
          ..write('variantOptionName: $variantOptionName, ')
          ..write('extraPrice: $extraPrice, ')
          ..write('extraCostPrice: $extraCostPrice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    orderItemId,
    variantGroupName,
    variantOptionName,
    extraPrice,
    extraCostPrice,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderItemOption &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.orderItemId == this.orderItemId &&
          other.variantGroupName == this.variantGroupName &&
          other.variantOptionName == this.variantOptionName &&
          other.extraPrice == this.extraPrice &&
          other.extraCostPrice == this.extraCostPrice);
}

class OrderItemOptionsCompanion extends UpdateCompanion<OrderItemOption> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> orderItemId;
  final Value<String> variantGroupName;
  final Value<String> variantOptionName;
  final Value<int> extraPrice;
  final Value<int?> extraCostPrice;
  final Value<int> rowid;
  const OrderItemOptionsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.orderItemId = const Value.absent(),
    this.variantGroupName = const Value.absent(),
    this.variantOptionName = const Value.absent(),
    this.extraPrice = const Value.absent(),
    this.extraCostPrice = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderItemOptionsCompanion.insert({
    required String id,
    required String storeId,
    required String orderItemId,
    required String variantGroupName,
    required String variantOptionName,
    this.extraPrice = const Value.absent(),
    this.extraCostPrice = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       orderItemId = Value(orderItemId),
       variantGroupName = Value(variantGroupName),
       variantOptionName = Value(variantOptionName);
  static Insertable<OrderItemOption> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? orderItemId,
    Expression<String>? variantGroupName,
    Expression<String>? variantOptionName,
    Expression<int>? extraPrice,
    Expression<int>? extraCostPrice,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (orderItemId != null) 'order_item_id': orderItemId,
      if (variantGroupName != null) 'variant_group_name': variantGroupName,
      if (variantOptionName != null) 'variant_option_name': variantOptionName,
      if (extraPrice != null) 'extra_price': extraPrice,
      if (extraCostPrice != null) 'extra_cost_price': extraCostPrice,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderItemOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? orderItemId,
    Value<String>? variantGroupName,
    Value<String>? variantOptionName,
    Value<int>? extraPrice,
    Value<int?>? extraCostPrice,
    Value<int>? rowid,
  }) {
    return OrderItemOptionsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      orderItemId: orderItemId ?? this.orderItemId,
      variantGroupName: variantGroupName ?? this.variantGroupName,
      variantOptionName: variantOptionName ?? this.variantOptionName,
      extraPrice: extraPrice ?? this.extraPrice,
      extraCostPrice: extraCostPrice ?? this.extraCostPrice,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (orderItemId.present) {
      map['order_item_id'] = Variable<String>(orderItemId.value);
    }
    if (variantGroupName.present) {
      map['variant_group_name'] = Variable<String>(variantGroupName.value);
    }
    if (variantOptionName.present) {
      map['variant_option_name'] = Variable<String>(variantOptionName.value);
    }
    if (extraPrice.present) {
      map['extra_price'] = Variable<int>(extraPrice.value);
    }
    if (extraCostPrice.present) {
      map['extra_cost_price'] = Variable<int>(extraCostPrice.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderItemOptionsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderItemId: $orderItemId, ')
          ..write('variantGroupName: $variantGroupName, ')
          ..write('variantOptionName: $variantOptionName, ')
          ..write('extraPrice: $extraPrice, ')
          ..write('extraCostPrice: $extraCostPrice, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderPaymentsTable extends OrderPayments
    with TableInfo<$OrderPaymentsTable, OrderPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashierIdMeta = const VerificationMeta(
    'cashierId',
  );
  @override
  late final GeneratedColumn<String> cashierId = GeneratedColumn<String>(
    'cashier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partIndexMeta = const VerificationMeta(
    'partIndex',
  );
  @override
  late final GeneratedColumn<int> partIndex = GeneratedColumn<int>(
    'part_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _splitLabelMeta = const VerificationMeta(
    'splitLabel',
  );
  @override
  late final GeneratedColumn<String> splitLabel = GeneratedColumn<String>(
    'split_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAmountMeta = const VerificationMeta(
    'receivedAmount',
  );
  @override
  late final GeneratedColumn<int> receivedAmount = GeneratedColumn<int>(
    'received_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changeAmountMeta = const VerificationMeta(
    'changeAmount',
  );
  @override
  late final GeneratedColumn<int> changeAmount = GeneratedColumn<int>(
    'change_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _referenceNumberMeta = const VerificationMeta(
    'referenceNumber',
  );
  @override
  late final GeneratedColumn<String> referenceNumber = GeneratedColumn<String>(
    'reference_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    orderId,
    shiftId,
    cashierId,
    partIndex,
    splitLabel,
    method,
    amount,
    receivedAmount,
    changeAmount,
    referenceNumber,
    paidAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    }
    if (data.containsKey('cashier_id')) {
      context.handle(
        _cashierIdMeta,
        cashierId.isAcceptableOrUnknown(data['cashier_id']!, _cashierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cashierIdMeta);
    }
    if (data.containsKey('part_index')) {
      context.handle(
        _partIndexMeta,
        partIndex.isAcceptableOrUnknown(data['part_index']!, _partIndexMeta),
      );
    }
    if (data.containsKey('split_label')) {
      context.handle(
        _splitLabelMeta,
        splitLabel.isAcceptableOrUnknown(data['split_label']!, _splitLabelMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('received_amount')) {
      context.handle(
        _receivedAmountMeta,
        receivedAmount.isAcceptableOrUnknown(
          data['received_amount']!,
          _receivedAmountMeta,
        ),
      );
    }
    if (data.containsKey('change_amount')) {
      context.handle(
        _changeAmountMeta,
        changeAmount.isAcceptableOrUnknown(
          data['change_amount']!,
          _changeAmountMeta,
        ),
      );
    }
    if (data.containsKey('reference_number')) {
      context.handle(
        _referenceNumberMeta,
        referenceNumber.isAcceptableOrUnknown(
          data['reference_number']!,
          _referenceNumberMeta,
        ),
      );
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      ),
      cashierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cashier_id'],
      )!,
      partIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}part_index'],
      )!,
      splitLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}split_label'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      receivedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_amount'],
      ),
      changeAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_amount'],
      )!,
      referenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_number'],
      ),
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
    );
  }

  @override
  $OrderPaymentsTable createAlias(String alias) {
    return $OrderPaymentsTable(attachedDatabase, alias);
  }
}

class OrderPayment extends DataClass implements Insertable<OrderPayment> {
  final String id;
  final String storeId;
  final String orderId;
  final String? shiftId;
  final String cashierId;
  final int partIndex;
  final String? splitLabel;
  final String method;
  final int amount;
  final int? receivedAmount;
  final int changeAmount;
  final String? referenceNumber;
  final DateTime paidAt;
  const OrderPayment({
    required this.id,
    required this.storeId,
    required this.orderId,
    this.shiftId,
    required this.cashierId,
    required this.partIndex,
    this.splitLabel,
    required this.method,
    required this.amount,
    this.receivedAmount,
    required this.changeAmount,
    this.referenceNumber,
    required this.paidAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['order_id'] = Variable<String>(orderId);
    if (!nullToAbsent || shiftId != null) {
      map['shift_id'] = Variable<String>(shiftId);
    }
    map['cashier_id'] = Variable<String>(cashierId);
    map['part_index'] = Variable<int>(partIndex);
    if (!nullToAbsent || splitLabel != null) {
      map['split_label'] = Variable<String>(splitLabel);
    }
    map['method'] = Variable<String>(method);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || receivedAmount != null) {
      map['received_amount'] = Variable<int>(receivedAmount);
    }
    map['change_amount'] = Variable<int>(changeAmount);
    if (!nullToAbsent || referenceNumber != null) {
      map['reference_number'] = Variable<String>(referenceNumber);
    }
    map['paid_at'] = Variable<DateTime>(paidAt);
    return map;
  }

  OrderPaymentsCompanion toCompanion(bool nullToAbsent) {
    return OrderPaymentsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      orderId: Value(orderId),
      shiftId: shiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftId),
      cashierId: Value(cashierId),
      partIndex: Value(partIndex),
      splitLabel: splitLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(splitLabel),
      method: Value(method),
      amount: Value(amount),
      receivedAmount: receivedAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedAmount),
      changeAmount: Value(changeAmount),
      referenceNumber: referenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNumber),
      paidAt: Value(paidAt),
    );
  }

  factory OrderPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderPayment(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      shiftId: serializer.fromJson<String?>(json['shiftId']),
      cashierId: serializer.fromJson<String>(json['cashierId']),
      partIndex: serializer.fromJson<int>(json['partIndex']),
      splitLabel: serializer.fromJson<String?>(json['splitLabel']),
      method: serializer.fromJson<String>(json['method']),
      amount: serializer.fromJson<int>(json['amount']),
      receivedAmount: serializer.fromJson<int?>(json['receivedAmount']),
      changeAmount: serializer.fromJson<int>(json['changeAmount']),
      referenceNumber: serializer.fromJson<String?>(json['referenceNumber']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'orderId': serializer.toJson<String>(orderId),
      'shiftId': serializer.toJson<String?>(shiftId),
      'cashierId': serializer.toJson<String>(cashierId),
      'partIndex': serializer.toJson<int>(partIndex),
      'splitLabel': serializer.toJson<String?>(splitLabel),
      'method': serializer.toJson<String>(method),
      'amount': serializer.toJson<int>(amount),
      'receivedAmount': serializer.toJson<int?>(receivedAmount),
      'changeAmount': serializer.toJson<int>(changeAmount),
      'referenceNumber': serializer.toJson<String?>(referenceNumber),
      'paidAt': serializer.toJson<DateTime>(paidAt),
    };
  }

  OrderPayment copyWith({
    String? id,
    String? storeId,
    String? orderId,
    Value<String?> shiftId = const Value.absent(),
    String? cashierId,
    int? partIndex,
    Value<String?> splitLabel = const Value.absent(),
    String? method,
    int? amount,
    Value<int?> receivedAmount = const Value.absent(),
    int? changeAmount,
    Value<String?> referenceNumber = const Value.absent(),
    DateTime? paidAt,
  }) => OrderPayment(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    orderId: orderId ?? this.orderId,
    shiftId: shiftId.present ? shiftId.value : this.shiftId,
    cashierId: cashierId ?? this.cashierId,
    partIndex: partIndex ?? this.partIndex,
    splitLabel: splitLabel.present ? splitLabel.value : this.splitLabel,
    method: method ?? this.method,
    amount: amount ?? this.amount,
    receivedAmount: receivedAmount.present
        ? receivedAmount.value
        : this.receivedAmount,
    changeAmount: changeAmount ?? this.changeAmount,
    referenceNumber: referenceNumber.present
        ? referenceNumber.value
        : this.referenceNumber,
    paidAt: paidAt ?? this.paidAt,
  );
  OrderPayment copyWithCompanion(OrderPaymentsCompanion data) {
    return OrderPayment(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      cashierId: data.cashierId.present ? data.cashierId.value : this.cashierId,
      partIndex: data.partIndex.present ? data.partIndex.value : this.partIndex,
      splitLabel: data.splitLabel.present
          ? data.splitLabel.value
          : this.splitLabel,
      method: data.method.present ? data.method.value : this.method,
      amount: data.amount.present ? data.amount.value : this.amount,
      receivedAmount: data.receivedAmount.present
          ? data.receivedAmount.value
          : this.receivedAmount,
      changeAmount: data.changeAmount.present
          ? data.changeAmount.value
          : this.changeAmount,
      referenceNumber: data.referenceNumber.present
          ? data.referenceNumber.value
          : this.referenceNumber,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderPayment(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('shiftId: $shiftId, ')
          ..write('cashierId: $cashierId, ')
          ..write('partIndex: $partIndex, ')
          ..write('splitLabel: $splitLabel, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('receivedAmount: $receivedAmount, ')
          ..write('changeAmount: $changeAmount, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('paidAt: $paidAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    orderId,
    shiftId,
    cashierId,
    partIndex,
    splitLabel,
    method,
    amount,
    receivedAmount,
    changeAmount,
    referenceNumber,
    paidAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderPayment &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.orderId == this.orderId &&
          other.shiftId == this.shiftId &&
          other.cashierId == this.cashierId &&
          other.partIndex == this.partIndex &&
          other.splitLabel == this.splitLabel &&
          other.method == this.method &&
          other.amount == this.amount &&
          other.receivedAmount == this.receivedAmount &&
          other.changeAmount == this.changeAmount &&
          other.referenceNumber == this.referenceNumber &&
          other.paidAt == this.paidAt);
}

class OrderPaymentsCompanion extends UpdateCompanion<OrderPayment> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> orderId;
  final Value<String?> shiftId;
  final Value<String> cashierId;
  final Value<int> partIndex;
  final Value<String?> splitLabel;
  final Value<String> method;
  final Value<int> amount;
  final Value<int?> receivedAmount;
  final Value<int> changeAmount;
  final Value<String?> referenceNumber;
  final Value<DateTime> paidAt;
  final Value<int> rowid;
  const OrderPaymentsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.cashierId = const Value.absent(),
    this.partIndex = const Value.absent(),
    this.splitLabel = const Value.absent(),
    this.method = const Value.absent(),
    this.amount = const Value.absent(),
    this.receivedAmount = const Value.absent(),
    this.changeAmount = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderPaymentsCompanion.insert({
    required String id,
    required String storeId,
    required String orderId,
    this.shiftId = const Value.absent(),
    required String cashierId,
    this.partIndex = const Value.absent(),
    this.splitLabel = const Value.absent(),
    required String method,
    required int amount,
    this.receivedAmount = const Value.absent(),
    this.changeAmount = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    required DateTime paidAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       orderId = Value(orderId),
       cashierId = Value(cashierId),
       method = Value(method),
       amount = Value(amount),
       paidAt = Value(paidAt);
  static Insertable<OrderPayment> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? orderId,
    Expression<String>? shiftId,
    Expression<String>? cashierId,
    Expression<int>? partIndex,
    Expression<String>? splitLabel,
    Expression<String>? method,
    Expression<int>? amount,
    Expression<int>? receivedAmount,
    Expression<int>? changeAmount,
    Expression<String>? referenceNumber,
    Expression<DateTime>? paidAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (orderId != null) 'order_id': orderId,
      if (shiftId != null) 'shift_id': shiftId,
      if (cashierId != null) 'cashier_id': cashierId,
      if (partIndex != null) 'part_index': partIndex,
      if (splitLabel != null) 'split_label': splitLabel,
      if (method != null) 'method': method,
      if (amount != null) 'amount': amount,
      if (receivedAmount != null) 'received_amount': receivedAmount,
      if (changeAmount != null) 'change_amount': changeAmount,
      if (referenceNumber != null) 'reference_number': referenceNumber,
      if (paidAt != null) 'paid_at': paidAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderPaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? orderId,
    Value<String?>? shiftId,
    Value<String>? cashierId,
    Value<int>? partIndex,
    Value<String?>? splitLabel,
    Value<String>? method,
    Value<int>? amount,
    Value<int?>? receivedAmount,
    Value<int>? changeAmount,
    Value<String?>? referenceNumber,
    Value<DateTime>? paidAt,
    Value<int>? rowid,
  }) {
    return OrderPaymentsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      orderId: orderId ?? this.orderId,
      shiftId: shiftId ?? this.shiftId,
      cashierId: cashierId ?? this.cashierId,
      partIndex: partIndex ?? this.partIndex,
      splitLabel: splitLabel ?? this.splitLabel,
      method: method ?? this.method,
      amount: amount ?? this.amount,
      receivedAmount: receivedAmount ?? this.receivedAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      paidAt: paidAt ?? this.paidAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (cashierId.present) {
      map['cashier_id'] = Variable<String>(cashierId.value);
    }
    if (partIndex.present) {
      map['part_index'] = Variable<int>(partIndex.value);
    }
    if (splitLabel.present) {
      map['split_label'] = Variable<String>(splitLabel.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (receivedAmount.present) {
      map['received_amount'] = Variable<int>(receivedAmount.value);
    }
    if (changeAmount.present) {
      map['change_amount'] = Variable<int>(changeAmount.value);
    }
    if (referenceNumber.present) {
      map['reference_number'] = Variable<String>(referenceNumber.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('shiftId: $shiftId, ')
          ..write('cashierId: $cashierId, ')
          ..write('partIndex: $partIndex, ')
          ..write('splitLabel: $splitLabel, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('receivedAmount: $receivedAmount, ')
          ..write('changeAmount: $changeAmount, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('paidAt: $paidAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CancelRequestsTable extends CancelRequests
    with TableInfo<$CancelRequestsTable, CancelRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CancelRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestedByIdMeta = const VerificationMeta(
    'requestedById',
  );
  @override
  late final GeneratedColumn<String> requestedById = GeneratedColumn<String>(
    'requested_by_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _approvedByIdMeta = const VerificationMeta(
    'approvedById',
  );
  @override
  late final GeneratedColumn<String> approvedById = GeneratedColumn<String>(
    'approved_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _decisionNoteMeta = const VerificationMeta(
    'decisionNote',
  );
  @override
  late final GeneratedColumn<String> decisionNote = GeneratedColumn<String>(
    'decision_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decidedAtMeta = const VerificationMeta(
    'decidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> decidedAt = GeneratedColumn<DateTime>(
    'decided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    storeId,
    orderId,
    requestedById,
    approvedById,
    reason,
    status,
    decisionNote,
    decidedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cancel_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<CancelRequest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('requested_by_id')) {
      context.handle(
        _requestedByIdMeta,
        requestedById.isAcceptableOrUnknown(
          data['requested_by_id']!,
          _requestedByIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedByIdMeta);
    }
    if (data.containsKey('approved_by_id')) {
      context.handle(
        _approvedByIdMeta,
        approvedById.isAcceptableOrUnknown(
          data['approved_by_id']!,
          _approvedByIdMeta,
        ),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('decision_note')) {
      context.handle(
        _decisionNoteMeta,
        decisionNote.isAcceptableOrUnknown(
          data['decision_note']!,
          _decisionNoteMeta,
        ),
      );
    }
    if (data.containsKey('decided_at')) {
      context.handle(
        _decidedAtMeta,
        decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta),
      );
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
  CancelRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CancelRequest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      requestedById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requested_by_id'],
      )!,
      approvedById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approved_by_id'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      decisionNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision_note'],
      ),
      decidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}decided_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CancelRequestsTable createAlias(String alias) {
    return $CancelRequestsTable(attachedDatabase, alias);
  }
}

class CancelRequest extends DataClass implements Insertable<CancelRequest> {
  final String id;
  final String storeId;
  final String orderId;
  final String requestedById;
  final String? approvedById;
  final String reason;
  final String status;
  final String? decisionNote;
  final DateTime? decidedAt;
  final DateTime createdAt;
  const CancelRequest({
    required this.id,
    required this.storeId,
    required this.orderId,
    required this.requestedById,
    this.approvedById,
    required this.reason,
    required this.status,
    this.decisionNote,
    this.decidedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['order_id'] = Variable<String>(orderId);
    map['requested_by_id'] = Variable<String>(requestedById);
    if (!nullToAbsent || approvedById != null) {
      map['approved_by_id'] = Variable<String>(approvedById);
    }
    map['reason'] = Variable<String>(reason);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || decisionNote != null) {
      map['decision_note'] = Variable<String>(decisionNote);
    }
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<DateTime>(decidedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CancelRequestsCompanion toCompanion(bool nullToAbsent) {
    return CancelRequestsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      orderId: Value(orderId),
      requestedById: Value(requestedById),
      approvedById: approvedById == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedById),
      reason: Value(reason),
      status: Value(status),
      decisionNote: decisionNote == null && nullToAbsent
          ? const Value.absent()
          : Value(decisionNote),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
      createdAt: Value(createdAt),
    );
  }

  factory CancelRequest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CancelRequest(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      requestedById: serializer.fromJson<String>(json['requestedById']),
      approvedById: serializer.fromJson<String?>(json['approvedById']),
      reason: serializer.fromJson<String>(json['reason']),
      status: serializer.fromJson<String>(json['status']),
      decisionNote: serializer.fromJson<String?>(json['decisionNote']),
      decidedAt: serializer.fromJson<DateTime?>(json['decidedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'orderId': serializer.toJson<String>(orderId),
      'requestedById': serializer.toJson<String>(requestedById),
      'approvedById': serializer.toJson<String?>(approvedById),
      'reason': serializer.toJson<String>(reason),
      'status': serializer.toJson<String>(status),
      'decisionNote': serializer.toJson<String?>(decisionNote),
      'decidedAt': serializer.toJson<DateTime?>(decidedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CancelRequest copyWith({
    String? id,
    String? storeId,
    String? orderId,
    String? requestedById,
    Value<String?> approvedById = const Value.absent(),
    String? reason,
    String? status,
    Value<String?> decisionNote = const Value.absent(),
    Value<DateTime?> decidedAt = const Value.absent(),
    DateTime? createdAt,
  }) => CancelRequest(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    orderId: orderId ?? this.orderId,
    requestedById: requestedById ?? this.requestedById,
    approvedById: approvedById.present ? approvedById.value : this.approvedById,
    reason: reason ?? this.reason,
    status: status ?? this.status,
    decisionNote: decisionNote.present ? decisionNote.value : this.decisionNote,
    decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  CancelRequest copyWithCompanion(CancelRequestsCompanion data) {
    return CancelRequest(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      requestedById: data.requestedById.present
          ? data.requestedById.value
          : this.requestedById,
      approvedById: data.approvedById.present
          ? data.approvedById.value
          : this.approvedById,
      reason: data.reason.present ? data.reason.value : this.reason,
      status: data.status.present ? data.status.value : this.status,
      decisionNote: data.decisionNote.present
          ? data.decisionNote.value
          : this.decisionNote,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CancelRequest(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('requestedById: $requestedById, ')
          ..write('approvedById: $approvedById, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('decisionNote: $decisionNote, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    orderId,
    requestedById,
    approvedById,
    reason,
    status,
    decisionNote,
    decidedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CancelRequest &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.orderId == this.orderId &&
          other.requestedById == this.requestedById &&
          other.approvedById == this.approvedById &&
          other.reason == this.reason &&
          other.status == this.status &&
          other.decisionNote == this.decisionNote &&
          other.decidedAt == this.decidedAt &&
          other.createdAt == this.createdAt);
}

class CancelRequestsCompanion extends UpdateCompanion<CancelRequest> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> orderId;
  final Value<String> requestedById;
  final Value<String?> approvedById;
  final Value<String> reason;
  final Value<String> status;
  final Value<String?> decisionNote;
  final Value<DateTime?> decidedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CancelRequestsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.requestedById = const Value.absent(),
    this.approvedById = const Value.absent(),
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.decisionNote = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CancelRequestsCompanion.insert({
    required String id,
    required String storeId,
    required String orderId,
    required String requestedById,
    this.approvedById = const Value.absent(),
    required String reason,
    this.status = const Value.absent(),
    this.decisionNote = const Value.absent(),
    this.decidedAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       orderId = Value(orderId),
       requestedById = Value(requestedById),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<CancelRequest> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? orderId,
    Expression<String>? requestedById,
    Expression<String>? approvedById,
    Expression<String>? reason,
    Expression<String>? status,
    Expression<String>? decisionNote,
    Expression<DateTime>? decidedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (orderId != null) 'order_id': orderId,
      if (requestedById != null) 'requested_by_id': requestedById,
      if (approvedById != null) 'approved_by_id': approvedById,
      if (reason != null) 'reason': reason,
      if (status != null) 'status': status,
      if (decisionNote != null) 'decision_note': decisionNote,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CancelRequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? orderId,
    Value<String>? requestedById,
    Value<String?>? approvedById,
    Value<String>? reason,
    Value<String>? status,
    Value<String?>? decisionNote,
    Value<DateTime?>? decidedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CancelRequestsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      orderId: orderId ?? this.orderId,
      requestedById: requestedById ?? this.requestedById,
      approvedById: approvedById ?? this.approvedById,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      decisionNote: decisionNote ?? this.decisionNote,
      decidedAt: decidedAt ?? this.decidedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (requestedById.present) {
      map['requested_by_id'] = Variable<String>(requestedById.value);
    }
    if (approvedById.present) {
      map['approved_by_id'] = Variable<String>(approvedById.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (decisionNote.present) {
      map['decision_note'] = Variable<String>(decisionNote.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<DateTime>(decidedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CancelRequestsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('requestedById: $requestedById, ')
          ..write('approvedById: $approvedById, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('decisionNote: $decisionNote, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoreSettingsLocalTable extends StoreSettingsLocal
    with TableInfo<$StoreSettingsLocalTable, StoreSettingsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreSettingsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enableTablesOrderTypeMeta =
      const VerificationMeta('enableTablesOrderType');
  @override
  late final GeneratedColumn<bool> enableTablesOrderType =
      GeneratedColumn<bool>(
        'enable_tables_order_type',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("enable_tables_order_type" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _enableKitchenReceiptMeta =
      const VerificationMeta('enableKitchenReceipt');
  @override
  late final GeneratedColumn<bool> enableKitchenReceipt = GeneratedColumn<bool>(
    'enable_kitchen_receipt',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enable_kitchen_receipt" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _enableReservationsMeta =
      const VerificationMeta('enableReservations');
  @override
  late final GeneratedColumn<bool> enableReservations = GeneratedColumn<bool>(
    'enable_reservations',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enable_reservations" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _storeQrisImageUrlMeta = const VerificationMeta(
    'storeQrisImageUrl',
  );
  @override
  late final GeneratedColumn<String> storeQrisImageUrl =
      GeneratedColumn<String>(
        'store_qris_image_url',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localQrisPathMeta = const VerificationMeta(
    'localQrisPath',
  );
  @override
  late final GeneratedColumn<String> localQrisPath = GeneratedColumn<String>(
    'local_qris_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Asia/Jakarta'),
  );
  static const VerificationMeta _taxEnabledMeta = const VerificationMeta(
    'taxEnabled',
  );
  @override
  late final GeneratedColumn<bool> taxEnabled = GeneratedColumn<bool>(
    'tax_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tax_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _taxRateMeta = const VerificationMeta(
    'taxRate',
  );
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
    'tax_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(11.0),
  );
  static const VerificationMeta _taxInclusiveMeta = const VerificationMeta(
    'taxInclusive',
  );
  @override
  late final GeneratedColumn<bool> taxInclusive = GeneratedColumn<bool>(
    'tax_inclusive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tax_inclusive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serviceEnabledMeta = const VerificationMeta(
    'serviceEnabled',
  );
  @override
  late final GeneratedColumn<bool> serviceEnabled = GeneratedColumn<bool>(
    'service_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("service_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serviceRateMeta = const VerificationMeta(
    'serviceRate',
  );
  @override
  late final GeneratedColumn<double> serviceRate = GeneratedColumn<double>(
    'service_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(5.0),
  );
  static const VerificationMeta _roundingUnitMeta = const VerificationMeta(
    'roundingUnit',
  );
  @override
  late final GeneratedColumn<int> roundingUnit = GeneratedColumn<int>(
    'rounding_unit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cashierMaxDiscountPctMeta =
      const VerificationMeta('cashierMaxDiscountPct');
  @override
  late final GeneratedColumn<double> cashierMaxDiscountPct =
      GeneratedColumn<double>(
        'cashier_max_discount_pct',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(10.0),
      );
  static const VerificationMeta _cashDiffAlertThresholdMeta =
      const VerificationMeta('cashDiffAlertThreshold');
  @override
  late final GeneratedColumn<int> cashDiffAlertThreshold = GeneratedColumn<int>(
    'cash_diff_alert_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10000),
  );
  static const VerificationMeta _lowStockThresholdMeta = const VerificationMeta(
    'lowStockThreshold',
  );
  @override
  late final GeneratedColumn<double> lowStockThreshold =
      GeneratedColumn<double>(
        'low_stock_threshold',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(5.0),
      );
  static const VerificationMeta _txNotifModeMeta = const VerificationMeta(
    'txNotifMode',
  );
  @override
  late final GeneratedColumn<String> txNotifMode = GeneratedColumn<String>(
    'tx_notif_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('every'),
  );
  static const VerificationMeta _txNotifMinAmountMeta = const VerificationMeta(
    'txNotifMinAmount',
  );
  @override
  late final GeneratedColumn<int> txNotifMinAmount = GeneratedColumn<int>(
    'tx_notif_min_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    storeId,
    enableTablesOrderType,
    enableKitchenReceipt,
    enableReservations,
    storeQrisImageUrl,
    localQrisPath,
    timezone,
    taxEnabled,
    taxRate,
    taxInclusive,
    serviceEnabled,
    serviceRate,
    roundingUnit,
    cashierMaxDiscountPct,
    cashDiffAlertThreshold,
    lowStockThreshold,
    txNotifMode,
    txNotifMinAmount,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoreSettingsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('enable_tables_order_type')) {
      context.handle(
        _enableTablesOrderTypeMeta,
        enableTablesOrderType.isAcceptableOrUnknown(
          data['enable_tables_order_type']!,
          _enableTablesOrderTypeMeta,
        ),
      );
    }
    if (data.containsKey('enable_kitchen_receipt')) {
      context.handle(
        _enableKitchenReceiptMeta,
        enableKitchenReceipt.isAcceptableOrUnknown(
          data['enable_kitchen_receipt']!,
          _enableKitchenReceiptMeta,
        ),
      );
    }
    if (data.containsKey('enable_reservations')) {
      context.handle(
        _enableReservationsMeta,
        enableReservations.isAcceptableOrUnknown(
          data['enable_reservations']!,
          _enableReservationsMeta,
        ),
      );
    }
    if (data.containsKey('store_qris_image_url')) {
      context.handle(
        _storeQrisImageUrlMeta,
        storeQrisImageUrl.isAcceptableOrUnknown(
          data['store_qris_image_url']!,
          _storeQrisImageUrlMeta,
        ),
      );
    }
    if (data.containsKey('local_qris_path')) {
      context.handle(
        _localQrisPathMeta,
        localQrisPath.isAcceptableOrUnknown(
          data['local_qris_path']!,
          _localQrisPathMeta,
        ),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    }
    if (data.containsKey('tax_enabled')) {
      context.handle(
        _taxEnabledMeta,
        taxEnabled.isAcceptableOrUnknown(data['tax_enabled']!, _taxEnabledMeta),
      );
    }
    if (data.containsKey('tax_rate')) {
      context.handle(
        _taxRateMeta,
        taxRate.isAcceptableOrUnknown(data['tax_rate']!, _taxRateMeta),
      );
    }
    if (data.containsKey('tax_inclusive')) {
      context.handle(
        _taxInclusiveMeta,
        taxInclusive.isAcceptableOrUnknown(
          data['tax_inclusive']!,
          _taxInclusiveMeta,
        ),
      );
    }
    if (data.containsKey('service_enabled')) {
      context.handle(
        _serviceEnabledMeta,
        serviceEnabled.isAcceptableOrUnknown(
          data['service_enabled']!,
          _serviceEnabledMeta,
        ),
      );
    }
    if (data.containsKey('service_rate')) {
      context.handle(
        _serviceRateMeta,
        serviceRate.isAcceptableOrUnknown(
          data['service_rate']!,
          _serviceRateMeta,
        ),
      );
    }
    if (data.containsKey('rounding_unit')) {
      context.handle(
        _roundingUnitMeta,
        roundingUnit.isAcceptableOrUnknown(
          data['rounding_unit']!,
          _roundingUnitMeta,
        ),
      );
    }
    if (data.containsKey('cashier_max_discount_pct')) {
      context.handle(
        _cashierMaxDiscountPctMeta,
        cashierMaxDiscountPct.isAcceptableOrUnknown(
          data['cashier_max_discount_pct']!,
          _cashierMaxDiscountPctMeta,
        ),
      );
    }
    if (data.containsKey('cash_diff_alert_threshold')) {
      context.handle(
        _cashDiffAlertThresholdMeta,
        cashDiffAlertThreshold.isAcceptableOrUnknown(
          data['cash_diff_alert_threshold']!,
          _cashDiffAlertThresholdMeta,
        ),
      );
    }
    if (data.containsKey('low_stock_threshold')) {
      context.handle(
        _lowStockThresholdMeta,
        lowStockThreshold.isAcceptableOrUnknown(
          data['low_stock_threshold']!,
          _lowStockThresholdMeta,
        ),
      );
    }
    if (data.containsKey('tx_notif_mode')) {
      context.handle(
        _txNotifModeMeta,
        txNotifMode.isAcceptableOrUnknown(
          data['tx_notif_mode']!,
          _txNotifModeMeta,
        ),
      );
    }
    if (data.containsKey('tx_notif_min_amount')) {
      context.handle(
        _txNotifMinAmountMeta,
        txNotifMinAmount.isAcceptableOrUnknown(
          data['tx_notif_min_amount']!,
          _txNotifMinAmountMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storeId};
  @override
  StoreSettingsLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreSettingsLocalData(
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      enableTablesOrderType: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_tables_order_type'],
      )!,
      enableKitchenReceipt: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_kitchen_receipt'],
      )!,
      enableReservations: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_reservations'],
      )!,
      storeQrisImageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_qris_image_url'],
      ),
      localQrisPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_qris_path'],
      ),
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      taxEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tax_enabled'],
      )!,
      taxRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tax_rate'],
      )!,
      taxInclusive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tax_inclusive'],
      )!,
      serviceEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}service_enabled'],
      )!,
      serviceRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}service_rate'],
      )!,
      roundingUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rounding_unit'],
      )!,
      cashierMaxDiscountPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cashier_max_discount_pct'],
      )!,
      cashDiffAlertThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_diff_alert_threshold'],
      )!,
      lowStockThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}low_stock_threshold'],
      )!,
      txNotifMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tx_notif_mode'],
      )!,
      txNotifMinAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tx_notif_min_amount'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StoreSettingsLocalTable createAlias(String alias) {
    return $StoreSettingsLocalTable(attachedDatabase, alias);
  }
}

class StoreSettingsLocalData extends DataClass
    implements Insertable<StoreSettingsLocalData> {
  final String storeId;
  final bool enableTablesOrderType;
  final bool enableKitchenReceipt;
  final bool enableReservations;
  final String? storeQrisImageUrl;
  final String? localQrisPath;
  final String timezone;
  final bool taxEnabled;
  final double taxRate;
  final bool taxInclusive;
  final bool serviceEnabled;
  final double serviceRate;
  final int roundingUnit;
  final double cashierMaxDiscountPct;
  final int cashDiffAlertThreshold;
  final double lowStockThreshold;
  final String txNotifMode;
  final int txNotifMinAmount;
  final DateTime updatedAt;
  const StoreSettingsLocalData({
    required this.storeId,
    required this.enableTablesOrderType,
    required this.enableKitchenReceipt,
    required this.enableReservations,
    this.storeQrisImageUrl,
    this.localQrisPath,
    required this.timezone,
    required this.taxEnabled,
    required this.taxRate,
    required this.taxInclusive,
    required this.serviceEnabled,
    required this.serviceRate,
    required this.roundingUnit,
    required this.cashierMaxDiscountPct,
    required this.cashDiffAlertThreshold,
    required this.lowStockThreshold,
    required this.txNotifMode,
    required this.txNotifMinAmount,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['store_id'] = Variable<String>(storeId);
    map['enable_tables_order_type'] = Variable<bool>(enableTablesOrderType);
    map['enable_kitchen_receipt'] = Variable<bool>(enableKitchenReceipt);
    map['enable_reservations'] = Variable<bool>(enableReservations);
    if (!nullToAbsent || storeQrisImageUrl != null) {
      map['store_qris_image_url'] = Variable<String>(storeQrisImageUrl);
    }
    if (!nullToAbsent || localQrisPath != null) {
      map['local_qris_path'] = Variable<String>(localQrisPath);
    }
    map['timezone'] = Variable<String>(timezone);
    map['tax_enabled'] = Variable<bool>(taxEnabled);
    map['tax_rate'] = Variable<double>(taxRate);
    map['tax_inclusive'] = Variable<bool>(taxInclusive);
    map['service_enabled'] = Variable<bool>(serviceEnabled);
    map['service_rate'] = Variable<double>(serviceRate);
    map['rounding_unit'] = Variable<int>(roundingUnit);
    map['cashier_max_discount_pct'] = Variable<double>(cashierMaxDiscountPct);
    map['cash_diff_alert_threshold'] = Variable<int>(cashDiffAlertThreshold);
    map['low_stock_threshold'] = Variable<double>(lowStockThreshold);
    map['tx_notif_mode'] = Variable<String>(txNotifMode);
    map['tx_notif_min_amount'] = Variable<int>(txNotifMinAmount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StoreSettingsLocalCompanion toCompanion(bool nullToAbsent) {
    return StoreSettingsLocalCompanion(
      storeId: Value(storeId),
      enableTablesOrderType: Value(enableTablesOrderType),
      enableKitchenReceipt: Value(enableKitchenReceipt),
      enableReservations: Value(enableReservations),
      storeQrisImageUrl: storeQrisImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(storeQrisImageUrl),
      localQrisPath: localQrisPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localQrisPath),
      timezone: Value(timezone),
      taxEnabled: Value(taxEnabled),
      taxRate: Value(taxRate),
      taxInclusive: Value(taxInclusive),
      serviceEnabled: Value(serviceEnabled),
      serviceRate: Value(serviceRate),
      roundingUnit: Value(roundingUnit),
      cashierMaxDiscountPct: Value(cashierMaxDiscountPct),
      cashDiffAlertThreshold: Value(cashDiffAlertThreshold),
      lowStockThreshold: Value(lowStockThreshold),
      txNotifMode: Value(txNotifMode),
      txNotifMinAmount: Value(txNotifMinAmount),
      updatedAt: Value(updatedAt),
    );
  }

  factory StoreSettingsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreSettingsLocalData(
      storeId: serializer.fromJson<String>(json['storeId']),
      enableTablesOrderType: serializer.fromJson<bool>(
        json['enableTablesOrderType'],
      ),
      enableKitchenReceipt: serializer.fromJson<bool>(
        json['enableKitchenReceipt'],
      ),
      enableReservations: serializer.fromJson<bool>(json['enableReservations']),
      storeQrisImageUrl: serializer.fromJson<String?>(
        json['storeQrisImageUrl'],
      ),
      localQrisPath: serializer.fromJson<String?>(json['localQrisPath']),
      timezone: serializer.fromJson<String>(json['timezone']),
      taxEnabled: serializer.fromJson<bool>(json['taxEnabled']),
      taxRate: serializer.fromJson<double>(json['taxRate']),
      taxInclusive: serializer.fromJson<bool>(json['taxInclusive']),
      serviceEnabled: serializer.fromJson<bool>(json['serviceEnabled']),
      serviceRate: serializer.fromJson<double>(json['serviceRate']),
      roundingUnit: serializer.fromJson<int>(json['roundingUnit']),
      cashierMaxDiscountPct: serializer.fromJson<double>(
        json['cashierMaxDiscountPct'],
      ),
      cashDiffAlertThreshold: serializer.fromJson<int>(
        json['cashDiffAlertThreshold'],
      ),
      lowStockThreshold: serializer.fromJson<double>(json['lowStockThreshold']),
      txNotifMode: serializer.fromJson<String>(json['txNotifMode']),
      txNotifMinAmount: serializer.fromJson<int>(json['txNotifMinAmount']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'storeId': serializer.toJson<String>(storeId),
      'enableTablesOrderType': serializer.toJson<bool>(enableTablesOrderType),
      'enableKitchenReceipt': serializer.toJson<bool>(enableKitchenReceipt),
      'enableReservations': serializer.toJson<bool>(enableReservations),
      'storeQrisImageUrl': serializer.toJson<String?>(storeQrisImageUrl),
      'localQrisPath': serializer.toJson<String?>(localQrisPath),
      'timezone': serializer.toJson<String>(timezone),
      'taxEnabled': serializer.toJson<bool>(taxEnabled),
      'taxRate': serializer.toJson<double>(taxRate),
      'taxInclusive': serializer.toJson<bool>(taxInclusive),
      'serviceEnabled': serializer.toJson<bool>(serviceEnabled),
      'serviceRate': serializer.toJson<double>(serviceRate),
      'roundingUnit': serializer.toJson<int>(roundingUnit),
      'cashierMaxDiscountPct': serializer.toJson<double>(cashierMaxDiscountPct),
      'cashDiffAlertThreshold': serializer.toJson<int>(cashDiffAlertThreshold),
      'lowStockThreshold': serializer.toJson<double>(lowStockThreshold),
      'txNotifMode': serializer.toJson<String>(txNotifMode),
      'txNotifMinAmount': serializer.toJson<int>(txNotifMinAmount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StoreSettingsLocalData copyWith({
    String? storeId,
    bool? enableTablesOrderType,
    bool? enableKitchenReceipt,
    bool? enableReservations,
    Value<String?> storeQrisImageUrl = const Value.absent(),
    Value<String?> localQrisPath = const Value.absent(),
    String? timezone,
    bool? taxEnabled,
    double? taxRate,
    bool? taxInclusive,
    bool? serviceEnabled,
    double? serviceRate,
    int? roundingUnit,
    double? cashierMaxDiscountPct,
    int? cashDiffAlertThreshold,
    double? lowStockThreshold,
    String? txNotifMode,
    int? txNotifMinAmount,
    DateTime? updatedAt,
  }) => StoreSettingsLocalData(
    storeId: storeId ?? this.storeId,
    enableTablesOrderType: enableTablesOrderType ?? this.enableTablesOrderType,
    enableKitchenReceipt: enableKitchenReceipt ?? this.enableKitchenReceipt,
    enableReservations: enableReservations ?? this.enableReservations,
    storeQrisImageUrl: storeQrisImageUrl.present
        ? storeQrisImageUrl.value
        : this.storeQrisImageUrl,
    localQrisPath: localQrisPath.present
        ? localQrisPath.value
        : this.localQrisPath,
    timezone: timezone ?? this.timezone,
    taxEnabled: taxEnabled ?? this.taxEnabled,
    taxRate: taxRate ?? this.taxRate,
    taxInclusive: taxInclusive ?? this.taxInclusive,
    serviceEnabled: serviceEnabled ?? this.serviceEnabled,
    serviceRate: serviceRate ?? this.serviceRate,
    roundingUnit: roundingUnit ?? this.roundingUnit,
    cashierMaxDiscountPct: cashierMaxDiscountPct ?? this.cashierMaxDiscountPct,
    cashDiffAlertThreshold:
        cashDiffAlertThreshold ?? this.cashDiffAlertThreshold,
    lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    txNotifMode: txNotifMode ?? this.txNotifMode,
    txNotifMinAmount: txNotifMinAmount ?? this.txNotifMinAmount,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StoreSettingsLocalData copyWithCompanion(StoreSettingsLocalCompanion data) {
    return StoreSettingsLocalData(
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      enableTablesOrderType: data.enableTablesOrderType.present
          ? data.enableTablesOrderType.value
          : this.enableTablesOrderType,
      enableKitchenReceipt: data.enableKitchenReceipt.present
          ? data.enableKitchenReceipt.value
          : this.enableKitchenReceipt,
      enableReservations: data.enableReservations.present
          ? data.enableReservations.value
          : this.enableReservations,
      storeQrisImageUrl: data.storeQrisImageUrl.present
          ? data.storeQrisImageUrl.value
          : this.storeQrisImageUrl,
      localQrisPath: data.localQrisPath.present
          ? data.localQrisPath.value
          : this.localQrisPath,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      taxEnabled: data.taxEnabled.present
          ? data.taxEnabled.value
          : this.taxEnabled,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      taxInclusive: data.taxInclusive.present
          ? data.taxInclusive.value
          : this.taxInclusive,
      serviceEnabled: data.serviceEnabled.present
          ? data.serviceEnabled.value
          : this.serviceEnabled,
      serviceRate: data.serviceRate.present
          ? data.serviceRate.value
          : this.serviceRate,
      roundingUnit: data.roundingUnit.present
          ? data.roundingUnit.value
          : this.roundingUnit,
      cashierMaxDiscountPct: data.cashierMaxDiscountPct.present
          ? data.cashierMaxDiscountPct.value
          : this.cashierMaxDiscountPct,
      cashDiffAlertThreshold: data.cashDiffAlertThreshold.present
          ? data.cashDiffAlertThreshold.value
          : this.cashDiffAlertThreshold,
      lowStockThreshold: data.lowStockThreshold.present
          ? data.lowStockThreshold.value
          : this.lowStockThreshold,
      txNotifMode: data.txNotifMode.present
          ? data.txNotifMode.value
          : this.txNotifMode,
      txNotifMinAmount: data.txNotifMinAmount.present
          ? data.txNotifMinAmount.value
          : this.txNotifMinAmount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreSettingsLocalData(')
          ..write('storeId: $storeId, ')
          ..write('enableTablesOrderType: $enableTablesOrderType, ')
          ..write('enableKitchenReceipt: $enableKitchenReceipt, ')
          ..write('enableReservations: $enableReservations, ')
          ..write('storeQrisImageUrl: $storeQrisImageUrl, ')
          ..write('localQrisPath: $localQrisPath, ')
          ..write('timezone: $timezone, ')
          ..write('taxEnabled: $taxEnabled, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxInclusive: $taxInclusive, ')
          ..write('serviceEnabled: $serviceEnabled, ')
          ..write('serviceRate: $serviceRate, ')
          ..write('roundingUnit: $roundingUnit, ')
          ..write('cashierMaxDiscountPct: $cashierMaxDiscountPct, ')
          ..write('cashDiffAlertThreshold: $cashDiffAlertThreshold, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('txNotifMode: $txNotifMode, ')
          ..write('txNotifMinAmount: $txNotifMinAmount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    storeId,
    enableTablesOrderType,
    enableKitchenReceipt,
    enableReservations,
    storeQrisImageUrl,
    localQrisPath,
    timezone,
    taxEnabled,
    taxRate,
    taxInclusive,
    serviceEnabled,
    serviceRate,
    roundingUnit,
    cashierMaxDiscountPct,
    cashDiffAlertThreshold,
    lowStockThreshold,
    txNotifMode,
    txNotifMinAmount,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreSettingsLocalData &&
          other.storeId == this.storeId &&
          other.enableTablesOrderType == this.enableTablesOrderType &&
          other.enableKitchenReceipt == this.enableKitchenReceipt &&
          other.enableReservations == this.enableReservations &&
          other.storeQrisImageUrl == this.storeQrisImageUrl &&
          other.localQrisPath == this.localQrisPath &&
          other.timezone == this.timezone &&
          other.taxEnabled == this.taxEnabled &&
          other.taxRate == this.taxRate &&
          other.taxInclusive == this.taxInclusive &&
          other.serviceEnabled == this.serviceEnabled &&
          other.serviceRate == this.serviceRate &&
          other.roundingUnit == this.roundingUnit &&
          other.cashierMaxDiscountPct == this.cashierMaxDiscountPct &&
          other.cashDiffAlertThreshold == this.cashDiffAlertThreshold &&
          other.lowStockThreshold == this.lowStockThreshold &&
          other.txNotifMode == this.txNotifMode &&
          other.txNotifMinAmount == this.txNotifMinAmount &&
          other.updatedAt == this.updatedAt);
}

class StoreSettingsLocalCompanion
    extends UpdateCompanion<StoreSettingsLocalData> {
  final Value<String> storeId;
  final Value<bool> enableTablesOrderType;
  final Value<bool> enableKitchenReceipt;
  final Value<bool> enableReservations;
  final Value<String?> storeQrisImageUrl;
  final Value<String?> localQrisPath;
  final Value<String> timezone;
  final Value<bool> taxEnabled;
  final Value<double> taxRate;
  final Value<bool> taxInclusive;
  final Value<bool> serviceEnabled;
  final Value<double> serviceRate;
  final Value<int> roundingUnit;
  final Value<double> cashierMaxDiscountPct;
  final Value<int> cashDiffAlertThreshold;
  final Value<double> lowStockThreshold;
  final Value<String> txNotifMode;
  final Value<int> txNotifMinAmount;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const StoreSettingsLocalCompanion({
    this.storeId = const Value.absent(),
    this.enableTablesOrderType = const Value.absent(),
    this.enableKitchenReceipt = const Value.absent(),
    this.enableReservations = const Value.absent(),
    this.storeQrisImageUrl = const Value.absent(),
    this.localQrisPath = const Value.absent(),
    this.timezone = const Value.absent(),
    this.taxEnabled = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxInclusive = const Value.absent(),
    this.serviceEnabled = const Value.absent(),
    this.serviceRate = const Value.absent(),
    this.roundingUnit = const Value.absent(),
    this.cashierMaxDiscountPct = const Value.absent(),
    this.cashDiffAlertThreshold = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.txNotifMode = const Value.absent(),
    this.txNotifMinAmount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreSettingsLocalCompanion.insert({
    required String storeId,
    this.enableTablesOrderType = const Value.absent(),
    this.enableKitchenReceipt = const Value.absent(),
    this.enableReservations = const Value.absent(),
    this.storeQrisImageUrl = const Value.absent(),
    this.localQrisPath = const Value.absent(),
    this.timezone = const Value.absent(),
    this.taxEnabled = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxInclusive = const Value.absent(),
    this.serviceEnabled = const Value.absent(),
    this.serviceRate = const Value.absent(),
    this.roundingUnit = const Value.absent(),
    this.cashierMaxDiscountPct = const Value.absent(),
    this.cashDiffAlertThreshold = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.txNotifMode = const Value.absent(),
    this.txNotifMinAmount = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : storeId = Value(storeId),
       updatedAt = Value(updatedAt);
  static Insertable<StoreSettingsLocalData> custom({
    Expression<String>? storeId,
    Expression<bool>? enableTablesOrderType,
    Expression<bool>? enableKitchenReceipt,
    Expression<bool>? enableReservations,
    Expression<String>? storeQrisImageUrl,
    Expression<String>? localQrisPath,
    Expression<String>? timezone,
    Expression<bool>? taxEnabled,
    Expression<double>? taxRate,
    Expression<bool>? taxInclusive,
    Expression<bool>? serviceEnabled,
    Expression<double>? serviceRate,
    Expression<int>? roundingUnit,
    Expression<double>? cashierMaxDiscountPct,
    Expression<int>? cashDiffAlertThreshold,
    Expression<double>? lowStockThreshold,
    Expression<String>? txNotifMode,
    Expression<int>? txNotifMinAmount,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (storeId != null) 'store_id': storeId,
      if (enableTablesOrderType != null)
        'enable_tables_order_type': enableTablesOrderType,
      if (enableKitchenReceipt != null)
        'enable_kitchen_receipt': enableKitchenReceipt,
      if (enableReservations != null) 'enable_reservations': enableReservations,
      if (storeQrisImageUrl != null) 'store_qris_image_url': storeQrisImageUrl,
      if (localQrisPath != null) 'local_qris_path': localQrisPath,
      if (timezone != null) 'timezone': timezone,
      if (taxEnabled != null) 'tax_enabled': taxEnabled,
      if (taxRate != null) 'tax_rate': taxRate,
      if (taxInclusive != null) 'tax_inclusive': taxInclusive,
      if (serviceEnabled != null) 'service_enabled': serviceEnabled,
      if (serviceRate != null) 'service_rate': serviceRate,
      if (roundingUnit != null) 'rounding_unit': roundingUnit,
      if (cashierMaxDiscountPct != null)
        'cashier_max_discount_pct': cashierMaxDiscountPct,
      if (cashDiffAlertThreshold != null)
        'cash_diff_alert_threshold': cashDiffAlertThreshold,
      if (lowStockThreshold != null) 'low_stock_threshold': lowStockThreshold,
      if (txNotifMode != null) 'tx_notif_mode': txNotifMode,
      if (txNotifMinAmount != null) 'tx_notif_min_amount': txNotifMinAmount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreSettingsLocalCompanion copyWith({
    Value<String>? storeId,
    Value<bool>? enableTablesOrderType,
    Value<bool>? enableKitchenReceipt,
    Value<bool>? enableReservations,
    Value<String?>? storeQrisImageUrl,
    Value<String?>? localQrisPath,
    Value<String>? timezone,
    Value<bool>? taxEnabled,
    Value<double>? taxRate,
    Value<bool>? taxInclusive,
    Value<bool>? serviceEnabled,
    Value<double>? serviceRate,
    Value<int>? roundingUnit,
    Value<double>? cashierMaxDiscountPct,
    Value<int>? cashDiffAlertThreshold,
    Value<double>? lowStockThreshold,
    Value<String>? txNotifMode,
    Value<int>? txNotifMinAmount,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return StoreSettingsLocalCompanion(
      storeId: storeId ?? this.storeId,
      enableTablesOrderType:
          enableTablesOrderType ?? this.enableTablesOrderType,
      enableKitchenReceipt: enableKitchenReceipt ?? this.enableKitchenReceipt,
      enableReservations: enableReservations ?? this.enableReservations,
      storeQrisImageUrl: storeQrisImageUrl ?? this.storeQrisImageUrl,
      localQrisPath: localQrisPath ?? this.localQrisPath,
      timezone: timezone ?? this.timezone,
      taxEnabled: taxEnabled ?? this.taxEnabled,
      taxRate: taxRate ?? this.taxRate,
      taxInclusive: taxInclusive ?? this.taxInclusive,
      serviceEnabled: serviceEnabled ?? this.serviceEnabled,
      serviceRate: serviceRate ?? this.serviceRate,
      roundingUnit: roundingUnit ?? this.roundingUnit,
      cashierMaxDiscountPct:
          cashierMaxDiscountPct ?? this.cashierMaxDiscountPct,
      cashDiffAlertThreshold:
          cashDiffAlertThreshold ?? this.cashDiffAlertThreshold,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      txNotifMode: txNotifMode ?? this.txNotifMode,
      txNotifMinAmount: txNotifMinAmount ?? this.txNotifMinAmount,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (enableTablesOrderType.present) {
      map['enable_tables_order_type'] = Variable<bool>(
        enableTablesOrderType.value,
      );
    }
    if (enableKitchenReceipt.present) {
      map['enable_kitchen_receipt'] = Variable<bool>(
        enableKitchenReceipt.value,
      );
    }
    if (enableReservations.present) {
      map['enable_reservations'] = Variable<bool>(enableReservations.value);
    }
    if (storeQrisImageUrl.present) {
      map['store_qris_image_url'] = Variable<String>(storeQrisImageUrl.value);
    }
    if (localQrisPath.present) {
      map['local_qris_path'] = Variable<String>(localQrisPath.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (taxEnabled.present) {
      map['tax_enabled'] = Variable<bool>(taxEnabled.value);
    }
    if (taxRate.present) {
      map['tax_rate'] = Variable<double>(taxRate.value);
    }
    if (taxInclusive.present) {
      map['tax_inclusive'] = Variable<bool>(taxInclusive.value);
    }
    if (serviceEnabled.present) {
      map['service_enabled'] = Variable<bool>(serviceEnabled.value);
    }
    if (serviceRate.present) {
      map['service_rate'] = Variable<double>(serviceRate.value);
    }
    if (roundingUnit.present) {
      map['rounding_unit'] = Variable<int>(roundingUnit.value);
    }
    if (cashierMaxDiscountPct.present) {
      map['cashier_max_discount_pct'] = Variable<double>(
        cashierMaxDiscountPct.value,
      );
    }
    if (cashDiffAlertThreshold.present) {
      map['cash_diff_alert_threshold'] = Variable<int>(
        cashDiffAlertThreshold.value,
      );
    }
    if (lowStockThreshold.present) {
      map['low_stock_threshold'] = Variable<double>(lowStockThreshold.value);
    }
    if (txNotifMode.present) {
      map['tx_notif_mode'] = Variable<String>(txNotifMode.value);
    }
    if (txNotifMinAmount.present) {
      map['tx_notif_min_amount'] = Variable<int>(txNotifMinAmount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreSettingsLocalCompanion(')
          ..write('storeId: $storeId, ')
          ..write('enableTablesOrderType: $enableTablesOrderType, ')
          ..write('enableKitchenReceipt: $enableKitchenReceipt, ')
          ..write('enableReservations: $enableReservations, ')
          ..write('storeQrisImageUrl: $storeQrisImageUrl, ')
          ..write('localQrisPath: $localQrisPath, ')
          ..write('timezone: $timezone, ')
          ..write('taxEnabled: $taxEnabled, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxInclusive: $taxInclusive, ')
          ..write('serviceEnabled: $serviceEnabled, ')
          ..write('serviceRate: $serviceRate, ')
          ..write('roundingUnit: $roundingUnit, ')
          ..write('cashierMaxDiscountPct: $cashierMaxDiscountPct, ')
          ..write('cashDiffAlertThreshold: $cashDiffAlertThreshold, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('txNotifMode: $txNotifMode, ')
          ..write('txNotifMinAmount: $txNotifMinAmount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceiptSettingsLocalTable extends ReceiptSettingsLocal
    with TableInfo<$ReceiptSettingsLocalTable, ReceiptSettingsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptSettingsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoUrlMeta = const VerificationMeta(
    'logoUrl',
  );
  @override
  late final GeneratedColumn<String> logoUrl = GeneratedColumn<String>(
    'logo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localLogoPathMeta = const VerificationMeta(
    'localLogoPath',
  );
  @override
  late final GeneratedColumn<String> localLogoPath = GeneratedColumn<String>(
    'local_logo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headerStoreNameMeta = const VerificationMeta(
    'headerStoreName',
  );
  @override
  late final GeneratedColumn<String> headerStoreName = GeneratedColumn<String>(
    'header_store_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _footerTextMeta = const VerificationMeta(
    'footerText',
  );
  @override
  late final GeneratedColumn<String> footerText = GeneratedColumn<String>(
    'footer_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showCashierNameMeta = const VerificationMeta(
    'showCashierName',
  );
  @override
  late final GeneratedColumn<bool> showCashierName = GeneratedColumn<bool>(
    'show_cashier_name',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_cashier_name" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showTableNumberMeta = const VerificationMeta(
    'showTableNumber',
  );
  @override
  late final GeneratedColumn<bool> showTableNumber = GeneratedColumn<bool>(
    'show_table_number',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_table_number" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showOrderTypeMeta = const VerificationMeta(
    'showOrderType',
  );
  @override
  late final GeneratedColumn<bool> showOrderType = GeneratedColumn<bool>(
    'show_order_type',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_order_type" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showCustomerNameMeta = const VerificationMeta(
    'showCustomerName',
  );
  @override
  late final GeneratedColumn<bool> showCustomerName = GeneratedColumn<bool>(
    'show_customer_name',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_customer_name" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showTaxDetailMeta = const VerificationMeta(
    'showTaxDetail',
  );
  @override
  late final GeneratedColumn<bool> showTaxDetail = GeneratedColumn<bool>(
    'show_tax_detail',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_tax_detail" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    storeId,
    logoUrl,
    localLogoPath,
    headerStoreName,
    address,
    phone,
    footerText,
    showCashierName,
    showTableNumber,
    showOrderType,
    showCustomerName,
    showTaxDetail,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptSettingsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('logo_url')) {
      context.handle(
        _logoUrlMeta,
        logoUrl.isAcceptableOrUnknown(data['logo_url']!, _logoUrlMeta),
      );
    }
    if (data.containsKey('local_logo_path')) {
      context.handle(
        _localLogoPathMeta,
        localLogoPath.isAcceptableOrUnknown(
          data['local_logo_path']!,
          _localLogoPathMeta,
        ),
      );
    }
    if (data.containsKey('header_store_name')) {
      context.handle(
        _headerStoreNameMeta,
        headerStoreName.isAcceptableOrUnknown(
          data['header_store_name']!,
          _headerStoreNameMeta,
        ),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('footer_text')) {
      context.handle(
        _footerTextMeta,
        footerText.isAcceptableOrUnknown(data['footer_text']!, _footerTextMeta),
      );
    }
    if (data.containsKey('show_cashier_name')) {
      context.handle(
        _showCashierNameMeta,
        showCashierName.isAcceptableOrUnknown(
          data['show_cashier_name']!,
          _showCashierNameMeta,
        ),
      );
    }
    if (data.containsKey('show_table_number')) {
      context.handle(
        _showTableNumberMeta,
        showTableNumber.isAcceptableOrUnknown(
          data['show_table_number']!,
          _showTableNumberMeta,
        ),
      );
    }
    if (data.containsKey('show_order_type')) {
      context.handle(
        _showOrderTypeMeta,
        showOrderType.isAcceptableOrUnknown(
          data['show_order_type']!,
          _showOrderTypeMeta,
        ),
      );
    }
    if (data.containsKey('show_customer_name')) {
      context.handle(
        _showCustomerNameMeta,
        showCustomerName.isAcceptableOrUnknown(
          data['show_customer_name']!,
          _showCustomerNameMeta,
        ),
      );
    }
    if (data.containsKey('show_tax_detail')) {
      context.handle(
        _showTaxDetailMeta,
        showTaxDetail.isAcceptableOrUnknown(
          data['show_tax_detail']!,
          _showTaxDetailMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storeId};
  @override
  ReceiptSettingsLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptSettingsLocalData(
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      logoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo_url'],
      ),
      localLogoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_logo_path'],
      ),
      headerStoreName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header_store_name'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      footerText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}footer_text'],
      ),
      showCashierName: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_cashier_name'],
      )!,
      showTableNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_table_number'],
      )!,
      showOrderType: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_order_type'],
      )!,
      showCustomerName: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_customer_name'],
      )!,
      showTaxDetail: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_tax_detail'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReceiptSettingsLocalTable createAlias(String alias) {
    return $ReceiptSettingsLocalTable(attachedDatabase, alias);
  }
}

class ReceiptSettingsLocalData extends DataClass
    implements Insertable<ReceiptSettingsLocalData> {
  final String storeId;
  final String? logoUrl;
  final String? localLogoPath;
  final String? headerStoreName;
  final String? address;
  final String? phone;
  final String? footerText;
  final bool showCashierName;
  final bool showTableNumber;
  final bool showOrderType;
  final bool showCustomerName;
  final bool showTaxDetail;
  final DateTime updatedAt;
  const ReceiptSettingsLocalData({
    required this.storeId,
    this.logoUrl,
    this.localLogoPath,
    this.headerStoreName,
    this.address,
    this.phone,
    this.footerText,
    required this.showCashierName,
    required this.showTableNumber,
    required this.showOrderType,
    required this.showCustomerName,
    required this.showTaxDetail,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['store_id'] = Variable<String>(storeId);
    if (!nullToAbsent || logoUrl != null) {
      map['logo_url'] = Variable<String>(logoUrl);
    }
    if (!nullToAbsent || localLogoPath != null) {
      map['local_logo_path'] = Variable<String>(localLogoPath);
    }
    if (!nullToAbsent || headerStoreName != null) {
      map['header_store_name'] = Variable<String>(headerStoreName);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || footerText != null) {
      map['footer_text'] = Variable<String>(footerText);
    }
    map['show_cashier_name'] = Variable<bool>(showCashierName);
    map['show_table_number'] = Variable<bool>(showTableNumber);
    map['show_order_type'] = Variable<bool>(showOrderType);
    map['show_customer_name'] = Variable<bool>(showCustomerName);
    map['show_tax_detail'] = Variable<bool>(showTaxDetail);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReceiptSettingsLocalCompanion toCompanion(bool nullToAbsent) {
    return ReceiptSettingsLocalCompanion(
      storeId: Value(storeId),
      logoUrl: logoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(logoUrl),
      localLogoPath: localLogoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localLogoPath),
      headerStoreName: headerStoreName == null && nullToAbsent
          ? const Value.absent()
          : Value(headerStoreName),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      footerText: footerText == null && nullToAbsent
          ? const Value.absent()
          : Value(footerText),
      showCashierName: Value(showCashierName),
      showTableNumber: Value(showTableNumber),
      showOrderType: Value(showOrderType),
      showCustomerName: Value(showCustomerName),
      showTaxDetail: Value(showTaxDetail),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReceiptSettingsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptSettingsLocalData(
      storeId: serializer.fromJson<String>(json['storeId']),
      logoUrl: serializer.fromJson<String?>(json['logoUrl']),
      localLogoPath: serializer.fromJson<String?>(json['localLogoPath']),
      headerStoreName: serializer.fromJson<String?>(json['headerStoreName']),
      address: serializer.fromJson<String?>(json['address']),
      phone: serializer.fromJson<String?>(json['phone']),
      footerText: serializer.fromJson<String?>(json['footerText']),
      showCashierName: serializer.fromJson<bool>(json['showCashierName']),
      showTableNumber: serializer.fromJson<bool>(json['showTableNumber']),
      showOrderType: serializer.fromJson<bool>(json['showOrderType']),
      showCustomerName: serializer.fromJson<bool>(json['showCustomerName']),
      showTaxDetail: serializer.fromJson<bool>(json['showTaxDetail']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'storeId': serializer.toJson<String>(storeId),
      'logoUrl': serializer.toJson<String?>(logoUrl),
      'localLogoPath': serializer.toJson<String?>(localLogoPath),
      'headerStoreName': serializer.toJson<String?>(headerStoreName),
      'address': serializer.toJson<String?>(address),
      'phone': serializer.toJson<String?>(phone),
      'footerText': serializer.toJson<String?>(footerText),
      'showCashierName': serializer.toJson<bool>(showCashierName),
      'showTableNumber': serializer.toJson<bool>(showTableNumber),
      'showOrderType': serializer.toJson<bool>(showOrderType),
      'showCustomerName': serializer.toJson<bool>(showCustomerName),
      'showTaxDetail': serializer.toJson<bool>(showTaxDetail),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReceiptSettingsLocalData copyWith({
    String? storeId,
    Value<String?> logoUrl = const Value.absent(),
    Value<String?> localLogoPath = const Value.absent(),
    Value<String?> headerStoreName = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> footerText = const Value.absent(),
    bool? showCashierName,
    bool? showTableNumber,
    bool? showOrderType,
    bool? showCustomerName,
    bool? showTaxDetail,
    DateTime? updatedAt,
  }) => ReceiptSettingsLocalData(
    storeId: storeId ?? this.storeId,
    logoUrl: logoUrl.present ? logoUrl.value : this.logoUrl,
    localLogoPath: localLogoPath.present
        ? localLogoPath.value
        : this.localLogoPath,
    headerStoreName: headerStoreName.present
        ? headerStoreName.value
        : this.headerStoreName,
    address: address.present ? address.value : this.address,
    phone: phone.present ? phone.value : this.phone,
    footerText: footerText.present ? footerText.value : this.footerText,
    showCashierName: showCashierName ?? this.showCashierName,
    showTableNumber: showTableNumber ?? this.showTableNumber,
    showOrderType: showOrderType ?? this.showOrderType,
    showCustomerName: showCustomerName ?? this.showCustomerName,
    showTaxDetail: showTaxDetail ?? this.showTaxDetail,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReceiptSettingsLocalData copyWithCompanion(
    ReceiptSettingsLocalCompanion data,
  ) {
    return ReceiptSettingsLocalData(
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      logoUrl: data.logoUrl.present ? data.logoUrl.value : this.logoUrl,
      localLogoPath: data.localLogoPath.present
          ? data.localLogoPath.value
          : this.localLogoPath,
      headerStoreName: data.headerStoreName.present
          ? data.headerStoreName.value
          : this.headerStoreName,
      address: data.address.present ? data.address.value : this.address,
      phone: data.phone.present ? data.phone.value : this.phone,
      footerText: data.footerText.present
          ? data.footerText.value
          : this.footerText,
      showCashierName: data.showCashierName.present
          ? data.showCashierName.value
          : this.showCashierName,
      showTableNumber: data.showTableNumber.present
          ? data.showTableNumber.value
          : this.showTableNumber,
      showOrderType: data.showOrderType.present
          ? data.showOrderType.value
          : this.showOrderType,
      showCustomerName: data.showCustomerName.present
          ? data.showCustomerName.value
          : this.showCustomerName,
      showTaxDetail: data.showTaxDetail.present
          ? data.showTaxDetail.value
          : this.showTaxDetail,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptSettingsLocalData(')
          ..write('storeId: $storeId, ')
          ..write('logoUrl: $logoUrl, ')
          ..write('localLogoPath: $localLogoPath, ')
          ..write('headerStoreName: $headerStoreName, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('footerText: $footerText, ')
          ..write('showCashierName: $showCashierName, ')
          ..write('showTableNumber: $showTableNumber, ')
          ..write('showOrderType: $showOrderType, ')
          ..write('showCustomerName: $showCustomerName, ')
          ..write('showTaxDetail: $showTaxDetail, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    storeId,
    logoUrl,
    localLogoPath,
    headerStoreName,
    address,
    phone,
    footerText,
    showCashierName,
    showTableNumber,
    showOrderType,
    showCustomerName,
    showTaxDetail,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptSettingsLocalData &&
          other.storeId == this.storeId &&
          other.logoUrl == this.logoUrl &&
          other.localLogoPath == this.localLogoPath &&
          other.headerStoreName == this.headerStoreName &&
          other.address == this.address &&
          other.phone == this.phone &&
          other.footerText == this.footerText &&
          other.showCashierName == this.showCashierName &&
          other.showTableNumber == this.showTableNumber &&
          other.showOrderType == this.showOrderType &&
          other.showCustomerName == this.showCustomerName &&
          other.showTaxDetail == this.showTaxDetail &&
          other.updatedAt == this.updatedAt);
}

class ReceiptSettingsLocalCompanion
    extends UpdateCompanion<ReceiptSettingsLocalData> {
  final Value<String> storeId;
  final Value<String?> logoUrl;
  final Value<String?> localLogoPath;
  final Value<String?> headerStoreName;
  final Value<String?> address;
  final Value<String?> phone;
  final Value<String?> footerText;
  final Value<bool> showCashierName;
  final Value<bool> showTableNumber;
  final Value<bool> showOrderType;
  final Value<bool> showCustomerName;
  final Value<bool> showTaxDetail;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReceiptSettingsLocalCompanion({
    this.storeId = const Value.absent(),
    this.logoUrl = const Value.absent(),
    this.localLogoPath = const Value.absent(),
    this.headerStoreName = const Value.absent(),
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.footerText = const Value.absent(),
    this.showCashierName = const Value.absent(),
    this.showTableNumber = const Value.absent(),
    this.showOrderType = const Value.absent(),
    this.showCustomerName = const Value.absent(),
    this.showTaxDetail = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptSettingsLocalCompanion.insert({
    required String storeId,
    this.logoUrl = const Value.absent(),
    this.localLogoPath = const Value.absent(),
    this.headerStoreName = const Value.absent(),
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.footerText = const Value.absent(),
    this.showCashierName = const Value.absent(),
    this.showTableNumber = const Value.absent(),
    this.showOrderType = const Value.absent(),
    this.showCustomerName = const Value.absent(),
    this.showTaxDetail = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : storeId = Value(storeId),
       updatedAt = Value(updatedAt);
  static Insertable<ReceiptSettingsLocalData> custom({
    Expression<String>? storeId,
    Expression<String>? logoUrl,
    Expression<String>? localLogoPath,
    Expression<String>? headerStoreName,
    Expression<String>? address,
    Expression<String>? phone,
    Expression<String>? footerText,
    Expression<bool>? showCashierName,
    Expression<bool>? showTableNumber,
    Expression<bool>? showOrderType,
    Expression<bool>? showCustomerName,
    Expression<bool>? showTaxDetail,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (storeId != null) 'store_id': storeId,
      if (logoUrl != null) 'logo_url': logoUrl,
      if (localLogoPath != null) 'local_logo_path': localLogoPath,
      if (headerStoreName != null) 'header_store_name': headerStoreName,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (footerText != null) 'footer_text': footerText,
      if (showCashierName != null) 'show_cashier_name': showCashierName,
      if (showTableNumber != null) 'show_table_number': showTableNumber,
      if (showOrderType != null) 'show_order_type': showOrderType,
      if (showCustomerName != null) 'show_customer_name': showCustomerName,
      if (showTaxDetail != null) 'show_tax_detail': showTaxDetail,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptSettingsLocalCompanion copyWith({
    Value<String>? storeId,
    Value<String?>? logoUrl,
    Value<String?>? localLogoPath,
    Value<String?>? headerStoreName,
    Value<String?>? address,
    Value<String?>? phone,
    Value<String?>? footerText,
    Value<bool>? showCashierName,
    Value<bool>? showTableNumber,
    Value<bool>? showOrderType,
    Value<bool>? showCustomerName,
    Value<bool>? showTaxDetail,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReceiptSettingsLocalCompanion(
      storeId: storeId ?? this.storeId,
      logoUrl: logoUrl ?? this.logoUrl,
      localLogoPath: localLogoPath ?? this.localLogoPath,
      headerStoreName: headerStoreName ?? this.headerStoreName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      footerText: footerText ?? this.footerText,
      showCashierName: showCashierName ?? this.showCashierName,
      showTableNumber: showTableNumber ?? this.showTableNumber,
      showOrderType: showOrderType ?? this.showOrderType,
      showCustomerName: showCustomerName ?? this.showCustomerName,
      showTaxDetail: showTaxDetail ?? this.showTaxDetail,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (logoUrl.present) {
      map['logo_url'] = Variable<String>(logoUrl.value);
    }
    if (localLogoPath.present) {
      map['local_logo_path'] = Variable<String>(localLogoPath.value);
    }
    if (headerStoreName.present) {
      map['header_store_name'] = Variable<String>(headerStoreName.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (footerText.present) {
      map['footer_text'] = Variable<String>(footerText.value);
    }
    if (showCashierName.present) {
      map['show_cashier_name'] = Variable<bool>(showCashierName.value);
    }
    if (showTableNumber.present) {
      map['show_table_number'] = Variable<bool>(showTableNumber.value);
    }
    if (showOrderType.present) {
      map['show_order_type'] = Variable<bool>(showOrderType.value);
    }
    if (showCustomerName.present) {
      map['show_customer_name'] = Variable<bool>(showCustomerName.value);
    }
    if (showTaxDetail.present) {
      map['show_tax_detail'] = Variable<bool>(showTaxDetail.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptSettingsLocalCompanion(')
          ..write('storeId: $storeId, ')
          ..write('logoUrl: $logoUrl, ')
          ..write('localLogoPath: $localLogoPath, ')
          ..write('headerStoreName: $headerStoreName, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('footerText: $footerText, ')
          ..write('showCashierName: $showCashierName, ')
          ..write('showTableNumber: $showTableNumber, ')
          ..write('showOrderType: $showOrderType, ')
          ..write('showCustomerName: $showCustomerName, ')
          ..write('showTaxDetail: $showTaxDetail, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrintLogsTable extends PrintLogs
    with TableInfo<$PrintLogsTable, PrintLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrintLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _printTypeMeta = const VerificationMeta(
    'printType',
  );
  @override
  late final GeneratedColumn<String> printType = GeneratedColumn<String>(
    'print_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _copyNumberMeta = const VerificationMeta(
    'copyNumber',
  );
  @override
  late final GeneratedColumn<int> copyNumber = GeneratedColumn<int>(
    'copy_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
    storeId,
    orderId,
    shiftId,
    userId,
    deviceId,
    printType,
    copyNumber,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'print_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrintLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('print_type')) {
      context.handle(
        _printTypeMeta,
        printType.isAcceptableOrUnknown(data['print_type']!, _printTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_printTypeMeta);
    }
    if (data.containsKey('copy_number')) {
      context.handle(
        _copyNumberMeta,
        copyNumber.isAcceptableOrUnknown(data['copy_number']!, _copyNumberMeta),
      );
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
  PrintLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrintLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      ),
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      printType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}print_type'],
      )!,
      copyNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}copy_number'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PrintLogsTable createAlias(String alias) {
    return $PrintLogsTable(attachedDatabase, alias);
  }
}

class PrintLog extends DataClass implements Insertable<PrintLog> {
  final String id;
  final String storeId;
  final String? orderId;
  final String? shiftId;
  final String userId;
  final String? deviceId;
  final String printType;
  final int copyNumber;
  final DateTime createdAt;
  const PrintLog({
    required this.id,
    required this.storeId,
    this.orderId,
    this.shiftId,
    required this.userId,
    this.deviceId,
    required this.printType,
    required this.copyNumber,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<String>(orderId);
    }
    if (!nullToAbsent || shiftId != null) {
      map['shift_id'] = Variable<String>(shiftId);
    }
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    map['print_type'] = Variable<String>(printType);
    map['copy_number'] = Variable<int>(copyNumber);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PrintLogsCompanion toCompanion(bool nullToAbsent) {
    return PrintLogsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      shiftId: shiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftId),
      userId: Value(userId),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      printType: Value(printType),
      copyNumber: Value(copyNumber),
      createdAt: Value(createdAt),
    );
  }

  factory PrintLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrintLog(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      orderId: serializer.fromJson<String?>(json['orderId']),
      shiftId: serializer.fromJson<String?>(json['shiftId']),
      userId: serializer.fromJson<String>(json['userId']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      printType: serializer.fromJson<String>(json['printType']),
      copyNumber: serializer.fromJson<int>(json['copyNumber']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'orderId': serializer.toJson<String?>(orderId),
      'shiftId': serializer.toJson<String?>(shiftId),
      'userId': serializer.toJson<String>(userId),
      'deviceId': serializer.toJson<String?>(deviceId),
      'printType': serializer.toJson<String>(printType),
      'copyNumber': serializer.toJson<int>(copyNumber),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PrintLog copyWith({
    String? id,
    String? storeId,
    Value<String?> orderId = const Value.absent(),
    Value<String?> shiftId = const Value.absent(),
    String? userId,
    Value<String?> deviceId = const Value.absent(),
    String? printType,
    int? copyNumber,
    DateTime? createdAt,
  }) => PrintLog(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    orderId: orderId.present ? orderId.value : this.orderId,
    shiftId: shiftId.present ? shiftId.value : this.shiftId,
    userId: userId ?? this.userId,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    printType: printType ?? this.printType,
    copyNumber: copyNumber ?? this.copyNumber,
    createdAt: createdAt ?? this.createdAt,
  );
  PrintLog copyWithCompanion(PrintLogsCompanion data) {
    return PrintLog(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      userId: data.userId.present ? data.userId.value : this.userId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      printType: data.printType.present ? data.printType.value : this.printType,
      copyNumber: data.copyNumber.present
          ? data.copyNumber.value
          : this.copyNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrintLog(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('shiftId: $shiftId, ')
          ..write('userId: $userId, ')
          ..write('deviceId: $deviceId, ')
          ..write('printType: $printType, ')
          ..write('copyNumber: $copyNumber, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    orderId,
    shiftId,
    userId,
    deviceId,
    printType,
    copyNumber,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrintLog &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.orderId == this.orderId &&
          other.shiftId == this.shiftId &&
          other.userId == this.userId &&
          other.deviceId == this.deviceId &&
          other.printType == this.printType &&
          other.copyNumber == this.copyNumber &&
          other.createdAt == this.createdAt);
}

class PrintLogsCompanion extends UpdateCompanion<PrintLog> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String?> orderId;
  final Value<String?> shiftId;
  final Value<String> userId;
  final Value<String?> deviceId;
  final Value<String> printType;
  final Value<int> copyNumber;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PrintLogsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.userId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.printType = const Value.absent(),
    this.copyNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrintLogsCompanion.insert({
    required String id,
    required String storeId,
    this.orderId = const Value.absent(),
    this.shiftId = const Value.absent(),
    required String userId,
    this.deviceId = const Value.absent(),
    required String printType,
    this.copyNumber = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       userId = Value(userId),
       printType = Value(printType),
       createdAt = Value(createdAt);
  static Insertable<PrintLog> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? orderId,
    Expression<String>? shiftId,
    Expression<String>? userId,
    Expression<String>? deviceId,
    Expression<String>? printType,
    Expression<int>? copyNumber,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (orderId != null) 'order_id': orderId,
      if (shiftId != null) 'shift_id': shiftId,
      if (userId != null) 'user_id': userId,
      if (deviceId != null) 'device_id': deviceId,
      if (printType != null) 'print_type': printType,
      if (copyNumber != null) 'copy_number': copyNumber,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrintLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String?>? orderId,
    Value<String?>? shiftId,
    Value<String>? userId,
    Value<String?>? deviceId,
    Value<String>? printType,
    Value<int>? copyNumber,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PrintLogsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      orderId: orderId ?? this.orderId,
      shiftId: shiftId ?? this.shiftId,
      userId: userId ?? this.userId,
      deviceId: deviceId ?? this.deviceId,
      printType: printType ?? this.printType,
      copyNumber: copyNumber ?? this.copyNumber,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (printType.present) {
      map['print_type'] = Variable<String>(printType.value);
    }
    if (copyNumber.present) {
      map['copy_number'] = Variable<int>(copyNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintLogsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('orderId: $orderId, ')
          ..write('shiftId: $shiftId, ')
          ..write('userId: $userId, ')
          ..write('deviceId: $deviceId, ')
          ..write('printType: $printType, ')
          ..write('copyNumber: $copyNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endpointMeta = const VerificationMeta(
    'endpoint',
  );
  @override
  late final GeneratedColumn<String> endpoint = GeneratedColumn<String>(
    'endpoint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientUpdatedAtMeta = const VerificationMeta(
    'clientUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdatedAt =
      GeneratedColumn<DateTime>(
        'client_updated_at',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _approvalActionMeta = const VerificationMeta(
    'approvalAction',
  );
  @override
  late final GeneratedColumn<String> approvalAction = GeneratedColumn<String>(
    'approval_action',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    mutationId,
    kind,
    entityType,
    entityId,
    action,
    endpoint,
    method,
    payloadJson,
    clientUpdatedAt,
    status,
    approvalAction,
    errorCode,
    errorMessage,
    retryCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('endpoint')) {
      context.handle(
        _endpointMeta,
        endpoint.isAcceptableOrUnknown(data['endpoint']!, _endpointMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('client_updated_at')) {
      context.handle(
        _clientUpdatedAtMeta,
        clientUpdatedAt.isAcceptableOrUnknown(
          data['client_updated_at']!,
          _clientUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('approval_action')) {
      context.handle(
        _approvalActionMeta,
        approvalAction.isAcceptableOrUnknown(
          data['approval_action']!,
          _approvalActionMeta,
        ),
      );
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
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
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      endpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endpoint'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      clientUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      approvalAction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approval_action'],
      ),
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final int id;
  final String mutationId;
  final String kind;
  final String entityType;
  final String entityId;
  final String action;
  final String? endpoint;
  final String? method;
  final String payloadJson;
  final DateTime clientUpdatedAt;
  final String status;
  final String? approvalAction;
  final String? errorCode;
  final String? errorMessage;
  final int retryCount;
  final DateTime createdAt;
  const SyncOutboxData({
    required this.id,
    required this.mutationId,
    required this.kind,
    required this.entityType,
    required this.entityId,
    required this.action,
    this.endpoint,
    this.method,
    required this.payloadJson,
    required this.clientUpdatedAt,
    required this.status,
    this.approvalAction,
    this.errorCode,
    this.errorMessage,
    required this.retryCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mutation_id'] = Variable<String>(mutationId);
    map['kind'] = Variable<String>(kind);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || endpoint != null) {
      map['endpoint'] = Variable<String>(endpoint);
    }
    if (!nullToAbsent || method != null) {
      map['method'] = Variable<String>(method);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || approvalAction != null) {
      map['approval_action'] = Variable<String>(approvalAction);
    }
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      mutationId: Value(mutationId),
      kind: Value(kind),
      entityType: Value(entityType),
      entityId: Value(entityId),
      action: Value(action),
      endpoint: endpoint == null && nullToAbsent
          ? const Value.absent()
          : Value(endpoint),
      method: method == null && nullToAbsent
          ? const Value.absent()
          : Value(method),
      payloadJson: Value(payloadJson),
      clientUpdatedAt: Value(clientUpdatedAt),
      status: Value(status),
      approvalAction: approvalAction == null && nullToAbsent
          ? const Value.absent()
          : Value(approvalAction),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<int>(json['id']),
      mutationId: serializer.fromJson<String>(json['mutationId']),
      kind: serializer.fromJson<String>(json['kind']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      action: serializer.fromJson<String>(json['action']),
      endpoint: serializer.fromJson<String?>(json['endpoint']),
      method: serializer.fromJson<String?>(json['method']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      clientUpdatedAt: serializer.fromJson<DateTime>(json['clientUpdatedAt']),
      status: serializer.fromJson<String>(json['status']),
      approvalAction: serializer.fromJson<String?>(json['approvalAction']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mutationId': serializer.toJson<String>(mutationId),
      'kind': serializer.toJson<String>(kind),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'action': serializer.toJson<String>(action),
      'endpoint': serializer.toJson<String?>(endpoint),
      'method': serializer.toJson<String?>(method),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'clientUpdatedAt': serializer.toJson<DateTime>(clientUpdatedAt),
      'status': serializer.toJson<String>(status),
      'approvalAction': serializer.toJson<String?>(approvalAction),
      'errorCode': serializer.toJson<String?>(errorCode),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncOutboxData copyWith({
    int? id,
    String? mutationId,
    String? kind,
    String? entityType,
    String? entityId,
    String? action,
    Value<String?> endpoint = const Value.absent(),
    Value<String?> method = const Value.absent(),
    String? payloadJson,
    DateTime? clientUpdatedAt,
    String? status,
    Value<String?> approvalAction = const Value.absent(),
    Value<String?> errorCode = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    int? retryCount,
    DateTime? createdAt,
  }) => SyncOutboxData(
    id: id ?? this.id,
    mutationId: mutationId ?? this.mutationId,
    kind: kind ?? this.kind,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    action: action ?? this.action,
    endpoint: endpoint.present ? endpoint.value : this.endpoint,
    method: method.present ? method.value : this.method,
    payloadJson: payloadJson ?? this.payloadJson,
    clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
    status: status ?? this.status,
    approvalAction: approvalAction.present
        ? approvalAction.value
        : this.approvalAction,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    retryCount: retryCount ?? this.retryCount,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      kind: data.kind.present ? data.kind.value : this.kind,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      endpoint: data.endpoint.present ? data.endpoint.value : this.endpoint,
      method: data.method.present ? data.method.value : this.method,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      clientUpdatedAt: data.clientUpdatedAt.present
          ? data.clientUpdatedAt.value
          : this.clientUpdatedAt,
      status: data.status.present ? data.status.value : this.status,
      approvalAction: data.approvalAction.present
          ? data.approvalAction.value
          : this.approvalAction,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('kind: $kind, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('endpoint: $endpoint, ')
          ..write('method: $method, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('status: $status, ')
          ..write('approvalAction: $approvalAction, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mutationId,
    kind,
    entityType,
    entityId,
    action,
    endpoint,
    method,
    payloadJson,
    clientUpdatedAt,
    status,
    approvalAction,
    errorCode,
    errorMessage,
    retryCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.mutationId == this.mutationId &&
          other.kind == this.kind &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.endpoint == this.endpoint &&
          other.method == this.method &&
          other.payloadJson == this.payloadJson &&
          other.clientUpdatedAt == this.clientUpdatedAt &&
          other.status == this.status &&
          other.approvalAction == this.approvalAction &&
          other.errorCode == this.errorCode &&
          other.errorMessage == this.errorMessage &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<int> id;
  final Value<String> mutationId;
  final Value<String> kind;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> action;
  final Value<String?> endpoint;
  final Value<String?> method;
  final Value<String> payloadJson;
  final Value<DateTime> clientUpdatedAt;
  final Value<String> status;
  final Value<String?> approvalAction;
  final Value<String?> errorCode;
  final Value<String?> errorMessage;
  final Value<int> retryCount;
  final Value<DateTime> createdAt;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.mutationId = const Value.absent(),
    this.kind = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.endpoint = const Value.absent(),
    this.method = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.clientUpdatedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.approvalAction = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String mutationId,
    required String kind,
    required String entityType,
    required String entityId,
    required String action,
    this.endpoint = const Value.absent(),
    this.method = const Value.absent(),
    required String payloadJson,
    required DateTime clientUpdatedAt,
    required String status,
    this.approvalAction = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    required DateTime createdAt,
  }) : mutationId = Value(mutationId),
       kind = Value(kind),
       entityType = Value(entityType),
       entityId = Value(entityId),
       action = Value(action),
       payloadJson = Value(payloadJson),
       clientUpdatedAt = Value(clientUpdatedAt),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxData> custom({
    Expression<int>? id,
    Expression<String>? mutationId,
    Expression<String>? kind,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? action,
    Expression<String>? endpoint,
    Expression<String>? method,
    Expression<String>? payloadJson,
    Expression<DateTime>? clientUpdatedAt,
    Expression<String>? status,
    Expression<String>? approvalAction,
    Expression<String>? errorCode,
    Expression<String>? errorMessage,
    Expression<int>? retryCount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mutationId != null) 'mutation_id': mutationId,
      if (kind != null) 'kind': kind,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (action != null) 'action': action,
      if (endpoint != null) 'endpoint': endpoint,
      if (method != null) 'method': method,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (clientUpdatedAt != null) 'client_updated_at': clientUpdatedAt,
      if (status != null) 'status': status,
      if (approvalAction != null) 'approval_action': approvalAction,
      if (errorCode != null) 'error_code': errorCode,
      if (errorMessage != null) 'error_message': errorMessage,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? mutationId,
    Value<String>? kind,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? action,
    Value<String?>? endpoint,
    Value<String?>? method,
    Value<String>? payloadJson,
    Value<DateTime>? clientUpdatedAt,
    Value<String>? status,
    Value<String?>? approvalAction,
    Value<String?>? errorCode,
    Value<String?>? errorMessage,
    Value<int>? retryCount,
    Value<DateTime>? createdAt,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      mutationId: mutationId ?? this.mutationId,
      kind: kind ?? this.kind,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      endpoint: endpoint ?? this.endpoint,
      method: method ?? this.method,
      payloadJson: payloadJson ?? this.payloadJson,
      clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
      status: status ?? this.status,
      approvalAction: approvalAction ?? this.approvalAction,
      errorCode: errorCode ?? this.errorCode,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (endpoint.present) {
      map['endpoint'] = Variable<String>(endpoint.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (clientUpdatedAt.present) {
      map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (approvalAction.present) {
      map['approval_action'] = Variable<String>(approvalAction.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('kind: $kind, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('endpoint: $endpoint, ')
          ..write('method: $method, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('status: $status, ')
          ..write('approvalAction: $approvalAction, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppPrefsTable extends AppPrefs with TableInfo<$AppPrefsTable, AppPref> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPrefsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_prefs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPref> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPref map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPref(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
    );
  }

  @override
  $AppPrefsTable createAlias(String alias) {
    return $AppPrefsTable(attachedDatabase, alias);
  }
}

class AppPref extends DataClass implements Insertable<AppPref> {
  final String key;
  final String valueJson;
  const AppPref({required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  AppPrefsCompanion toCompanion(bool nullToAbsent) {
    return AppPrefsCompanion(key: Value(key), valueJson: Value(valueJson));
  }

  factory AppPref.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPref(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
    };
  }

  AppPref copyWith({String? key, String? valueJson}) =>
      AppPref(key: key ?? this.key, valueJson: valueJson ?? this.valueJson);
  AppPref copyWithCompanion(AppPrefsCompanion data) {
    return AppPref(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPref(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPref &&
          other.key == this.key &&
          other.valueJson == this.valueJson);
}

class AppPrefsCompanion extends UpdateCompanion<AppPref> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const AppPrefsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPrefsCompanion.insert({
    required String key,
    required String valueJson,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson);
  static Insertable<AppPref> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPrefsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? rowid,
  }) {
    return AppPrefsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPrefsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoresTable stores = $StoresTable(this);
  late final $LocalSessionsTable localSessions = $LocalSessionsTable(this);
  late final $StaffDirectoryTable staffDirectory = $StaffDirectoryTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $VariantGroupsTable variantGroups = $VariantGroupsTable(this);
  late final $VariantOptionsTable variantOptions = $VariantOptionsTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductVariantGroupsTable productVariantGroups =
      $ProductVariantGroupsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $ShiftsTable shifts = $ShiftsTable(this);
  late final $CashMovementsTable cashMovements = $CashMovementsTable(this);
  late final $ReservationsTable reservations = $ReservationsTable(this);
  late final $OrdersTable orders = $OrdersTable(this);
  late final $OrderItemsTable orderItems = $OrderItemsTable(this);
  late final $OrderItemOptionsTable orderItemOptions = $OrderItemOptionsTable(
    this,
  );
  late final $OrderPaymentsTable orderPayments = $OrderPaymentsTable(this);
  late final $CancelRequestsTable cancelRequests = $CancelRequestsTable(this);
  late final $StoreSettingsLocalTable storeSettingsLocal =
      $StoreSettingsLocalTable(this);
  late final $ReceiptSettingsLocalTable receiptSettingsLocal =
      $ReceiptSettingsLocalTable(this);
  late final $PrintLogsTable printLogs = $PrintLogsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $AppPrefsTable appPrefs = $AppPrefsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stores,
    localSessions,
    staffDirectory,
    categories,
    variantGroups,
    variantOptions,
    products,
    productVariantGroups,
    stockMovements,
    shifts,
    cashMovements,
    reservations,
    orders,
    orderItems,
    orderItemOptions,
    orderPayments,
    cancelRequests,
    storeSettingsLocal,
    receiptSettingsLocal,
    printLogs,
    syncOutbox,
    appPrefs,
  ];
}

typedef $$StoresTableCreateCompanionBuilder = StoresCompanion Function({
  required String id,
  required String name,
  Value<String> status,
  Value<DateTime?> deletionRequestedAt,
  Value<DateTime?> deletionScheduledAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$StoresTableUpdateCompanionBuilder = StoresCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> status,
  Value<DateTime?> deletionRequestedAt,
  Value<DateTime?> deletionScheduledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$StoresTableFilterComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletionRequestedAt => $composableBuilder(
    column: $table.deletionRequestedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletionScheduledAt => $composableBuilder(
    column: $table.deletionScheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoresTableOrderingComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletionRequestedAt => $composableBuilder(
    column: $table.deletionRequestedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletionScheduledAt => $composableBuilder(
    column: $table.deletionScheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get deletionRequestedAt => $composableBuilder(
    column: $table.deletionRequestedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletionScheduledAt => $composableBuilder(
    column: $table.deletionScheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoresTable,
          Store,
          $$StoresTableFilterComposer,
          $$StoresTableOrderingComposer,
          $$StoresTableAnnotationComposer,
          $$StoresTableCreateCompanionBuilder,
          $$StoresTableUpdateCompanionBuilder,
          (Store, BaseReferences<_$AppDatabase, $StoresTable, Store>),
          Store,
          PrefetchHooks Function()
        > {
  $$StoresTableTableManager(_$AppDatabase db, $StoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> deletionRequestedAt = const Value.absent(),
                Value<DateTime?> deletionScheduledAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion(
                id: id,
                name: name,
                status: status,
                deletionRequestedAt: deletionRequestedAt,
                deletionScheduledAt: deletionScheduledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> status = const Value.absent(),
                Value<DateTime?> deletionRequestedAt = const Value.absent(),
                Value<DateTime?> deletionScheduledAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion.insert(
                id: id,
                name: name,
                status: status,
                deletionRequestedAt: deletionRequestedAt,
                deletionScheduledAt: deletionScheduledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoresTable, Store>(table),
                  BaseReferences<_$AppDatabase, $StoresTable, Store>(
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

typedef $$StoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoresTable,
      Store,
      $$StoresTableFilterComposer,
      $$StoresTableOrderingComposer,
      $$StoresTableAnnotationComposer,
      $$StoresTableCreateCompanionBuilder,
      $$StoresTableUpdateCompanionBuilder,
      (Store, BaseReferences<_$AppDatabase, $StoresTable, Store>),
      Store,
      PrefetchHooks Function()
    >;
typedef $$LocalSessionsTableCreateCompanionBuilder =
    LocalSessionsCompanion Function({
      Value<String> id,
      Value<String?> activeStoreId,
      Value<String?> activeUserId,
      Value<String?> activeDeviceId,
      Value<String?> activeUserRole,
      Value<String?> activeUserName,
      Value<String?> activeStoreName,
      Value<String?> activeUserEmail,
      Value<String?> subscriptionToken,
      Value<String?> subscriptionPlan,
      Value<String?> subscriptionStatus,
      Value<String?> trialEndsAtIso,
      Value<String?> currentPeriodEndsAtIso,
      Value<String?> graceEndsAtIso,
      Value<String?> storeStatus,
      Value<String?> scheduledDeleteAtIso,
      Value<String?> lastServerTimeIso,
      Value<String?> lastOnlineAtIso,
      Value<String?> lastObservedWallIso,
      Value<int> lastSyncSeq,
      Value<bool> hppHydrated,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$LocalSessionsTableUpdateCompanionBuilder =
    LocalSessionsCompanion Function({
      Value<String> id,
      Value<String?> activeStoreId,
      Value<String?> activeUserId,
      Value<String?> activeDeviceId,
      Value<String?> activeUserRole,
      Value<String?> activeUserName,
      Value<String?> activeStoreName,
      Value<String?> activeUserEmail,
      Value<String?> subscriptionToken,
      Value<String?> subscriptionPlan,
      Value<String?> subscriptionStatus,
      Value<String?> trialEndsAtIso,
      Value<String?> currentPeriodEndsAtIso,
      Value<String?> graceEndsAtIso,
      Value<String?> storeStatus,
      Value<String?> scheduledDeleteAtIso,
      Value<String?> lastServerTimeIso,
      Value<String?> lastOnlineAtIso,
      Value<String?> lastObservedWallIso,
      Value<int> lastSyncSeq,
      Value<bool> hppHydrated,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LocalSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSessionsTable> {
  $$LocalSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeStoreId => $composableBuilder(
    column: $table.activeStoreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeUserId => $composableBuilder(
    column: $table.activeUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeDeviceId => $composableBuilder(
    column: $table.activeDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeUserRole => $composableBuilder(
    column: $table.activeUserRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeUserName => $composableBuilder(
    column: $table.activeUserName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeStoreName => $composableBuilder(
    column: $table.activeStoreName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeUserEmail => $composableBuilder(
    column: $table.activeUserEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subscriptionToken => $composableBuilder(
    column: $table.subscriptionToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subscriptionPlan => $composableBuilder(
    column: $table.subscriptionPlan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subscriptionStatus => $composableBuilder(
    column: $table.subscriptionStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trialEndsAtIso => $composableBuilder(
    column: $table.trialEndsAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentPeriodEndsAtIso => $composableBuilder(
    column: $table.currentPeriodEndsAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get graceEndsAtIso => $composableBuilder(
    column: $table.graceEndsAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeStatus => $composableBuilder(
    column: $table.storeStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduledDeleteAtIso => $composableBuilder(
    column: $table.scheduledDeleteAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastServerTimeIso => $composableBuilder(
    column: $table.lastServerTimeIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastOnlineAtIso => $composableBuilder(
    column: $table.lastOnlineAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastObservedWallIso => $composableBuilder(
    column: $table.lastObservedWallIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncSeq => $composableBuilder(
    column: $table.lastSyncSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hppHydrated => $composableBuilder(
    column: $table.hppHydrated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSessionsTable> {
  $$LocalSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeStoreId => $composableBuilder(
    column: $table.activeStoreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeUserId => $composableBuilder(
    column: $table.activeUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeDeviceId => $composableBuilder(
    column: $table.activeDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeUserRole => $composableBuilder(
    column: $table.activeUserRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeUserName => $composableBuilder(
    column: $table.activeUserName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeStoreName => $composableBuilder(
    column: $table.activeStoreName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeUserEmail => $composableBuilder(
    column: $table.activeUserEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subscriptionToken => $composableBuilder(
    column: $table.subscriptionToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subscriptionPlan => $composableBuilder(
    column: $table.subscriptionPlan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subscriptionStatus => $composableBuilder(
    column: $table.subscriptionStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trialEndsAtIso => $composableBuilder(
    column: $table.trialEndsAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentPeriodEndsAtIso => $composableBuilder(
    column: $table.currentPeriodEndsAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get graceEndsAtIso => $composableBuilder(
    column: $table.graceEndsAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeStatus => $composableBuilder(
    column: $table.storeStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduledDeleteAtIso => $composableBuilder(
    column: $table.scheduledDeleteAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastServerTimeIso => $composableBuilder(
    column: $table.lastServerTimeIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastOnlineAtIso => $composableBuilder(
    column: $table.lastOnlineAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastObservedWallIso => $composableBuilder(
    column: $table.lastObservedWallIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncSeq => $composableBuilder(
    column: $table.lastSyncSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hppHydrated => $composableBuilder(
    column: $table.hppHydrated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSessionsTable> {
  $$LocalSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activeStoreId => $composableBuilder(
    column: $table.activeStoreId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeUserId => $composableBuilder(
    column: $table.activeUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeDeviceId => $composableBuilder(
    column: $table.activeDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeUserRole => $composableBuilder(
    column: $table.activeUserRole,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeUserName => $composableBuilder(
    column: $table.activeUserName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeStoreName => $composableBuilder(
    column: $table.activeStoreName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeUserEmail => $composableBuilder(
    column: $table.activeUserEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subscriptionToken => $composableBuilder(
    column: $table.subscriptionToken,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subscriptionPlan => $composableBuilder(
    column: $table.subscriptionPlan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subscriptionStatus => $composableBuilder(
    column: $table.subscriptionStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trialEndsAtIso => $composableBuilder(
    column: $table.trialEndsAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentPeriodEndsAtIso => $composableBuilder(
    column: $table.currentPeriodEndsAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get graceEndsAtIso => $composableBuilder(
    column: $table.graceEndsAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storeStatus => $composableBuilder(
    column: $table.storeStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scheduledDeleteAtIso => $composableBuilder(
    column: $table.scheduledDeleteAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastServerTimeIso => $composableBuilder(
    column: $table.lastServerTimeIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastOnlineAtIso => $composableBuilder(
    column: $table.lastOnlineAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastObservedWallIso => $composableBuilder(
    column: $table.lastObservedWallIso,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSyncSeq => $composableBuilder(
    column: $table.lastSyncSeq,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hppHydrated => $composableBuilder(
    column: $table.hppHydrated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSessionsTable,
          LocalSession,
          $$LocalSessionsTableFilterComposer,
          $$LocalSessionsTableOrderingComposer,
          $$LocalSessionsTableAnnotationComposer,
          $$LocalSessionsTableCreateCompanionBuilder,
          $$LocalSessionsTableUpdateCompanionBuilder,
          (
            LocalSession,
            BaseReferences<_$AppDatabase, $LocalSessionsTable, LocalSession>,
          ),
          LocalSession,
          PrefetchHooks Function()
        > {
  $$LocalSessionsTableTableManager(_$AppDatabase db, $LocalSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> activeStoreId = const Value.absent(),
                Value<String?> activeUserId = const Value.absent(),
                Value<String?> activeDeviceId = const Value.absent(),
                Value<String?> activeUserRole = const Value.absent(),
                Value<String?> activeUserName = const Value.absent(),
                Value<String?> activeStoreName = const Value.absent(),
                Value<String?> activeUserEmail = const Value.absent(),
                Value<String?> subscriptionToken = const Value.absent(),
                Value<String?> subscriptionPlan = const Value.absent(),
                Value<String?> subscriptionStatus = const Value.absent(),
                Value<String?> trialEndsAtIso = const Value.absent(),
                Value<String?> currentPeriodEndsAtIso = const Value.absent(),
                Value<String?> graceEndsAtIso = const Value.absent(),
                Value<String?> storeStatus = const Value.absent(),
                Value<String?> scheduledDeleteAtIso = const Value.absent(),
                Value<String?> lastServerTimeIso = const Value.absent(),
                Value<String?> lastOnlineAtIso = const Value.absent(),
                Value<String?> lastObservedWallIso = const Value.absent(),
                Value<int> lastSyncSeq = const Value.absent(),
                Value<bool> hppHydrated = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSessionsCompanion(
                id: id,
                activeStoreId: activeStoreId,
                activeUserId: activeUserId,
                activeDeviceId: activeDeviceId,
                activeUserRole: activeUserRole,
                activeUserName: activeUserName,
                activeStoreName: activeStoreName,
                activeUserEmail: activeUserEmail,
                subscriptionToken: subscriptionToken,
                subscriptionPlan: subscriptionPlan,
                subscriptionStatus: subscriptionStatus,
                trialEndsAtIso: trialEndsAtIso,
                currentPeriodEndsAtIso: currentPeriodEndsAtIso,
                graceEndsAtIso: graceEndsAtIso,
                storeStatus: storeStatus,
                scheduledDeleteAtIso: scheduledDeleteAtIso,
                lastServerTimeIso: lastServerTimeIso,
                lastOnlineAtIso: lastOnlineAtIso,
                lastObservedWallIso: lastObservedWallIso,
                lastSyncSeq: lastSyncSeq,
                hppHydrated: hppHydrated,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> activeStoreId = const Value.absent(),
                Value<String?> activeUserId = const Value.absent(),
                Value<String?> activeDeviceId = const Value.absent(),
                Value<String?> activeUserRole = const Value.absent(),
                Value<String?> activeUserName = const Value.absent(),
                Value<String?> activeStoreName = const Value.absent(),
                Value<String?> activeUserEmail = const Value.absent(),
                Value<String?> subscriptionToken = const Value.absent(),
                Value<String?> subscriptionPlan = const Value.absent(),
                Value<String?> subscriptionStatus = const Value.absent(),
                Value<String?> trialEndsAtIso = const Value.absent(),
                Value<String?> currentPeriodEndsAtIso = const Value.absent(),
                Value<String?> graceEndsAtIso = const Value.absent(),
                Value<String?> storeStatus = const Value.absent(),
                Value<String?> scheduledDeleteAtIso = const Value.absent(),
                Value<String?> lastServerTimeIso = const Value.absent(),
                Value<String?> lastOnlineAtIso = const Value.absent(),
                Value<String?> lastObservedWallIso = const Value.absent(),
                Value<int> lastSyncSeq = const Value.absent(),
                Value<bool> hppHydrated = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSessionsCompanion.insert(
                id: id,
                activeStoreId: activeStoreId,
                activeUserId: activeUserId,
                activeDeviceId: activeDeviceId,
                activeUserRole: activeUserRole,
                activeUserName: activeUserName,
                activeStoreName: activeStoreName,
                activeUserEmail: activeUserEmail,
                subscriptionToken: subscriptionToken,
                subscriptionPlan: subscriptionPlan,
                subscriptionStatus: subscriptionStatus,
                trialEndsAtIso: trialEndsAtIso,
                currentPeriodEndsAtIso: currentPeriodEndsAtIso,
                graceEndsAtIso: graceEndsAtIso,
                storeStatus: storeStatus,
                scheduledDeleteAtIso: scheduledDeleteAtIso,
                lastServerTimeIso: lastServerTimeIso,
                lastOnlineAtIso: lastOnlineAtIso,
                lastObservedWallIso: lastObservedWallIso,
                lastSyncSeq: lastSyncSeq,
                hppHydrated: hppHydrated,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSessionsTable, LocalSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalSessionsTable,
                    LocalSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSessionsTable,
      LocalSession,
      $$LocalSessionsTableFilterComposer,
      $$LocalSessionsTableOrderingComposer,
      $$LocalSessionsTableAnnotationComposer,
      $$LocalSessionsTableCreateCompanionBuilder,
      $$LocalSessionsTableUpdateCompanionBuilder,
      (
        LocalSession,
        BaseReferences<_$AppDatabase, $LocalSessionsTable, LocalSession>,
      ),
      LocalSession,
      PrefetchHooks Function()
    >;
typedef $$StaffDirectoryTableCreateCompanionBuilder =
    StaffDirectoryCompanion Function({
      required String id,
      required String storeId,
      required String name,
      Value<String?> email,
      required String role,
      Value<String> status,
      Value<String?> pinOfflineVerifier,
      Value<String?> avatarUrl,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$StaffDirectoryTableUpdateCompanionBuilder =
    StaffDirectoryCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> name,
      Value<String?> email,
      Value<String> role,
      Value<String> status,
      Value<String?> pinOfflineVerifier,
      Value<String?> avatarUrl,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$StaffDirectoryTableFilterComposer
    extends Composer<_$AppDatabase, $StaffDirectoryTable> {
  $$StaffDirectoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinOfflineVerifier => $composableBuilder(
    column: $table.pinOfflineVerifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StaffDirectoryTableOrderingComposer
    extends Composer<_$AppDatabase, $StaffDirectoryTable> {
  $$StaffDirectoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinOfflineVerifier => $composableBuilder(
    column: $table.pinOfflineVerifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StaffDirectoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $StaffDirectoryTable> {
  $$StaffDirectoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get pinOfflineVerifier => $composableBuilder(
    column: $table.pinOfflineVerifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StaffDirectoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StaffDirectoryTable,
          StaffDirectoryData,
          $$StaffDirectoryTableFilterComposer,
          $$StaffDirectoryTableOrderingComposer,
          $$StaffDirectoryTableAnnotationComposer,
          $$StaffDirectoryTableCreateCompanionBuilder,
          $$StaffDirectoryTableUpdateCompanionBuilder,
          (
            StaffDirectoryData,
            BaseReferences<
              _$AppDatabase,
              $StaffDirectoryTable,
              StaffDirectoryData
            >,
          ),
          StaffDirectoryData,
          PrefetchHooks Function()
        > {
  $$StaffDirectoryTableTableManager(
    _$AppDatabase db,
    $StaffDirectoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StaffDirectoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StaffDirectoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StaffDirectoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> pinOfflineVerifier = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffDirectoryCompanion(
                id: id,
                storeId: storeId,
                name: name,
                email: email,
                role: role,
                status: status,
                pinOfflineVerifier: pinOfflineVerifier,
                avatarUrl: avatarUrl,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String name,
                Value<String?> email = const Value.absent(),
                required String role,
                Value<String> status = const Value.absent(),
                Value<String?> pinOfflineVerifier = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffDirectoryCompanion.insert(
                id: id,
                storeId: storeId,
                name: name,
                email: email,
                role: role,
                status: status,
                pinOfflineVerifier: pinOfflineVerifier,
                avatarUrl: avatarUrl,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StaffDirectoryTable, StaffDirectoryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StaffDirectoryTable,
                    StaffDirectoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StaffDirectoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StaffDirectoryTable,
      StaffDirectoryData,
      $$StaffDirectoryTableFilterComposer,
      $$StaffDirectoryTableOrderingComposer,
      $$StaffDirectoryTableAnnotationComposer,
      $$StaffDirectoryTableCreateCompanionBuilder,
      $$StaffDirectoryTableUpdateCompanionBuilder,
      (
        StaffDirectoryData,
        BaseReferences<_$AppDatabase, $StaffDirectoryTable, StaffDirectoryData>,
      ),
      StaffDirectoryData,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String storeId,
  required String name,
  Value<int> sortOrder,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> name,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                storeId: storeId,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                storeId: storeId,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  BaseReferences<_$AppDatabase, $CategoriesTable, Category>(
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

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$VariantGroupsTableCreateCompanionBuilder =
    VariantGroupsCompanion Function({
      required String id,
      required String storeId,
      required String name,
      Value<bool> isRequired,
      Value<String> selectionType,
      Value<int> sortOrder,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$VariantGroupsTableUpdateCompanionBuilder =
    VariantGroupsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> name,
      Value<bool> isRequired,
      Value<String> selectionType,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$VariantGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $VariantGroupsTable> {
  $$VariantGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectionType => $composableBuilder(
    column: $table.selectionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VariantGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $VariantGroupsTable> {
  $$VariantGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectionType => $composableBuilder(
    column: $table.selectionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VariantGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VariantGroupsTable> {
  $$VariantGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectionType => $composableBuilder(
    column: $table.selectionType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$VariantGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VariantGroupsTable,
          VariantGroup,
          $$VariantGroupsTableFilterComposer,
          $$VariantGroupsTableOrderingComposer,
          $$VariantGroupsTableAnnotationComposer,
          $$VariantGroupsTableCreateCompanionBuilder,
          $$VariantGroupsTableUpdateCompanionBuilder,
          (
            VariantGroup,
            BaseReferences<_$AppDatabase, $VariantGroupsTable, VariantGroup>,
          ),
          VariantGroup,
          PrefetchHooks Function()
        > {
  $$VariantGroupsTableTableManager(_$AppDatabase db, $VariantGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VariantGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VariantGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VariantGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<String> selectionType = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantGroupsCompanion(
                id: id,
                storeId: storeId,
                name: name,
                isRequired: isRequired,
                selectionType: selectionType,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String name,
                Value<bool> isRequired = const Value.absent(),
                Value<String> selectionType = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => VariantGroupsCompanion.insert(
                id: id,
                storeId: storeId,
                name: name,
                isRequired: isRequired,
                selectionType: selectionType,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VariantGroupsTable, VariantGroup>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VariantGroupsTable,
                    VariantGroup
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VariantGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VariantGroupsTable,
      VariantGroup,
      $$VariantGroupsTableFilterComposer,
      $$VariantGroupsTableOrderingComposer,
      $$VariantGroupsTableAnnotationComposer,
      $$VariantGroupsTableCreateCompanionBuilder,
      $$VariantGroupsTableUpdateCompanionBuilder,
      (
        VariantGroup,
        BaseReferences<_$AppDatabase, $VariantGroupsTable, VariantGroup>,
      ),
      VariantGroup,
      PrefetchHooks Function()
    >;
typedef $$VariantOptionsTableCreateCompanionBuilder =
    VariantOptionsCompanion Function({
      required String id,
      required String storeId,
      required String groupId,
      required String name,
      Value<int> extraPrice,
      Value<int?> extraCostPrice,
      Value<bool> isAvailable,
      Value<int> sortOrder,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$VariantOptionsTableUpdateCompanionBuilder =
    VariantOptionsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> groupId,
      Value<String> name,
      Value<int> extraPrice,
      Value<int?> extraCostPrice,
      Value<bool> isAvailable,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$VariantOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $VariantOptionsTable> {
  $$VariantOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extraPrice => $composableBuilder(
    column: $table.extraPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extraCostPrice => $composableBuilder(
    column: $table.extraCostPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VariantOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $VariantOptionsTable> {
  $$VariantOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extraPrice => $composableBuilder(
    column: $table.extraPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extraCostPrice => $composableBuilder(
    column: $table.extraCostPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VariantOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VariantOptionsTable> {
  $$VariantOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get extraPrice => $composableBuilder(
    column: $table.extraPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get extraCostPrice => $composableBuilder(
    column: $table.extraCostPrice,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$VariantOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VariantOptionsTable,
          VariantOption,
          $$VariantOptionsTableFilterComposer,
          $$VariantOptionsTableOrderingComposer,
          $$VariantOptionsTableAnnotationComposer,
          $$VariantOptionsTableCreateCompanionBuilder,
          $$VariantOptionsTableUpdateCompanionBuilder,
          (
            VariantOption,
            BaseReferences<_$AppDatabase, $VariantOptionsTable, VariantOption>,
          ),
          VariantOption,
          PrefetchHooks Function()
        > {
  $$VariantOptionsTableTableManager(
    _$AppDatabase db,
    $VariantOptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VariantOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VariantOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VariantOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> extraPrice = const Value.absent(),
                Value<int?> extraCostPrice = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantOptionsCompanion(
                id: id,
                storeId: storeId,
                groupId: groupId,
                name: name,
                extraPrice: extraPrice,
                extraCostPrice: extraCostPrice,
                isAvailable: isAvailable,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String groupId,
                required String name,
                Value<int> extraPrice = const Value.absent(),
                Value<int?> extraCostPrice = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => VariantOptionsCompanion.insert(
                id: id,
                storeId: storeId,
                groupId: groupId,
                name: name,
                extraPrice: extraPrice,
                extraCostPrice: extraCostPrice,
                isAvailable: isAvailable,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VariantOptionsTable, VariantOption>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VariantOptionsTable,
                    VariantOption
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VariantOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VariantOptionsTable,
      VariantOption,
      $$VariantOptionsTableFilterComposer,
      $$VariantOptionsTableOrderingComposer,
      $$VariantOptionsTableAnnotationComposer,
      $$VariantOptionsTableCreateCompanionBuilder,
      $$VariantOptionsTableUpdateCompanionBuilder,
      (
        VariantOption,
        BaseReferences<_$AppDatabase, $VariantOptionsTable, VariantOption>,
      ),
      VariantOption,
      PrefetchHooks Function()
    >;
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  required String id,
  required String storeId,
  Value<String?> categoryId,
  required String name,
  required int sellPrice,
  Value<int?> costPrice,
  Value<bool> isOpenPrice,
  Value<String?> sku,
  Value<String> unit,
  Value<bool> allowDecimalQty,
  Value<bool> trackStock,
  Value<double> stockQty,
  Value<String> status,
  Value<String?> imageUrl,
  Value<String?> localImagePath,
  Value<String?> description,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String?> categoryId,
  Value<String> name,
  Value<int> sellPrice,
  Value<int?> costPrice,
  Value<bool> isOpenPrice,
  Value<String?> sku,
  Value<String> unit,
  Value<bool> allowDecimalQty,
  Value<bool> trackStock,
  Value<double> stockQty,
  Value<String> status,
  Value<String?> imageUrl,
  Value<String?> localImagePath,
  Value<String?> description,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellPrice => $composableBuilder(
    column: $table.sellPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOpenPrice => $composableBuilder(
    column: $table.isOpenPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowDecimalQty => $composableBuilder(
    column: $table.allowDecimalQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trackStock => $composableBuilder(
    column: $table.trackStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stockQty => $composableBuilder(
    column: $table.stockQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellPrice => $composableBuilder(
    column: $table.sellPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOpenPrice => $composableBuilder(
    column: $table.isOpenPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowDecimalQty => $composableBuilder(
    column: $table.allowDecimalQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trackStock => $composableBuilder(
    column: $table.trackStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stockQty => $composableBuilder(
    column: $table.stockQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sellPrice =>
      $composableBuilder(column: $table.sellPrice, builder: (column) => column);

  GeneratedColumn<int> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<bool> get isOpenPrice => $composableBuilder(
    column: $table.isOpenPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<bool> get allowDecimalQty => $composableBuilder(
    column: $table.allowDecimalQty,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get trackStock => $composableBuilder(
    column: $table.trackStock,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stockQty =>
      $composableBuilder(column: $table.stockQty, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
          Product,
          PrefetchHooks Function()
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sellPrice = const Value.absent(),
                Value<int?> costPrice = const Value.absent(),
                Value<bool> isOpenPrice = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<bool> allowDecimalQty = const Value.absent(),
                Value<bool> trackStock = const Value.absent(),
                Value<double> stockQty = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                storeId: storeId,
                categoryId: categoryId,
                name: name,
                sellPrice: sellPrice,
                costPrice: costPrice,
                isOpenPrice: isOpenPrice,
                sku: sku,
                unit: unit,
                allowDecimalQty: allowDecimalQty,
                trackStock: trackStock,
                stockQty: stockQty,
                status: status,
                imageUrl: imageUrl,
                localImagePath: localImagePath,
                description: description,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                Value<String?> categoryId = const Value.absent(),
                required String name,
                required int sellPrice,
                Value<int?> costPrice = const Value.absent(),
                Value<bool> isOpenPrice = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<bool> allowDecimalQty = const Value.absent(),
                Value<bool> trackStock = const Value.absent(),
                Value<double> stockQty = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                storeId: storeId,
                categoryId: categoryId,
                name: name,
                sellPrice: sellPrice,
                costPrice: costPrice,
                isOpenPrice: isOpenPrice,
                sku: sku,
                unit: unit,
                allowDecimalQty: allowDecimalQty,
                trackStock: trackStock,
                stockQty: stockQty,
                status: status,
                imageUrl: imageUrl,
                localImagePath: localImagePath,
                description: description,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, Product>(table),
                  BaseReferences<_$AppDatabase, $ProductsTable, Product>(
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

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
      Product,
      PrefetchHooks Function()
    >;
typedef $$ProductVariantGroupsTableCreateCompanionBuilder =
    ProductVariantGroupsCompanion Function({
      required String id,
      required String storeId,
      required String productId,
      required String variantGroupId,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$ProductVariantGroupsTableUpdateCompanionBuilder =
    ProductVariantGroupsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> productId,
      Value<String> variantGroupId,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$ProductVariantGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductVariantGroupsTable> {
  $$ProductVariantGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantGroupId => $composableBuilder(
    column: $table.variantGroupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductVariantGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductVariantGroupsTable> {
  $$ProductVariantGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantGroupId => $composableBuilder(
    column: $table.variantGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductVariantGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductVariantGroupsTable> {
  $$ProductVariantGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get variantGroupId => $composableBuilder(
    column: $table.variantGroupId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ProductVariantGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductVariantGroupsTable,
          ProductVariantGroup,
          $$ProductVariantGroupsTableFilterComposer,
          $$ProductVariantGroupsTableOrderingComposer,
          $$ProductVariantGroupsTableAnnotationComposer,
          $$ProductVariantGroupsTableCreateCompanionBuilder,
          $$ProductVariantGroupsTableUpdateCompanionBuilder,
          (
            ProductVariantGroup,
            BaseReferences<
              _$AppDatabase,
              $ProductVariantGroupsTable,
              ProductVariantGroup
            >,
          ),
          ProductVariantGroup,
          PrefetchHooks Function()
        > {
  $$ProductVariantGroupsTableTableManager(
    _$AppDatabase db,
    $ProductVariantGroupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductVariantGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductVariantGroupsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductVariantGroupsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> variantGroupId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantGroupsCompanion(
                id: id,
                storeId: storeId,
                productId: productId,
                variantGroupId: variantGroupId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String productId,
                required String variantGroupId,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantGroupsCompanion.insert(
                id: id,
                storeId: storeId,
                productId: productId,
                variantGroupId: variantGroupId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductVariantGroupsTable, ProductVariantGroup>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductVariantGroupsTable,
                    ProductVariantGroup
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductVariantGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductVariantGroupsTable,
      ProductVariantGroup,
      $$ProductVariantGroupsTableFilterComposer,
      $$ProductVariantGroupsTableOrderingComposer,
      $$ProductVariantGroupsTableAnnotationComposer,
      $$ProductVariantGroupsTableCreateCompanionBuilder,
      $$ProductVariantGroupsTableUpdateCompanionBuilder,
      (
        ProductVariantGroup,
        BaseReferences<
          _$AppDatabase,
          $ProductVariantGroupsTable,
          ProductVariantGroup
        >,
      ),
      ProductVariantGroup,
      PrefetchHooks Function()
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      required String id,
      required String storeId,
      required String productId,
      required String userId,
      Value<String?> orderId,
      required String type,
      required double deltaQty,
      required double balanceAfter,
      Value<String?> reason,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> productId,
      Value<String> userId,
      Value<String?> orderId,
      Value<String> type,
      Value<double> deltaQty,
      Value<double> balanceAfter,
      Value<String?> reason,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$StockMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deltaQty => $composableBuilder(
    column: $table.deltaQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get balanceAfter => $composableBuilder(
    column: $table.balanceAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deltaQty => $composableBuilder(
    column: $table.deltaQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get balanceAfter => $composableBuilder(
    column: $table.balanceAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get deltaQty =>
      $composableBuilder(column: $table.deltaQty, builder: (column) => column);

  GeneratedColumn<double> get balanceAfter => $composableBuilder(
    column: $table.balanceAfter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (
            StockMovement,
            BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement>,
          ),
          StockMovement,
          PrefetchHooks Function()
        > {
  $$StockMovementsTableTableManager(
    _$AppDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> deltaQty = const Value.absent(),
                Value<double> balanceAfter = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                storeId: storeId,
                productId: productId,
                userId: userId,
                orderId: orderId,
                type: type,
                deltaQty: deltaQty,
                balanceAfter: balanceAfter,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String productId,
                required String userId,
                Value<String?> orderId = const Value.absent(),
                required String type,
                required double deltaQty,
                required double balanceAfter,
                Value<String?> reason = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                storeId: storeId,
                productId: productId,
                userId: userId,
                orderId: orderId,
                type: type,
                deltaQty: deltaQty,
                balanceAfter: balanceAfter,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockMovementsTable, StockMovement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StockMovementsTable,
                    StockMovement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (
        StockMovement,
        BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement>,
      ),
      StockMovement,
      PrefetchHooks Function()
    >;
typedef $$ShiftsTableCreateCompanionBuilder = ShiftsCompanion Function({
  required String id,
  required String storeId,
  required String userId,
  required String deviceId,
  required int openingCash,
  required DateTime openedAt,
  Value<DateTime?> closedAt,
  Value<int?> countedCash,
  Value<int?> expectedCash,
  Value<int?> cashDifference,
  Value<String> status,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$ShiftsTableUpdateCompanionBuilder = ShiftsCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> userId,
  Value<String> deviceId,
  Value<int> openingCash,
  Value<DateTime> openedAt,
  Value<DateTime?> closedAt,
  Value<int?> countedCash,
  Value<int?> expectedCash,
  Value<int?> cashDifference,
  Value<String> status,
  Value<String?> notes,
  Value<int> rowid,
});

class $$ShiftsTableFilterComposer
    extends Composer<_$AppDatabase, $ShiftsTable> {
  $$ShiftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedCash => $composableBuilder(
    column: $table.expectedCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashDifference => $composableBuilder(
    column: $table.cashDifference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShiftsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShiftsTable> {
  $$ShiftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedCash => $composableBuilder(
    column: $table.expectedCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashDifference => $composableBuilder(
    column: $table.cashDifference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShiftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShiftsTable> {
  $$ShiftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<int> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedCash => $composableBuilder(
    column: $table.expectedCash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashDifference => $composableBuilder(
    column: $table.cashDifference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$ShiftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShiftsTable,
          Shift,
          $$ShiftsTableFilterComposer,
          $$ShiftsTableOrderingComposer,
          $$ShiftsTableAnnotationComposer,
          $$ShiftsTableCreateCompanionBuilder,
          $$ShiftsTableUpdateCompanionBuilder,
          (Shift, BaseReferences<_$AppDatabase, $ShiftsTable, Shift>),
          Shift,
          PrefetchHooks Function()
        > {
  $$ShiftsTableTableManager(_$AppDatabase db, $ShiftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShiftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShiftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShiftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> openingCash = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int?> countedCash = const Value.absent(),
                Value<int?> expectedCash = const Value.absent(),
                Value<int?> cashDifference = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftsCompanion(
                id: id,
                storeId: storeId,
                userId: userId,
                deviceId: deviceId,
                openingCash: openingCash,
                openedAt: openedAt,
                closedAt: closedAt,
                countedCash: countedCash,
                expectedCash: expectedCash,
                cashDifference: cashDifference,
                status: status,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String userId,
                required String deviceId,
                required int openingCash,
                required DateTime openedAt,
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int?> countedCash = const Value.absent(),
                Value<int?> expectedCash = const Value.absent(),
                Value<int?> cashDifference = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftsCompanion.insert(
                id: id,
                storeId: storeId,
                userId: userId,
                deviceId: deviceId,
                openingCash: openingCash,
                openedAt: openedAt,
                closedAt: closedAt,
                countedCash: countedCash,
                expectedCash: expectedCash,
                cashDifference: cashDifference,
                status: status,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShiftsTable, Shift>(table),
                  BaseReferences<_$AppDatabase, $ShiftsTable, Shift>(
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

typedef $$ShiftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShiftsTable,
      Shift,
      $$ShiftsTableFilterComposer,
      $$ShiftsTableOrderingComposer,
      $$ShiftsTableAnnotationComposer,
      $$ShiftsTableCreateCompanionBuilder,
      $$ShiftsTableUpdateCompanionBuilder,
      (Shift, BaseReferences<_$AppDatabase, $ShiftsTable, Shift>),
      Shift,
      PrefetchHooks Function()
    >;
typedef $$CashMovementsTableCreateCompanionBuilder =
    CashMovementsCompanion Function({
      required String id,
      required String storeId,
      Value<String?> shiftId,
      required String userId,
      Value<String?> orderId,
      required String type,
      required int amount,
      required String reason,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CashMovementsTableUpdateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String?> shiftId,
      Value<String> userId,
      Value<String?> orderId,
      Value<String> type,
      Value<int> amount,
      Value<String> reason,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CashMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get shiftId =>
      $composableBuilder(column: $table.shiftId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CashMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashMovementsTable,
          CashMovement,
          $$CashMovementsTableFilterComposer,
          $$CashMovementsTableOrderingComposer,
          $$CashMovementsTableAnnotationComposer,
          $$CashMovementsTableCreateCompanionBuilder,
          $$CashMovementsTableUpdateCompanionBuilder,
          (
            CashMovement,
            BaseReferences<_$AppDatabase, $CashMovementsTable, CashMovement>,
          ),
          CashMovement,
          PrefetchHooks Function()
        > {
  $$CashMovementsTableTableManager(_$AppDatabase db, $CashMovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashMovementsCompanion(
                id: id,
                storeId: storeId,
                shiftId: shiftId,
                userId: userId,
                orderId: orderId,
                type: type,
                amount: amount,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                Value<String?> shiftId = const Value.absent(),
                required String userId,
                Value<String?> orderId = const Value.absent(),
                required String type,
                required int amount,
                required String reason,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CashMovementsCompanion.insert(
                id: id,
                storeId: storeId,
                shiftId: shiftId,
                userId: userId,
                orderId: orderId,
                type: type,
                amount: amount,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashMovementsTable, CashMovement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CashMovementsTable,
                    CashMovement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashMovementsTable,
      CashMovement,
      $$CashMovementsTableFilterComposer,
      $$CashMovementsTableOrderingComposer,
      $$CashMovementsTableAnnotationComposer,
      $$CashMovementsTableCreateCompanionBuilder,
      $$CashMovementsTableUpdateCompanionBuilder,
      (
        CashMovement,
        BaseReferences<_$AppDatabase, $CashMovementsTable, CashMovement>,
      ),
      CashMovement,
      PrefetchHooks Function()
    >;
typedef $$ReservationsTableCreateCompanionBuilder =
    ReservationsCompanion Function({
      required String id,
      required String storeId,
      required String customerName,
      required String phone,
      required DateTime reservedAt,
      required int partySize,
      Value<String?> tableNumber,
      Value<String?> notes,
      Value<int> dpAmount,
      Value<String?> dpPaymentMethod,
      Value<String?> dpShiftId,
      Value<String> status,
      Value<String?> orderId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReservationsTableUpdateCompanionBuilder =
    ReservationsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> customerName,
      Value<String> phone,
      Value<DateTime> reservedAt,
      Value<int> partySize,
      Value<String?> tableNumber,
      Value<String?> notes,
      Value<int> dpAmount,
      Value<String?> dpPaymentMethod,
      Value<String?> dpShiftId,
      Value<String> status,
      Value<String?> orderId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ReservationsTableFilterComposer
    extends Composer<_$AppDatabase, $ReservationsTable> {
  $$ReservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reservedAt => $composableBuilder(
    column: $table.reservedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partySize => $composableBuilder(
    column: $table.partySize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dpAmount => $composableBuilder(
    column: $table.dpAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dpPaymentMethod => $composableBuilder(
    column: $table.dpPaymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dpShiftId => $composableBuilder(
    column: $table.dpShiftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReservationsTable> {
  $$ReservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reservedAt => $composableBuilder(
    column: $table.reservedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partySize => $composableBuilder(
    column: $table.partySize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dpAmount => $composableBuilder(
    column: $table.dpAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dpPaymentMethod => $composableBuilder(
    column: $table.dpPaymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dpShiftId => $composableBuilder(
    column: $table.dpShiftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReservationsTable> {
  $$ReservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<DateTime> get reservedAt => $composableBuilder(
    column: $table.reservedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get partySize =>
      $composableBuilder(column: $table.partySize, builder: (column) => column);

  GeneratedColumn<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get dpAmount =>
      $composableBuilder(column: $table.dpAmount, builder: (column) => column);

  GeneratedColumn<String> get dpPaymentMethod => $composableBuilder(
    column: $table.dpPaymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dpShiftId =>
      $composableBuilder(column: $table.dpShiftId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReservationsTable,
          Reservation,
          $$ReservationsTableFilterComposer,
          $$ReservationsTableOrderingComposer,
          $$ReservationsTableAnnotationComposer,
          $$ReservationsTableCreateCompanionBuilder,
          $$ReservationsTableUpdateCompanionBuilder,
          (
            Reservation,
            BaseReferences<_$AppDatabase, $ReservationsTable, Reservation>,
          ),
          Reservation,
          PrefetchHooks Function()
        > {
  $$ReservationsTableTableManager(_$AppDatabase db, $ReservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<DateTime> reservedAt = const Value.absent(),
                Value<int> partySize = const Value.absent(),
                Value<String?> tableNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> dpAmount = const Value.absent(),
                Value<String?> dpPaymentMethod = const Value.absent(),
                Value<String?> dpShiftId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservationsCompanion(
                id: id,
                storeId: storeId,
                customerName: customerName,
                phone: phone,
                reservedAt: reservedAt,
                partySize: partySize,
                tableNumber: tableNumber,
                notes: notes,
                dpAmount: dpAmount,
                dpPaymentMethod: dpPaymentMethod,
                dpShiftId: dpShiftId,
                status: status,
                orderId: orderId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String customerName,
                required String phone,
                required DateTime reservedAt,
                required int partySize,
                Value<String?> tableNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> dpAmount = const Value.absent(),
                Value<String?> dpPaymentMethod = const Value.absent(),
                Value<String?> dpShiftId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReservationsCompanion.insert(
                id: id,
                storeId: storeId,
                customerName: customerName,
                phone: phone,
                reservedAt: reservedAt,
                partySize: partySize,
                tableNumber: tableNumber,
                notes: notes,
                dpAmount: dpAmount,
                dpPaymentMethod: dpPaymentMethod,
                dpShiftId: dpShiftId,
                status: status,
                orderId: orderId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReservationsTable, Reservation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReservationsTable,
                    Reservation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReservationsTable,
      Reservation,
      $$ReservationsTableFilterComposer,
      $$ReservationsTableOrderingComposer,
      $$ReservationsTableAnnotationComposer,
      $$ReservationsTableCreateCompanionBuilder,
      $$ReservationsTableUpdateCompanionBuilder,
      (
        Reservation,
        BaseReferences<_$AppDatabase, $ReservationsTable, Reservation>,
      ),
      Reservation,
      PrefetchHooks Function()
    >;
typedef $$OrdersTableCreateCompanionBuilder = OrdersCompanion Function({
  required String id,
  required String storeId,
  Value<String?> shiftId,
  required String cashierId,
  Value<String?> deviceId,
  Value<String?> reservationId,
  required String receiptNumber,
  Value<String> status,
  Value<String?> orderType,
  Value<String?> tableNumber,
  Value<String?> customerName,
  Value<String?> notes,
  Value<bool> isSavedOpenBill,
  Value<DateTime?> kitchenPrintedAt,
  Value<int> subtotal,
  Value<String?> discountType,
  Value<int> discountValue,
  Value<int> discountAmount,
  Value<int> dpDeduction,
  Value<int> serviceAmount,
  Value<int> taxAmount,
  Value<bool> taxInclusive,
  Value<int> roundingAmount,
  Value<int> totalAmount,
  Value<int> paidAmount,
  Value<int?> totalCostAmount,
  Value<DateTime?> completedAt,
  Value<DateTime?> cancelledAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$OrdersTableUpdateCompanionBuilder = OrdersCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String?> shiftId,
  Value<String> cashierId,
  Value<String?> deviceId,
  Value<String?> reservationId,
  Value<String> receiptNumber,
  Value<String> status,
  Value<String?> orderType,
  Value<String?> tableNumber,
  Value<String?> customerName,
  Value<String?> notes,
  Value<bool> isSavedOpenBill,
  Value<DateTime?> kitchenPrintedAt,
  Value<int> subtotal,
  Value<String?> discountType,
  Value<int> discountValue,
  Value<int> discountAmount,
  Value<int> dpDeduction,
  Value<int> serviceAmount,
  Value<int> taxAmount,
  Value<bool> taxInclusive,
  Value<int> roundingAmount,
  Value<int> totalAmount,
  Value<int> paidAmount,
  Value<int?> totalCostAmount,
  Value<DateTime?> completedAt,
  Value<DateTime?> cancelledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$OrdersTableFilterComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashierId => $composableBuilder(
    column: $table.cashierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reservationId => $composableBuilder(
    column: $table.reservationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSavedOpenBill => $composableBuilder(
    column: $table.isSavedOpenBill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get kitchenPrintedAt => $composableBuilder(
    column: $table.kitchenPrintedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountValue => $composableBuilder(
    column: $table.discountValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountAmount => $composableBuilder(
    column: $table.discountAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dpDeduction => $composableBuilder(
    column: $table.dpDeduction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceAmount => $composableBuilder(
    column: $table.serviceAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get taxInclusive => $composableBuilder(
    column: $table.taxInclusive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundingAmount => $composableBuilder(
    column: $table.roundingAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCostAmount => $composableBuilder(
    column: $table.totalCostAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashierId => $composableBuilder(
    column: $table.cashierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reservationId => $composableBuilder(
    column: $table.reservationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSavedOpenBill => $composableBuilder(
    column: $table.isSavedOpenBill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get kitchenPrintedAt => $composableBuilder(
    column: $table.kitchenPrintedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountValue => $composableBuilder(
    column: $table.discountValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountAmount => $composableBuilder(
    column: $table.discountAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dpDeduction => $composableBuilder(
    column: $table.dpDeduction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceAmount => $composableBuilder(
    column: $table.serviceAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get taxInclusive => $composableBuilder(
    column: $table.taxInclusive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundingAmount => $composableBuilder(
    column: $table.roundingAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCostAmount => $composableBuilder(
    column: $table.totalCostAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get shiftId =>
      $composableBuilder(column: $table.shiftId, builder: (column) => column);

  GeneratedColumn<String> get cashierId =>
      $composableBuilder(column: $table.cashierId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get reservationId => $composableBuilder(
    column: $table.reservationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get orderType =>
      $composableBuilder(column: $table.orderType, builder: (column) => column);

  GeneratedColumn<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isSavedOpenBill => $composableBuilder(
    column: $table.isSavedOpenBill,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get kitchenPrintedAt => $composableBuilder(
    column: $table.kitchenPrintedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountValue => $composableBuilder(
    column: $table.discountValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountAmount => $composableBuilder(
    column: $table.discountAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dpDeduction => $composableBuilder(
    column: $table.dpDeduction,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serviceAmount => $composableBuilder(
    column: $table.serviceAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<bool> get taxInclusive => $composableBuilder(
    column: $table.taxInclusive,
    builder: (column) => column,
  );

  GeneratedColumn<int> get roundingAmount => $composableBuilder(
    column: $table.roundingAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCostAmount => $composableBuilder(
    column: $table.totalCostAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrdersTable,
          Order,
          $$OrdersTableFilterComposer,
          $$OrdersTableOrderingComposer,
          $$OrdersTableAnnotationComposer,
          $$OrdersTableCreateCompanionBuilder,
          $$OrdersTableUpdateCompanionBuilder,
          (Order, BaseReferences<_$AppDatabase, $OrdersTable, Order>),
          Order,
          PrefetchHooks Function()
        > {
  $$OrdersTableTableManager(_$AppDatabase db, $OrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                Value<String> cashierId = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> reservationId = const Value.absent(),
                Value<String> receiptNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> orderType = const Value.absent(),
                Value<String?> tableNumber = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isSavedOpenBill = const Value.absent(),
                Value<DateTime?> kitchenPrintedAt = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
                Value<String?> discountType = const Value.absent(),
                Value<int> discountValue = const Value.absent(),
                Value<int> discountAmount = const Value.absent(),
                Value<int> dpDeduction = const Value.absent(),
                Value<int> serviceAmount = const Value.absent(),
                Value<int> taxAmount = const Value.absent(),
                Value<bool> taxInclusive = const Value.absent(),
                Value<int> roundingAmount = const Value.absent(),
                Value<int> totalAmount = const Value.absent(),
                Value<int> paidAmount = const Value.absent(),
                Value<int?> totalCostAmount = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion(
                id: id,
                storeId: storeId,
                shiftId: shiftId,
                cashierId: cashierId,
                deviceId: deviceId,
                reservationId: reservationId,
                receiptNumber: receiptNumber,
                status: status,
                orderType: orderType,
                tableNumber: tableNumber,
                customerName: customerName,
                notes: notes,
                isSavedOpenBill: isSavedOpenBill,
                kitchenPrintedAt: kitchenPrintedAt,
                subtotal: subtotal,
                discountType: discountType,
                discountValue: discountValue,
                discountAmount: discountAmount,
                dpDeduction: dpDeduction,
                serviceAmount: serviceAmount,
                taxAmount: taxAmount,
                taxInclusive: taxInclusive,
                roundingAmount: roundingAmount,
                totalAmount: totalAmount,
                paidAmount: paidAmount,
                totalCostAmount: totalCostAmount,
                completedAt: completedAt,
                cancelledAt: cancelledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                Value<String?> shiftId = const Value.absent(),
                required String cashierId,
                Value<String?> deviceId = const Value.absent(),
                Value<String?> reservationId = const Value.absent(),
                required String receiptNumber,
                Value<String> status = const Value.absent(),
                Value<String?> orderType = const Value.absent(),
                Value<String?> tableNumber = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isSavedOpenBill = const Value.absent(),
                Value<DateTime?> kitchenPrintedAt = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
                Value<String?> discountType = const Value.absent(),
                Value<int> discountValue = const Value.absent(),
                Value<int> discountAmount = const Value.absent(),
                Value<int> dpDeduction = const Value.absent(),
                Value<int> serviceAmount = const Value.absent(),
                Value<int> taxAmount = const Value.absent(),
                Value<bool> taxInclusive = const Value.absent(),
                Value<int> roundingAmount = const Value.absent(),
                Value<int> totalAmount = const Value.absent(),
                Value<int> paidAmount = const Value.absent(),
                Value<int?> totalCostAmount = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion.insert(
                id: id,
                storeId: storeId,
                shiftId: shiftId,
                cashierId: cashierId,
                deviceId: deviceId,
                reservationId: reservationId,
                receiptNumber: receiptNumber,
                status: status,
                orderType: orderType,
                tableNumber: tableNumber,
                customerName: customerName,
                notes: notes,
                isSavedOpenBill: isSavedOpenBill,
                kitchenPrintedAt: kitchenPrintedAt,
                subtotal: subtotal,
                discountType: discountType,
                discountValue: discountValue,
                discountAmount: discountAmount,
                dpDeduction: dpDeduction,
                serviceAmount: serviceAmount,
                taxAmount: taxAmount,
                taxInclusive: taxInclusive,
                roundingAmount: roundingAmount,
                totalAmount: totalAmount,
                paidAmount: paidAmount,
                totalCostAmount: totalCostAmount,
                completedAt: completedAt,
                cancelledAt: cancelledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrdersTable, Order>(table),
                  BaseReferences<_$AppDatabase, $OrdersTable, Order>(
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

typedef $$OrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrdersTable,
      Order,
      $$OrdersTableFilterComposer,
      $$OrdersTableOrderingComposer,
      $$OrdersTableAnnotationComposer,
      $$OrdersTableCreateCompanionBuilder,
      $$OrdersTableUpdateCompanionBuilder,
      (Order, BaseReferences<_$AppDatabase, $OrdersTable, Order>),
      Order,
      PrefetchHooks Function()
    >;
typedef $$OrderItemsTableCreateCompanionBuilder = OrderItemsCompanion Function({
  required String id,
  required String storeId,
  required String orderId,
  Value<String?> productId,
  required String productName,
  Value<String> unit,
  required double qty,
  required int unitPrice,
  Value<int?> unitCostPrice,
  Value<String?> discountType,
  Value<int> discountValue,
  Value<int> discountAmount,
  required int lineTotal,
  Value<int?> lineCostTotal,
  Value<String?> notes,
  Value<bool> isVoided,
  Value<String?> voidReason,
  Value<String?> voidedById,
  Value<DateTime?> voidedAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$OrderItemsTableUpdateCompanionBuilder = OrderItemsCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> orderId,
  Value<String?> productId,
  Value<String> productName,
  Value<String> unit,
  Value<double> qty,
  Value<int> unitPrice,
  Value<int?> unitCostPrice,
  Value<String?> discountType,
  Value<int> discountValue,
  Value<int> discountAmount,
  Value<int> lineTotal,
  Value<int?> lineCostTotal,
  Value<String?> notes,
  Value<bool> isVoided,
  Value<String?> voidReason,
  Value<String?> voidedById,
  Value<DateTime?> voidedAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$OrderItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderItemsTable> {
  $$OrderItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostPrice => $composableBuilder(
    column: $table.unitCostPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountValue => $composableBuilder(
    column: $table.discountValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountAmount => $composableBuilder(
    column: $table.discountAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineTotal => $composableBuilder(
    column: $table.lineTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineCostTotal => $composableBuilder(
    column: $table.lineCostTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voidedById => $composableBuilder(
    column: $table.voidedById,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderItemsTable> {
  $$OrderItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostPrice => $composableBuilder(
    column: $table.unitCostPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountValue => $composableBuilder(
    column: $table.discountValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountAmount => $composableBuilder(
    column: $table.discountAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineTotal => $composableBuilder(
    column: $table.lineTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineCostTotal => $composableBuilder(
    column: $table.lineCostTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voidedById => $composableBuilder(
    column: $table.voidedById,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderItemsTable> {
  $$OrderItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<int> get unitCostPrice => $composableBuilder(
    column: $table.unitCostPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountValue => $composableBuilder(
    column: $table.discountValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountAmount => $composableBuilder(
    column: $table.discountAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineTotal =>
      $composableBuilder(column: $table.lineTotal, builder: (column) => column);

  GeneratedColumn<int> get lineCostTotal => $composableBuilder(
    column: $table.lineCostTotal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isVoided =>
      $composableBuilder(column: $table.isVoided, builder: (column) => column);

  GeneratedColumn<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voidedById => $composableBuilder(
    column: $table.voidedById,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OrderItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderItemsTable,
          OrderItem,
          $$OrderItemsTableFilterComposer,
          $$OrderItemsTableOrderingComposer,
          $$OrderItemsTableAnnotationComposer,
          $$OrderItemsTableCreateCompanionBuilder,
          $$OrderItemsTableUpdateCompanionBuilder,
          (
            OrderItem,
            BaseReferences<_$AppDatabase, $OrderItemsTable, OrderItem>,
          ),
          OrderItem,
          PrefetchHooks Function()
        > {
  $$OrderItemsTableTableManager(_$AppDatabase db, $OrderItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> qty = const Value.absent(),
                Value<int> unitPrice = const Value.absent(),
                Value<int?> unitCostPrice = const Value.absent(),
                Value<String?> discountType = const Value.absent(),
                Value<int> discountValue = const Value.absent(),
                Value<int> discountAmount = const Value.absent(),
                Value<int> lineTotal = const Value.absent(),
                Value<int?> lineCostTotal = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String?> voidedById = const Value.absent(),
                Value<DateTime?> voidedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderItemsCompanion(
                id: id,
                storeId: storeId,
                orderId: orderId,
                productId: productId,
                productName: productName,
                unit: unit,
                qty: qty,
                unitPrice: unitPrice,
                unitCostPrice: unitCostPrice,
                discountType: discountType,
                discountValue: discountValue,
                discountAmount: discountAmount,
                lineTotal: lineTotal,
                lineCostTotal: lineCostTotal,
                notes: notes,
                isVoided: isVoided,
                voidReason: voidReason,
                voidedById: voidedById,
                voidedAt: voidedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String orderId,
                Value<String?> productId = const Value.absent(),
                required String productName,
                Value<String> unit = const Value.absent(),
                required double qty,
                required int unitPrice,
                Value<int?> unitCostPrice = const Value.absent(),
                Value<String?> discountType = const Value.absent(),
                Value<int> discountValue = const Value.absent(),
                Value<int> discountAmount = const Value.absent(),
                required int lineTotal,
                Value<int?> lineCostTotal = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String?> voidedById = const Value.absent(),
                Value<DateTime?> voidedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OrderItemsCompanion.insert(
                id: id,
                storeId: storeId,
                orderId: orderId,
                productId: productId,
                productName: productName,
                unit: unit,
                qty: qty,
                unitPrice: unitPrice,
                unitCostPrice: unitCostPrice,
                discountType: discountType,
                discountValue: discountValue,
                discountAmount: discountAmount,
                lineTotal: lineTotal,
                lineCostTotal: lineCostTotal,
                notes: notes,
                isVoided: isVoided,
                voidReason: voidReason,
                voidedById: voidedById,
                voidedAt: voidedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrderItemsTable, OrderItem>(table),
                  BaseReferences<_$AppDatabase, $OrderItemsTable, OrderItem>(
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

typedef $$OrderItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderItemsTable,
      OrderItem,
      $$OrderItemsTableFilterComposer,
      $$OrderItemsTableOrderingComposer,
      $$OrderItemsTableAnnotationComposer,
      $$OrderItemsTableCreateCompanionBuilder,
      $$OrderItemsTableUpdateCompanionBuilder,
      (OrderItem, BaseReferences<_$AppDatabase, $OrderItemsTable, OrderItem>),
      OrderItem,
      PrefetchHooks Function()
    >;
typedef $$OrderItemOptionsTableCreateCompanionBuilder =
    OrderItemOptionsCompanion Function({
      required String id,
      required String storeId,
      required String orderItemId,
      required String variantGroupName,
      required String variantOptionName,
      Value<int> extraPrice,
      Value<int?> extraCostPrice,
      Value<int> rowid,
    });
typedef $$OrderItemOptionsTableUpdateCompanionBuilder =
    OrderItemOptionsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> orderItemId,
      Value<String> variantGroupName,
      Value<String> variantOptionName,
      Value<int> extraPrice,
      Value<int?> extraCostPrice,
      Value<int> rowid,
    });

class $$OrderItemOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderItemOptionsTable> {
  $$OrderItemOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderItemId => $composableBuilder(
    column: $table.orderItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantGroupName => $composableBuilder(
    column: $table.variantGroupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantOptionName => $composableBuilder(
    column: $table.variantOptionName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extraPrice => $composableBuilder(
    column: $table.extraPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extraCostPrice => $composableBuilder(
    column: $table.extraCostPrice,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderItemOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderItemOptionsTable> {
  $$OrderItemOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderItemId => $composableBuilder(
    column: $table.orderItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantGroupName => $composableBuilder(
    column: $table.variantGroupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantOptionName => $composableBuilder(
    column: $table.variantOptionName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extraPrice => $composableBuilder(
    column: $table.extraPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extraCostPrice => $composableBuilder(
    column: $table.extraCostPrice,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderItemOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderItemOptionsTable> {
  $$OrderItemOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get orderItemId => $composableBuilder(
    column: $table.orderItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantGroupName => $composableBuilder(
    column: $table.variantGroupName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantOptionName => $composableBuilder(
    column: $table.variantOptionName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get extraPrice => $composableBuilder(
    column: $table.extraPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get extraCostPrice => $composableBuilder(
    column: $table.extraCostPrice,
    builder: (column) => column,
  );
}

class $$OrderItemOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderItemOptionsTable,
          OrderItemOption,
          $$OrderItemOptionsTableFilterComposer,
          $$OrderItemOptionsTableOrderingComposer,
          $$OrderItemOptionsTableAnnotationComposer,
          $$OrderItemOptionsTableCreateCompanionBuilder,
          $$OrderItemOptionsTableUpdateCompanionBuilder,
          (
            OrderItemOption,
            BaseReferences<
              _$AppDatabase,
              $OrderItemOptionsTable,
              OrderItemOption
            >,
          ),
          OrderItemOption,
          PrefetchHooks Function()
        > {
  $$OrderItemOptionsTableTableManager(
    _$AppDatabase db,
    $OrderItemOptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderItemOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderItemOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderItemOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> orderItemId = const Value.absent(),
                Value<String> variantGroupName = const Value.absent(),
                Value<String> variantOptionName = const Value.absent(),
                Value<int> extraPrice = const Value.absent(),
                Value<int?> extraCostPrice = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderItemOptionsCompanion(
                id: id,
                storeId: storeId,
                orderItemId: orderItemId,
                variantGroupName: variantGroupName,
                variantOptionName: variantOptionName,
                extraPrice: extraPrice,
                extraCostPrice: extraCostPrice,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String orderItemId,
                required String variantGroupName,
                required String variantOptionName,
                Value<int> extraPrice = const Value.absent(),
                Value<int?> extraCostPrice = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderItemOptionsCompanion.insert(
                id: id,
                storeId: storeId,
                orderItemId: orderItemId,
                variantGroupName: variantGroupName,
                variantOptionName: variantOptionName,
                extraPrice: extraPrice,
                extraCostPrice: extraCostPrice,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrderItemOptionsTable, OrderItemOption>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OrderItemOptionsTable,
                    OrderItemOption
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderItemOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderItemOptionsTable,
      OrderItemOption,
      $$OrderItemOptionsTableFilterComposer,
      $$OrderItemOptionsTableOrderingComposer,
      $$OrderItemOptionsTableAnnotationComposer,
      $$OrderItemOptionsTableCreateCompanionBuilder,
      $$OrderItemOptionsTableUpdateCompanionBuilder,
      (
        OrderItemOption,
        BaseReferences<_$AppDatabase, $OrderItemOptionsTable, OrderItemOption>,
      ),
      OrderItemOption,
      PrefetchHooks Function()
    >;
typedef $$OrderPaymentsTableCreateCompanionBuilder =
    OrderPaymentsCompanion Function({
      required String id,
      required String storeId,
      required String orderId,
      Value<String?> shiftId,
      required String cashierId,
      Value<int> partIndex,
      Value<String?> splitLabel,
      required String method,
      required int amount,
      Value<int?> receivedAmount,
      Value<int> changeAmount,
      Value<String?> referenceNumber,
      required DateTime paidAt,
      Value<int> rowid,
    });
typedef $$OrderPaymentsTableUpdateCompanionBuilder =
    OrderPaymentsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> orderId,
      Value<String?> shiftId,
      Value<String> cashierId,
      Value<int> partIndex,
      Value<String?> splitLabel,
      Value<String> method,
      Value<int> amount,
      Value<int?> receivedAmount,
      Value<int> changeAmount,
      Value<String?> referenceNumber,
      Value<DateTime> paidAt,
      Value<int> rowid,
    });

class $$OrderPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderPaymentsTable> {
  $$OrderPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashierId => $composableBuilder(
    column: $table.cashierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partIndex => $composableBuilder(
    column: $table.partIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get splitLabel => $composableBuilder(
    column: $table.splitLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAmount => $composableBuilder(
    column: $table.receivedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderPaymentsTable> {
  $$OrderPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashierId => $composableBuilder(
    column: $table.cashierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partIndex => $composableBuilder(
    column: $table.partIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get splitLabel => $composableBuilder(
    column: $table.splitLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAmount => $composableBuilder(
    column: $table.receivedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderPaymentsTable> {
  $$OrderPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get shiftId =>
      $composableBuilder(column: $table.shiftId, builder: (column) => column);

  GeneratedColumn<String> get cashierId =>
      $composableBuilder(column: $table.cashierId, builder: (column) => column);

  GeneratedColumn<int> get partIndex =>
      $composableBuilder(column: $table.partIndex, builder: (column) => column);

  GeneratedColumn<String> get splitLabel => $composableBuilder(
    column: $table.splitLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get receivedAmount => $composableBuilder(
    column: $table.receivedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);
}

class $$OrderPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderPaymentsTable,
          OrderPayment,
          $$OrderPaymentsTableFilterComposer,
          $$OrderPaymentsTableOrderingComposer,
          $$OrderPaymentsTableAnnotationComposer,
          $$OrderPaymentsTableCreateCompanionBuilder,
          $$OrderPaymentsTableUpdateCompanionBuilder,
          (
            OrderPayment,
            BaseReferences<_$AppDatabase, $OrderPaymentsTable, OrderPayment>,
          ),
          OrderPayment,
          PrefetchHooks Function()
        > {
  $$OrderPaymentsTableTableManager(_$AppDatabase db, $OrderPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                Value<String> cashierId = const Value.absent(),
                Value<int> partIndex = const Value.absent(),
                Value<String?> splitLabel = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int?> receivedAmount = const Value.absent(),
                Value<int> changeAmount = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderPaymentsCompanion(
                id: id,
                storeId: storeId,
                orderId: orderId,
                shiftId: shiftId,
                cashierId: cashierId,
                partIndex: partIndex,
                splitLabel: splitLabel,
                method: method,
                amount: amount,
                receivedAmount: receivedAmount,
                changeAmount: changeAmount,
                referenceNumber: referenceNumber,
                paidAt: paidAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String orderId,
                Value<String?> shiftId = const Value.absent(),
                required String cashierId,
                Value<int> partIndex = const Value.absent(),
                Value<String?> splitLabel = const Value.absent(),
                required String method,
                required int amount,
                Value<int?> receivedAmount = const Value.absent(),
                Value<int> changeAmount = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                required DateTime paidAt,
                Value<int> rowid = const Value.absent(),
              }) => OrderPaymentsCompanion.insert(
                id: id,
                storeId: storeId,
                orderId: orderId,
                shiftId: shiftId,
                cashierId: cashierId,
                partIndex: partIndex,
                splitLabel: splitLabel,
                method: method,
                amount: amount,
                receivedAmount: receivedAmount,
                changeAmount: changeAmount,
                referenceNumber: referenceNumber,
                paidAt: paidAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrderPaymentsTable, OrderPayment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OrderPaymentsTable,
                    OrderPayment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderPaymentsTable,
      OrderPayment,
      $$OrderPaymentsTableFilterComposer,
      $$OrderPaymentsTableOrderingComposer,
      $$OrderPaymentsTableAnnotationComposer,
      $$OrderPaymentsTableCreateCompanionBuilder,
      $$OrderPaymentsTableUpdateCompanionBuilder,
      (
        OrderPayment,
        BaseReferences<_$AppDatabase, $OrderPaymentsTable, OrderPayment>,
      ),
      OrderPayment,
      PrefetchHooks Function()
    >;
typedef $$CancelRequestsTableCreateCompanionBuilder =
    CancelRequestsCompanion Function({
      required String id,
      required String storeId,
      required String orderId,
      required String requestedById,
      Value<String?> approvedById,
      required String reason,
      Value<String> status,
      Value<String?> decisionNote,
      Value<DateTime?> decidedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CancelRequestsTableUpdateCompanionBuilder =
    CancelRequestsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> orderId,
      Value<String> requestedById,
      Value<String?> approvedById,
      Value<String> reason,
      Value<String> status,
      Value<String?> decisionNote,
      Value<DateTime?> decidedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CancelRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $CancelRequestsTable> {
  $$CancelRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestedById => $composableBuilder(
    column: $table.requestedById,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approvedById => $composableBuilder(
    column: $table.approvedById,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decisionNote => $composableBuilder(
    column: $table.decisionNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CancelRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $CancelRequestsTable> {
  $$CancelRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestedById => $composableBuilder(
    column: $table.requestedById,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approvedById => $composableBuilder(
    column: $table.approvedById,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decisionNote => $composableBuilder(
    column: $table.decisionNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CancelRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CancelRequestsTable> {
  $$CancelRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get requestedById => $composableBuilder(
    column: $table.requestedById,
    builder: (column) => column,
  );

  GeneratedColumn<String> get approvedById => $composableBuilder(
    column: $table.approvedById,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get decisionNote => $composableBuilder(
    column: $table.decisionNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CancelRequestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CancelRequestsTable,
          CancelRequest,
          $$CancelRequestsTableFilterComposer,
          $$CancelRequestsTableOrderingComposer,
          $$CancelRequestsTableAnnotationComposer,
          $$CancelRequestsTableCreateCompanionBuilder,
          $$CancelRequestsTableUpdateCompanionBuilder,
          (
            CancelRequest,
            BaseReferences<_$AppDatabase, $CancelRequestsTable, CancelRequest>,
          ),
          CancelRequest,
          PrefetchHooks Function()
        > {
  $$CancelRequestsTableTableManager(
    _$AppDatabase db,
    $CancelRequestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CancelRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CancelRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CancelRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> requestedById = const Value.absent(),
                Value<String?> approvedById = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> decisionNote = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CancelRequestsCompanion(
                id: id,
                storeId: storeId,
                orderId: orderId,
                requestedById: requestedById,
                approvedById: approvedById,
                reason: reason,
                status: status,
                decisionNote: decisionNote,
                decidedAt: decidedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String orderId,
                required String requestedById,
                Value<String?> approvedById = const Value.absent(),
                required String reason,
                Value<String> status = const Value.absent(),
                Value<String?> decisionNote = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CancelRequestsCompanion.insert(
                id: id,
                storeId: storeId,
                orderId: orderId,
                requestedById: requestedById,
                approvedById: approvedById,
                reason: reason,
                status: status,
                decisionNote: decisionNote,
                decidedAt: decidedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CancelRequestsTable, CancelRequest>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CancelRequestsTable,
                    CancelRequest
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CancelRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CancelRequestsTable,
      CancelRequest,
      $$CancelRequestsTableFilterComposer,
      $$CancelRequestsTableOrderingComposer,
      $$CancelRequestsTableAnnotationComposer,
      $$CancelRequestsTableCreateCompanionBuilder,
      $$CancelRequestsTableUpdateCompanionBuilder,
      (
        CancelRequest,
        BaseReferences<_$AppDatabase, $CancelRequestsTable, CancelRequest>,
      ),
      CancelRequest,
      PrefetchHooks Function()
    >;
typedef $$StoreSettingsLocalTableCreateCompanionBuilder =
    StoreSettingsLocalCompanion Function({
      required String storeId,
      Value<bool> enableTablesOrderType,
      Value<bool> enableKitchenReceipt,
      Value<bool> enableReservations,
      Value<String?> storeQrisImageUrl,
      Value<String?> localQrisPath,
      Value<String> timezone,
      Value<bool> taxEnabled,
      Value<double> taxRate,
      Value<bool> taxInclusive,
      Value<bool> serviceEnabled,
      Value<double> serviceRate,
      Value<int> roundingUnit,
      Value<double> cashierMaxDiscountPct,
      Value<int> cashDiffAlertThreshold,
      Value<double> lowStockThreshold,
      Value<String> txNotifMode,
      Value<int> txNotifMinAmount,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$StoreSettingsLocalTableUpdateCompanionBuilder =
    StoreSettingsLocalCompanion Function({
      Value<String> storeId,
      Value<bool> enableTablesOrderType,
      Value<bool> enableKitchenReceipt,
      Value<bool> enableReservations,
      Value<String?> storeQrisImageUrl,
      Value<String?> localQrisPath,
      Value<String> timezone,
      Value<bool> taxEnabled,
      Value<double> taxRate,
      Value<bool> taxInclusive,
      Value<bool> serviceEnabled,
      Value<double> serviceRate,
      Value<int> roundingUnit,
      Value<double> cashierMaxDiscountPct,
      Value<int> cashDiffAlertThreshold,
      Value<double> lowStockThreshold,
      Value<String> txNotifMode,
      Value<int> txNotifMinAmount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$StoreSettingsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $StoreSettingsLocalTable> {
  $$StoreSettingsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableTablesOrderType => $composableBuilder(
    column: $table.enableTablesOrderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableKitchenReceipt => $composableBuilder(
    column: $table.enableKitchenReceipt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableReservations => $composableBuilder(
    column: $table.enableReservations,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeQrisImageUrl => $composableBuilder(
    column: $table.storeQrisImageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localQrisPath => $composableBuilder(
    column: $table.localQrisPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get taxEnabled => $composableBuilder(
    column: $table.taxEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get taxInclusive => $composableBuilder(
    column: $table.taxInclusive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get serviceEnabled => $composableBuilder(
    column: $table.serviceEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get serviceRate => $composableBuilder(
    column: $table.serviceRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundingUnit => $composableBuilder(
    column: $table.roundingUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cashierMaxDiscountPct => $composableBuilder(
    column: $table.cashierMaxDiscountPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashDiffAlertThreshold => $composableBuilder(
    column: $table.cashDiffAlertThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get txNotifMode => $composableBuilder(
    column: $table.txNotifMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get txNotifMinAmount => $composableBuilder(
    column: $table.txNotifMinAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoreSettingsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $StoreSettingsLocalTable> {
  $$StoreSettingsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableTablesOrderType => $composableBuilder(
    column: $table.enableTablesOrderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableKitchenReceipt => $composableBuilder(
    column: $table.enableKitchenReceipt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableReservations => $composableBuilder(
    column: $table.enableReservations,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeQrisImageUrl => $composableBuilder(
    column: $table.storeQrisImageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localQrisPath => $composableBuilder(
    column: $table.localQrisPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get taxEnabled => $composableBuilder(
    column: $table.taxEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get taxInclusive => $composableBuilder(
    column: $table.taxInclusive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get serviceEnabled => $composableBuilder(
    column: $table.serviceEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get serviceRate => $composableBuilder(
    column: $table.serviceRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundingUnit => $composableBuilder(
    column: $table.roundingUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cashierMaxDiscountPct => $composableBuilder(
    column: $table.cashierMaxDiscountPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashDiffAlertThreshold => $composableBuilder(
    column: $table.cashDiffAlertThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get txNotifMode => $composableBuilder(
    column: $table.txNotifMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get txNotifMinAmount => $composableBuilder(
    column: $table.txNotifMinAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoreSettingsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoreSettingsLocalTable> {
  $$StoreSettingsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<bool> get enableTablesOrderType => $composableBuilder(
    column: $table.enableTablesOrderType,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enableKitchenReceipt => $composableBuilder(
    column: $table.enableKitchenReceipt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enableReservations => $composableBuilder(
    column: $table.enableReservations,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storeQrisImageUrl => $composableBuilder(
    column: $table.storeQrisImageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localQrisPath => $composableBuilder(
    column: $table.localQrisPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<bool> get taxEnabled => $composableBuilder(
    column: $table.taxEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<bool> get taxInclusive => $composableBuilder(
    column: $table.taxInclusive,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get serviceEnabled => $composableBuilder(
    column: $table.serviceEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get serviceRate => $composableBuilder(
    column: $table.serviceRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get roundingUnit => $composableBuilder(
    column: $table.roundingUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cashierMaxDiscountPct => $composableBuilder(
    column: $table.cashierMaxDiscountPct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashDiffAlertThreshold => $composableBuilder(
    column: $table.cashDiffAlertThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<String> get txNotifMode => $composableBuilder(
    column: $table.txNotifMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get txNotifMinAmount => $composableBuilder(
    column: $table.txNotifMinAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StoreSettingsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoreSettingsLocalTable,
          StoreSettingsLocalData,
          $$StoreSettingsLocalTableFilterComposer,
          $$StoreSettingsLocalTableOrderingComposer,
          $$StoreSettingsLocalTableAnnotationComposer,
          $$StoreSettingsLocalTableCreateCompanionBuilder,
          $$StoreSettingsLocalTableUpdateCompanionBuilder,
          (
            StoreSettingsLocalData,
            BaseReferences<
              _$AppDatabase,
              $StoreSettingsLocalTable,
              StoreSettingsLocalData
            >,
          ),
          StoreSettingsLocalData,
          PrefetchHooks Function()
        > {
  $$StoreSettingsLocalTableTableManager(
    _$AppDatabase db,
    $StoreSettingsLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoreSettingsLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoreSettingsLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoreSettingsLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> storeId = const Value.absent(),
                Value<bool> enableTablesOrderType = const Value.absent(),
                Value<bool> enableKitchenReceipt = const Value.absent(),
                Value<bool> enableReservations = const Value.absent(),
                Value<String?> storeQrisImageUrl = const Value.absent(),
                Value<String?> localQrisPath = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<bool> taxEnabled = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<bool> taxInclusive = const Value.absent(),
                Value<bool> serviceEnabled = const Value.absent(),
                Value<double> serviceRate = const Value.absent(),
                Value<int> roundingUnit = const Value.absent(),
                Value<double> cashierMaxDiscountPct = const Value.absent(),
                Value<int> cashDiffAlertThreshold = const Value.absent(),
                Value<double> lowStockThreshold = const Value.absent(),
                Value<String> txNotifMode = const Value.absent(),
                Value<int> txNotifMinAmount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreSettingsLocalCompanion(
                storeId: storeId,
                enableTablesOrderType: enableTablesOrderType,
                enableKitchenReceipt: enableKitchenReceipt,
                enableReservations: enableReservations,
                storeQrisImageUrl: storeQrisImageUrl,
                localQrisPath: localQrisPath,
                timezone: timezone,
                taxEnabled: taxEnabled,
                taxRate: taxRate,
                taxInclusive: taxInclusive,
                serviceEnabled: serviceEnabled,
                serviceRate: serviceRate,
                roundingUnit: roundingUnit,
                cashierMaxDiscountPct: cashierMaxDiscountPct,
                cashDiffAlertThreshold: cashDiffAlertThreshold,
                lowStockThreshold: lowStockThreshold,
                txNotifMode: txNotifMode,
                txNotifMinAmount: txNotifMinAmount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String storeId,
                Value<bool> enableTablesOrderType = const Value.absent(),
                Value<bool> enableKitchenReceipt = const Value.absent(),
                Value<bool> enableReservations = const Value.absent(),
                Value<String?> storeQrisImageUrl = const Value.absent(),
                Value<String?> localQrisPath = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<bool> taxEnabled = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<bool> taxInclusive = const Value.absent(),
                Value<bool> serviceEnabled = const Value.absent(),
                Value<double> serviceRate = const Value.absent(),
                Value<int> roundingUnit = const Value.absent(),
                Value<double> cashierMaxDiscountPct = const Value.absent(),
                Value<int> cashDiffAlertThreshold = const Value.absent(),
                Value<double> lowStockThreshold = const Value.absent(),
                Value<String> txNotifMode = const Value.absent(),
                Value<int> txNotifMinAmount = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => StoreSettingsLocalCompanion.insert(
                storeId: storeId,
                enableTablesOrderType: enableTablesOrderType,
                enableKitchenReceipt: enableKitchenReceipt,
                enableReservations: enableReservations,
                storeQrisImageUrl: storeQrisImageUrl,
                localQrisPath: localQrisPath,
                timezone: timezone,
                taxEnabled: taxEnabled,
                taxRate: taxRate,
                taxInclusive: taxInclusive,
                serviceEnabled: serviceEnabled,
                serviceRate: serviceRate,
                roundingUnit: roundingUnit,
                cashierMaxDiscountPct: cashierMaxDiscountPct,
                cashDiffAlertThreshold: cashDiffAlertThreshold,
                lowStockThreshold: lowStockThreshold,
                txNotifMode: txNotifMode,
                txNotifMinAmount: txNotifMinAmount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoreSettingsLocalTable, StoreSettingsLocalData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $StoreSettingsLocalTable,
                    StoreSettingsLocalData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoreSettingsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoreSettingsLocalTable,
      StoreSettingsLocalData,
      $$StoreSettingsLocalTableFilterComposer,
      $$StoreSettingsLocalTableOrderingComposer,
      $$StoreSettingsLocalTableAnnotationComposer,
      $$StoreSettingsLocalTableCreateCompanionBuilder,
      $$StoreSettingsLocalTableUpdateCompanionBuilder,
      (
        StoreSettingsLocalData,
        BaseReferences<
          _$AppDatabase,
          $StoreSettingsLocalTable,
          StoreSettingsLocalData
        >,
      ),
      StoreSettingsLocalData,
      PrefetchHooks Function()
    >;
typedef $$ReceiptSettingsLocalTableCreateCompanionBuilder =
    ReceiptSettingsLocalCompanion Function({
      required String storeId,
      Value<String?> logoUrl,
      Value<String?> localLogoPath,
      Value<String?> headerStoreName,
      Value<String?> address,
      Value<String?> phone,
      Value<String?> footerText,
      Value<bool> showCashierName,
      Value<bool> showTableNumber,
      Value<bool> showOrderType,
      Value<bool> showCustomerName,
      Value<bool> showTaxDetail,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReceiptSettingsLocalTableUpdateCompanionBuilder =
    ReceiptSettingsLocalCompanion Function({
      Value<String> storeId,
      Value<String?> logoUrl,
      Value<String?> localLogoPath,
      Value<String?> headerStoreName,
      Value<String?> address,
      Value<String?> phone,
      Value<String?> footerText,
      Value<bool> showCashierName,
      Value<bool> showTableNumber,
      Value<bool> showOrderType,
      Value<bool> showCustomerName,
      Value<bool> showTaxDetail,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ReceiptSettingsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptSettingsLocalTable> {
  $$ReceiptSettingsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logoUrl => $composableBuilder(
    column: $table.logoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localLogoPath => $composableBuilder(
    column: $table.localLogoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headerStoreName => $composableBuilder(
    column: $table.headerStoreName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get footerText => $composableBuilder(
    column: $table.footerText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showCashierName => $composableBuilder(
    column: $table.showCashierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showTableNumber => $composableBuilder(
    column: $table.showTableNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showOrderType => $composableBuilder(
    column: $table.showOrderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showCustomerName => $composableBuilder(
    column: $table.showCustomerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showTaxDetail => $composableBuilder(
    column: $table.showTaxDetail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReceiptSettingsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptSettingsLocalTable> {
  $$ReceiptSettingsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logoUrl => $composableBuilder(
    column: $table.logoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localLogoPath => $composableBuilder(
    column: $table.localLogoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headerStoreName => $composableBuilder(
    column: $table.headerStoreName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get footerText => $composableBuilder(
    column: $table.footerText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showCashierName => $composableBuilder(
    column: $table.showCashierName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showTableNumber => $composableBuilder(
    column: $table.showTableNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showOrderType => $composableBuilder(
    column: $table.showOrderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showCustomerName => $composableBuilder(
    column: $table.showCustomerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showTaxDetail => $composableBuilder(
    column: $table.showTaxDetail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceiptSettingsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptSettingsLocalTable> {
  $$ReceiptSettingsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get logoUrl =>
      $composableBuilder(column: $table.logoUrl, builder: (column) => column);

  GeneratedColumn<String> get localLogoPath => $composableBuilder(
    column: $table.localLogoPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get headerStoreName => $composableBuilder(
    column: $table.headerStoreName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get footerText => $composableBuilder(
    column: $table.footerText,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showCashierName => $composableBuilder(
    column: $table.showCashierName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showTableNumber => $composableBuilder(
    column: $table.showTableNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showOrderType => $composableBuilder(
    column: $table.showOrderType,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showCustomerName => $composableBuilder(
    column: $table.showCustomerName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showTaxDetail => $composableBuilder(
    column: $table.showTaxDetail,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReceiptSettingsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptSettingsLocalTable,
          ReceiptSettingsLocalData,
          $$ReceiptSettingsLocalTableFilterComposer,
          $$ReceiptSettingsLocalTableOrderingComposer,
          $$ReceiptSettingsLocalTableAnnotationComposer,
          $$ReceiptSettingsLocalTableCreateCompanionBuilder,
          $$ReceiptSettingsLocalTableUpdateCompanionBuilder,
          (
            ReceiptSettingsLocalData,
            BaseReferences<
              _$AppDatabase,
              $ReceiptSettingsLocalTable,
              ReceiptSettingsLocalData
            >,
          ),
          ReceiptSettingsLocalData,
          PrefetchHooks Function()
        > {
  $$ReceiptSettingsLocalTableTableManager(
    _$AppDatabase db,
    $ReceiptSettingsLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptSettingsLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptSettingsLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReceiptSettingsLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> storeId = const Value.absent(),
                Value<String?> logoUrl = const Value.absent(),
                Value<String?> localLogoPath = const Value.absent(),
                Value<String?> headerStoreName = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> footerText = const Value.absent(),
                Value<bool> showCashierName = const Value.absent(),
                Value<bool> showTableNumber = const Value.absent(),
                Value<bool> showOrderType = const Value.absent(),
                Value<bool> showCustomerName = const Value.absent(),
                Value<bool> showTaxDetail = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptSettingsLocalCompanion(
                storeId: storeId,
                logoUrl: logoUrl,
                localLogoPath: localLogoPath,
                headerStoreName: headerStoreName,
                address: address,
                phone: phone,
                footerText: footerText,
                showCashierName: showCashierName,
                showTableNumber: showTableNumber,
                showOrderType: showOrderType,
                showCustomerName: showCustomerName,
                showTaxDetail: showTaxDetail,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String storeId,
                Value<String?> logoUrl = const Value.absent(),
                Value<String?> localLogoPath = const Value.absent(),
                Value<String?> headerStoreName = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> footerText = const Value.absent(),
                Value<bool> showCashierName = const Value.absent(),
                Value<bool> showTableNumber = const Value.absent(),
                Value<bool> showOrderType = const Value.absent(),
                Value<bool> showCustomerName = const Value.absent(),
                Value<bool> showTaxDetail = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReceiptSettingsLocalCompanion.insert(
                storeId: storeId,
                logoUrl: logoUrl,
                localLogoPath: localLogoPath,
                headerStoreName: headerStoreName,
                address: address,
                phone: phone,
                footerText: footerText,
                showCashierName: showCashierName,
                showTableNumber: showTableNumber,
                showOrderType: showOrderType,
                showCustomerName: showCustomerName,
                showTaxDetail: showTaxDetail,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ReceiptSettingsLocalTable,
                    ReceiptSettingsLocalData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReceiptSettingsLocalTable,
                    ReceiptSettingsLocalData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReceiptSettingsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptSettingsLocalTable,
      ReceiptSettingsLocalData,
      $$ReceiptSettingsLocalTableFilterComposer,
      $$ReceiptSettingsLocalTableOrderingComposer,
      $$ReceiptSettingsLocalTableAnnotationComposer,
      $$ReceiptSettingsLocalTableCreateCompanionBuilder,
      $$ReceiptSettingsLocalTableUpdateCompanionBuilder,
      (
        ReceiptSettingsLocalData,
        BaseReferences<
          _$AppDatabase,
          $ReceiptSettingsLocalTable,
          ReceiptSettingsLocalData
        >,
      ),
      ReceiptSettingsLocalData,
      PrefetchHooks Function()
    >;
typedef $$PrintLogsTableCreateCompanionBuilder = PrintLogsCompanion Function({
  required String id,
  required String storeId,
  Value<String?> orderId,
  Value<String?> shiftId,
  required String userId,
  Value<String?> deviceId,
  required String printType,
  Value<int> copyNumber,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$PrintLogsTableUpdateCompanionBuilder = PrintLogsCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String?> orderId,
  Value<String?> shiftId,
  Value<String> userId,
  Value<String?> deviceId,
  Value<String> printType,
  Value<int> copyNumber,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$PrintLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PrintLogsTable> {
  $$PrintLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get printType => $composableBuilder(
    column: $table.printType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get copyNumber => $composableBuilder(
    column: $table.copyNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrintLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrintLogsTable> {
  $$PrintLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get printType => $composableBuilder(
    column: $table.printType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get copyNumber => $composableBuilder(
    column: $table.copyNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrintLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrintLogsTable> {
  $$PrintLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get shiftId =>
      $composableBuilder(column: $table.shiftId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get printType =>
      $composableBuilder(column: $table.printType, builder: (column) => column);

  GeneratedColumn<int> get copyNumber => $composableBuilder(
    column: $table.copyNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PrintLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrintLogsTable,
          PrintLog,
          $$PrintLogsTableFilterComposer,
          $$PrintLogsTableOrderingComposer,
          $$PrintLogsTableAnnotationComposer,
          $$PrintLogsTableCreateCompanionBuilder,
          $$PrintLogsTableUpdateCompanionBuilder,
          (PrintLog, BaseReferences<_$AppDatabase, $PrintLogsTable, PrintLog>),
          PrintLog,
          PrefetchHooks Function()
        > {
  $$PrintLogsTableTableManager(_$AppDatabase db, $PrintLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrintLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrintLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrintLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String> printType = const Value.absent(),
                Value<int> copyNumber = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrintLogsCompanion(
                id: id,
                storeId: storeId,
                orderId: orderId,
                shiftId: shiftId,
                userId: userId,
                deviceId: deviceId,
                printType: printType,
                copyNumber: copyNumber,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                Value<String?> orderId = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                required String userId,
                Value<String?> deviceId = const Value.absent(),
                required String printType,
                Value<int> copyNumber = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PrintLogsCompanion.insert(
                id: id,
                storeId: storeId,
                orderId: orderId,
                shiftId: shiftId,
                userId: userId,
                deviceId: deviceId,
                printType: printType,
                copyNumber: copyNumber,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrintLogsTable, PrintLog>(table),
                  BaseReferences<_$AppDatabase, $PrintLogsTable, PrintLog>(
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

typedef $$PrintLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrintLogsTable,
      PrintLog,
      $$PrintLogsTableFilterComposer,
      $$PrintLogsTableOrderingComposer,
      $$PrintLogsTableAnnotationComposer,
      $$PrintLogsTableCreateCompanionBuilder,
      $$PrintLogsTableUpdateCompanionBuilder,
      (PrintLog, BaseReferences<_$AppDatabase, $PrintLogsTable, PrintLog>),
      PrintLog,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  required String mutationId,
  required String kind,
  required String entityType,
  required String entityId,
  required String action,
  Value<String?> endpoint,
  Value<String?> method,
  required String payloadJson,
  required DateTime clientUpdatedAt,
  required String status,
  Value<String?> approvalAction,
  Value<String?> errorCode,
  Value<String?> errorMessage,
  Value<int> retryCount,
  required DateTime createdAt,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  Value<String> mutationId,
  Value<String> kind,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> action,
  Value<String?> endpoint,
  Value<String?> method,
  Value<String> payloadJson,
  Value<DateTime> clientUpdatedAt,
  Value<String> status,
  Value<String?> approvalAction,
  Value<String?> errorCode,
  Value<String?> errorMessage,
  Value<int> retryCount,
  Value<DateTime> createdAt,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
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

  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approvalAction => $composableBuilder(
    column: $table.approvalAction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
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

  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approvalAction => $composableBuilder(
    column: $table.approvalAction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get endpoint =>
      $composableBuilder(column: $table.endpoint, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get approvalAction => $composableBuilder(
    column: $table.approvalAction,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> mutationId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String?> endpoint = const Value.absent(),
                Value<String?> method = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> clientUpdatedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> approvalAction = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                mutationId: mutationId,
                kind: kind,
                entityType: entityType,
                entityId: entityId,
                action: action,
                endpoint: endpoint,
                method: method,
                payloadJson: payloadJson,
                clientUpdatedAt: clientUpdatedAt,
                status: status,
                approvalAction: approvalAction,
                errorCode: errorCode,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String mutationId,
                required String kind,
                required String entityType,
                required String entityId,
                required String action,
                Value<String?> endpoint = const Value.absent(),
                Value<String?> method = const Value.absent(),
                required String payloadJson,
                required DateTime clientUpdatedAt,
                required String status,
                Value<String?> approvalAction = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                required DateTime createdAt,
              }) => SyncOutboxCompanion.insert(
                id: id,
                mutationId: mutationId,
                kind: kind,
                entityType: entityType,
                entityId: entityId,
                action: action,
                endpoint: endpoint,
                method: method,
                payloadJson: payloadJson,
                clientUpdatedAt: clientUpdatedAt,
                status: status,
                approvalAction: approvalAction,
                errorCode: errorCode,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;
typedef $$AppPrefsTableCreateCompanionBuilder = AppPrefsCompanion Function({
  required String key,
  required String valueJson,
  Value<int> rowid,
});
typedef $$AppPrefsTableUpdateCompanionBuilder = AppPrefsCompanion Function({
  Value<String> key,
  Value<String> valueJson,
  Value<int> rowid,
});

class $$AppPrefsTableFilterComposer
    extends Composer<_$AppDatabase, $AppPrefsTable> {
  $$AppPrefsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPrefsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPrefsTable> {
  $$AppPrefsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPrefsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPrefsTable> {
  $$AppPrefsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $$AppPrefsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPrefsTable,
          AppPref,
          $$AppPrefsTableFilterComposer,
          $$AppPrefsTableOrderingComposer,
          $$AppPrefsTableAnnotationComposer,
          $$AppPrefsTableCreateCompanionBuilder,
          $$AppPrefsTableUpdateCompanionBuilder,
          (AppPref, BaseReferences<_$AppDatabase, $AppPrefsTable, AppPref>),
          AppPref,
          PrefetchHooks Function()
        > {
  $$AppPrefsTableTableManager(_$AppDatabase db, $AppPrefsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPrefsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPrefsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPrefsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> valueJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppPrefsCompanion(key: key, valueJson: valueJson, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                Value<int> rowid = const Value.absent(),
              }) => AppPrefsCompanion.insert(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPrefsTable, AppPref>(table),
                  BaseReferences<_$AppDatabase, $AppPrefsTable, AppPref>(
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

typedef $$AppPrefsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPrefsTable,
      AppPref,
      $$AppPrefsTableFilterComposer,
      $$AppPrefsTableOrderingComposer,
      $$AppPrefsTableAnnotationComposer,
      $$AppPrefsTableCreateCompanionBuilder,
      $$AppPrefsTableUpdateCompanionBuilder,
      (AppPref, BaseReferences<_$AppDatabase, $AppPrefsTable, AppPref>),
      AppPref,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoresTableTableManager get stores =>
      $$StoresTableTableManager(_db, _db.stores);
  $$LocalSessionsTableTableManager get localSessions =>
      $$LocalSessionsTableTableManager(_db, _db.localSessions);
  $$StaffDirectoryTableTableManager get staffDirectory =>
      $$StaffDirectoryTableTableManager(_db, _db.staffDirectory);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$VariantGroupsTableTableManager get variantGroups =>
      $$VariantGroupsTableTableManager(_db, _db.variantGroups);
  $$VariantOptionsTableTableManager get variantOptions =>
      $$VariantOptionsTableTableManager(_db, _db.variantOptions);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductVariantGroupsTableTableManager get productVariantGroups =>
      $$ProductVariantGroupsTableTableManager(_db, _db.productVariantGroups);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$ShiftsTableTableManager get shifts =>
      $$ShiftsTableTableManager(_db, _db.shifts);
  $$CashMovementsTableTableManager get cashMovements =>
      $$CashMovementsTableTableManager(_db, _db.cashMovements);
  $$ReservationsTableTableManager get reservations =>
      $$ReservationsTableTableManager(_db, _db.reservations);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db, _db.orders);
  $$OrderItemsTableTableManager get orderItems =>
      $$OrderItemsTableTableManager(_db, _db.orderItems);
  $$OrderItemOptionsTableTableManager get orderItemOptions =>
      $$OrderItemOptionsTableTableManager(_db, _db.orderItemOptions);
  $$OrderPaymentsTableTableManager get orderPayments =>
      $$OrderPaymentsTableTableManager(_db, _db.orderPayments);
  $$CancelRequestsTableTableManager get cancelRequests =>
      $$CancelRequestsTableTableManager(_db, _db.cancelRequests);
  $$StoreSettingsLocalTableTableManager get storeSettingsLocal =>
      $$StoreSettingsLocalTableTableManager(_db, _db.storeSettingsLocal);
  $$ReceiptSettingsLocalTableTableManager get receiptSettingsLocal =>
      $$ReceiptSettingsLocalTableTableManager(_db, _db.receiptSettingsLocal);
  $$PrintLogsTableTableManager get printLogs =>
      $$PrintLogsTableTableManager(_db, _db.printLogs);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$AppPrefsTableTableManager get appPrefs =>
      $$AppPrefsTableTableManager(_db, _db.appPrefs);
}
