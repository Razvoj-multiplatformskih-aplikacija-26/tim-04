// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $StoredRequestsTable extends StoredRequests with TableInfo<$StoredRequestsTable, StoredRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_requests';
  @override
  VerificationContext validateIntegrity(Insertable<StoredRequest> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredRequest(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $StoredRequestsTable createAlias(String alias) {
    return $StoredRequestsTable(attachedDatabase, alias);
  }
}

class StoredRequest extends DataClass implements Insertable<StoredRequest> {
  final String id;
  final String contract;
  const StoredRequest({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredRequestsCompanion toCompanion(bool nullToAbsent) {
    return StoredRequestsCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredRequest.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredRequest(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id), 'contract': serializer.toJson<String>(contract)};
  }

  StoredRequest copyWith({String? id, String? contract}) =>
      StoredRequest(id: id ?? this.id, contract: contract ?? this.contract);
  StoredRequest copyWithCompanion(StoredRequestsCompanion data) {
    return StoredRequest(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredRequest(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is StoredRequest && other.id == this.id && other.contract == this.contract);
}

class StoredRequestsCompanion extends UpdateCompanion<StoredRequest> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredRequestsCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredRequestsCompanion.insert({required String id, required String contract, this.rowid = const Value.absent()})
    : id = Value(id),
      contract = Value(contract);
  static Insertable<StoredRequest> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredRequestsCompanion copyWith({Value<String>? id, Value<String>? contract, Value<int>? rowid}) {
    return StoredRequestsCompanion(id: id ?? this.id, contract: contract ?? this.contract, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredRequestsCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredAnimalsTable extends StoredAnimals with TableInfo<$StoredAnimalsTable, StoredAnimal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredAnimalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_animals';
  @override
  VerificationContext validateIntegrity(Insertable<StoredAnimal> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredAnimal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredAnimal(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $StoredAnimalsTable createAlias(String alias) {
    return $StoredAnimalsTable(attachedDatabase, alias);
  }
}

class StoredAnimal extends DataClass implements Insertable<StoredAnimal> {
  final String id;
  final String contract;
  const StoredAnimal({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredAnimalsCompanion toCompanion(bool nullToAbsent) {
    return StoredAnimalsCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredAnimal.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredAnimal(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id), 'contract': serializer.toJson<String>(contract)};
  }

  StoredAnimal copyWith({String? id, String? contract}) =>
      StoredAnimal(id: id ?? this.id, contract: contract ?? this.contract);
  StoredAnimal copyWithCompanion(StoredAnimalsCompanion data) {
    return StoredAnimal(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredAnimal(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is StoredAnimal && other.id == this.id && other.contract == this.contract);
}

class StoredAnimalsCompanion extends UpdateCompanion<StoredAnimal> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredAnimalsCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredAnimalsCompanion.insert({required String id, required String contract, this.rowid = const Value.absent()})
    : id = Value(id),
      contract = Value(contract);
  static Insertable<StoredAnimal> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredAnimalsCompanion copyWith({Value<String>? id, Value<String>? contract, Value<int>? rowid}) {
    return StoredAnimalsCompanion(id: id ?? this.id, contract: contract ?? this.contract, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredAnimalsCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignedInUsersTable extends SignedInUsers with TableInfo<$SignedInUsersTable, SignedInUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignedInUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signed_in_users';
  @override
  VerificationContext validateIntegrity(Insertable<SignedInUser> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignedInUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignedInUser(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $SignedInUsersTable createAlias(String alias) {
    return $SignedInUsersTable(attachedDatabase, alias);
  }
}

class SignedInUser extends DataClass implements Insertable<SignedInUser> {
  final String id;
  final String contract;
  const SignedInUser({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  SignedInUsersCompanion toCompanion(bool nullToAbsent) {
    return SignedInUsersCompanion(id: Value(id), contract: Value(contract));
  }

  factory SignedInUser.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignedInUser(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id), 'contract': serializer.toJson<String>(contract)};
  }

  SignedInUser copyWith({String? id, String? contract}) =>
      SignedInUser(id: id ?? this.id, contract: contract ?? this.contract);
  SignedInUser copyWithCompanion(SignedInUsersCompanion data) {
    return SignedInUser(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUser(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is SignedInUser && other.id == this.id && other.contract == this.contract);
}

class SignedInUsersCompanion extends UpdateCompanion<SignedInUser> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const SignedInUsersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignedInUsersCompanion.insert({required String id, required String contract, this.rowid = const Value.absent()})
    : id = Value(id),
      contract = Value(contract);
  static Insertable<SignedInUser> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignedInUsersCompanion copyWith({Value<String>? id, Value<String>? contract, Value<int>? rowid}) {
    return SignedInUsersCompanion(id: id ?? this.id, contract: contract ?? this.contract, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUsersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RefreshesTable extends Refreshes with TableInfo<$RefreshesTable, Refreshe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefreshesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _whatMeta = const VerificationMeta('what');
  @override
  late final GeneratedColumn<String> what = GeneratedColumn<String>(
    'what',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta('refreshedAt');
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [what, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refreshes';
  @override
  VerificationContext validateIntegrity(Insertable<Refreshe> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('what')) {
      context.handle(_whatMeta, what.isAcceptableOrUnknown(data['what']!, _whatMeta));
    } else if (isInserting) {
      context.missing(_whatMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(_refreshedAtMeta, refreshedAt.isAcceptableOrUnknown(data['refreshed_at']!, _refreshedAtMeta));
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {what};
  @override
  Refreshe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Refreshe(
      what: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}what'])!,
      refreshedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}refreshed_at'])!,
    );
  }

  @override
  $RefreshesTable createAlias(String alias) {
    return $RefreshesTable(attachedDatabase, alias);
  }
}

class Refreshe extends DataClass implements Insertable<Refreshe> {
  final String what;
  final DateTime refreshedAt;
  const Refreshe({required this.what, required this.refreshedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['what'] = Variable<String>(what);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  RefreshesCompanion toCompanion(bool nullToAbsent) {
    return RefreshesCompanion(what: Value(what), refreshedAt: Value(refreshedAt));
  }

  factory Refreshe.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Refreshe(
      what: serializer.fromJson<String>(json['what']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'what': serializer.toJson<String>(what),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  Refreshe copyWith({String? what, DateTime? refreshedAt}) =>
      Refreshe(what: what ?? this.what, refreshedAt: refreshedAt ?? this.refreshedAt);
  Refreshe copyWithCompanion(RefreshesCompanion data) {
    return Refreshe(
      what: data.what.present ? data.what.value : this.what,
      refreshedAt: data.refreshedAt.present ? data.refreshedAt.value : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Refreshe(')
          ..write('what: $what, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(what, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Refreshe && other.what == this.what && other.refreshedAt == this.refreshedAt);
}

class RefreshesCompanion extends UpdateCompanion<Refreshe> {
  final Value<String> what;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const RefreshesCompanion({
    this.what = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RefreshesCompanion.insert({required String what, required DateTime refreshedAt, this.rowid = const Value.absent()})
    : what = Value(what),
      refreshedAt = Value(refreshedAt);
  static Insertable<Refreshe> custom({
    Expression<String>? what,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (what != null) 'what': what,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RefreshesCompanion copyWith({Value<String>? what, Value<DateTime>? refreshedAt, Value<int>? rowid}) {
    return RefreshesCompanion(
      what: what ?? this.what,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (what.present) {
      map['what'] = Variable<String>(what.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefreshesCompanion(')
          ..write('what: $what, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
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
  static const VerificationMeta _requestIdMeta = const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _animalIdMeta = const VerificationMeta('animalId');
  @override
  late final GeneratedColumn<String> animalId = GeneratedColumn<String>(
    'animal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemMeta = const VerificationMeta('problem');
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, idempotencyKey, userId, requestId, animalId, kind, createdAt, problem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(data['idempotency_key']!, _idempotencyKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta, requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('animal_id')) {
      context.handle(_animalIdMeta, animalId.isAcceptableOrUnknown(data['animal_id']!, _animalIdMeta));
    } else if (isInserting) {
      context.missing(_animalIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('problem')) {
      context.handle(_problemMeta, problem.isAcceptableOrUnknown(data['problem']!, _problemMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      requestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      animalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}animal_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      problem: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}problem']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String idempotencyKey;
  final String userId;
  final String requestId;
  final String animalId;
  final String kind;
  final DateTime createdAt;
  final String? problem;
  const OutboxData({
    required this.id,
    required this.idempotencyKey,
    required this.userId,
    required this.requestId,
    required this.animalId,
    required this.kind,
    required this.createdAt,
    this.problem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['user_id'] = Variable<String>(userId);
    map['request_id'] = Variable<String>(requestId);
    map['animal_id'] = Variable<String>(animalId);
    map['kind'] = Variable<String>(kind);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      userId: Value(userId),
      requestId: Value(requestId),
      animalId: Value(animalId),
      kind: Value(kind),
      createdAt: Value(createdAt),
      problem: problem == null && nullToAbsent ? const Value.absent() : Value(problem),
    );
  }

  factory OutboxData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      userId: serializer.fromJson<String>(json['userId']),
      requestId: serializer.fromJson<String>(json['requestId']),
      animalId: serializer.fromJson<String>(json['animalId']),
      kind: serializer.fromJson<String>(json['kind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      problem: serializer.fromJson<String?>(json['problem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'userId': serializer.toJson<String>(userId),
      'requestId': serializer.toJson<String>(requestId),
      'animalId': serializer.toJson<String>(animalId),
      'kind': serializer.toJson<String>(kind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'problem': serializer.toJson<String?>(problem),
    };
  }

  OutboxData copyWith({
    int? id,
    String? idempotencyKey,
    String? userId,
    String? requestId,
    String? animalId,
    String? kind,
    DateTime? createdAt,
    Value<String?> problem = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    userId: userId ?? this.userId,
    requestId: requestId ?? this.requestId,
    animalId: animalId ?? this.animalId,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
    problem: problem.present ? problem.value : this.problem,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present ? data.idempotencyKey.value : this.idempotencyKey,
      userId: data.userId.present ? data.userId.value : this.userId,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      animalId: data.animalId.present ? data.animalId.value : this.animalId,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      problem: data.problem.present ? data.problem.value : this.problem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('userId: $userId, ')
          ..write('requestId: $requestId, ')
          ..write('animalId: $animalId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idempotencyKey, userId, requestId, animalId, kind, createdAt, problem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.userId == this.userId &&
          other.requestId == this.requestId &&
          other.animalId == this.animalId &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt &&
          other.problem == this.problem);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> userId;
  final Value<String> requestId;
  final Value<String> animalId;
  final Value<String> kind;
  final Value<DateTime> createdAt;
  final Value<String?> problem;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.userId = const Value.absent(),
    this.requestId = const Value.absent(),
    this.animalId = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.problem = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String userId,
    required String requestId,
    required String animalId,
    required String kind,
    required DateTime createdAt,
    this.problem = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       userId = Value(userId),
       requestId = Value(requestId),
       animalId = Value(animalId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? userId,
    Expression<String>? requestId,
    Expression<String>? animalId,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<String>? problem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (userId != null) 'user_id': userId,
      if (requestId != null) 'request_id': requestId,
      if (animalId != null) 'animal_id': animalId,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (problem != null) 'problem': problem,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? userId,
    Value<String>? requestId,
    Value<String>? animalId,
    Value<String>? kind,
    Value<DateTime>? createdAt,
    Value<String?>? problem,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      userId: userId ?? this.userId,
      requestId: requestId ?? this.requestId,
      animalId: animalId ?? this.animalId,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      problem: problem ?? this.problem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (animalId.present) {
      map['animal_id'] = Variable<String>(animalId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('userId: $userId, ')
          ..write('requestId: $requestId, ')
          ..write('animalId: $animalId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredRequestsTable storedRequests = $StoredRequestsTable(this);
  late final $StoredAnimalsTable storedAnimals = $StoredAnimalsTable(this);
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  late final $RefreshesTable refreshes = $RefreshesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [storedRequests, storedAnimals, signedInUsers, refreshes, outbox];
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$StoredRequestsTableCreateCompanionBuilder = StoredRequestsCompanion Function({
  required String id,
  required String contract,
  Value<int> rowid,
});
typedef $$StoredRequestsTableUpdateCompanionBuilder = StoredRequestsCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<int> rowid,
});

class $$StoredRequestsTableFilterComposer extends Composer<_$LocalDatabase, $StoredRequestsTable> {
  $$StoredRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$StoredRequestsTableOrderingComposer extends Composer<_$LocalDatabase, $StoredRequestsTable> {
  $$StoredRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$StoredRequestsTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredRequestsTable> {
  $$StoredRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredRequestsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredRequestsTable,
          StoredRequest,
          $$StoredRequestsTableFilterComposer,
          $$StoredRequestsTableOrderingComposer,
          $$StoredRequestsTableAnnotationComposer,
          $$StoredRequestsTableCreateCompanionBuilder,
          $$StoredRequestsTableUpdateCompanionBuilder,
          (StoredRequest, BaseReferences<_$LocalDatabase, $StoredRequestsTable, StoredRequest>),
          StoredRequest,
          PrefetchHooks Function()
        > {
  $$StoredRequestsTableTableManager(_$LocalDatabase db, $StoredRequestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredRequestsCompanion(id: id, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => StoredRequestsCompanion.insert(id: id, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredRequestsTable,
      StoredRequest,
      $$StoredRequestsTableFilterComposer,
      $$StoredRequestsTableOrderingComposer,
      $$StoredRequestsTableAnnotationComposer,
      $$StoredRequestsTableCreateCompanionBuilder,
      $$StoredRequestsTableUpdateCompanionBuilder,
      (StoredRequest, BaseReferences<_$LocalDatabase, $StoredRequestsTable, StoredRequest>),
      StoredRequest,
      PrefetchHooks Function()
    >;
typedef $$StoredAnimalsTableCreateCompanionBuilder = StoredAnimalsCompanion Function({
  required String id,
  required String contract,
  Value<int> rowid,
});
typedef $$StoredAnimalsTableUpdateCompanionBuilder = StoredAnimalsCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<int> rowid,
});

class $$StoredAnimalsTableFilterComposer extends Composer<_$LocalDatabase, $StoredAnimalsTable> {
  $$StoredAnimalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$StoredAnimalsTableOrderingComposer extends Composer<_$LocalDatabase, $StoredAnimalsTable> {
  $$StoredAnimalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$StoredAnimalsTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredAnimalsTable> {
  $$StoredAnimalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredAnimalsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredAnimalsTable,
          StoredAnimal,
          $$StoredAnimalsTableFilterComposer,
          $$StoredAnimalsTableOrderingComposer,
          $$StoredAnimalsTableAnnotationComposer,
          $$StoredAnimalsTableCreateCompanionBuilder,
          $$StoredAnimalsTableUpdateCompanionBuilder,
          (StoredAnimal, BaseReferences<_$LocalDatabase, $StoredAnimalsTable, StoredAnimal>),
          StoredAnimal,
          PrefetchHooks Function()
        > {
  $$StoredAnimalsTableTableManager(_$LocalDatabase db, $StoredAnimalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredAnimalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredAnimalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredAnimalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredAnimalsCompanion(id: id, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => StoredAnimalsCompanion.insert(id: id, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredAnimalsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredAnimalsTable,
      StoredAnimal,
      $$StoredAnimalsTableFilterComposer,
      $$StoredAnimalsTableOrderingComposer,
      $$StoredAnimalsTableAnnotationComposer,
      $$StoredAnimalsTableCreateCompanionBuilder,
      $$StoredAnimalsTableUpdateCompanionBuilder,
      (StoredAnimal, BaseReferences<_$LocalDatabase, $StoredAnimalsTable, StoredAnimal>),
      StoredAnimal,
      PrefetchHooks Function()
    >;
typedef $$SignedInUsersTableCreateCompanionBuilder = SignedInUsersCompanion Function({
  required String id,
  required String contract,
  Value<int> rowid,
});
typedef $$SignedInUsersTableUpdateCompanionBuilder = SignedInUsersCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<int> rowid,
});

class $$SignedInUsersTableFilterComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$SignedInUsersTableOrderingComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$SignedInUsersTableAnnotationComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$SignedInUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SignedInUsersTable,
          SignedInUser,
          $$SignedInUsersTableFilterComposer,
          $$SignedInUsersTableOrderingComposer,
          $$SignedInUsersTableAnnotationComposer,
          $$SignedInUsersTableCreateCompanionBuilder,
          $$SignedInUsersTableUpdateCompanionBuilder,
          (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
          SignedInUser,
          PrefetchHooks Function()
        > {
  $$SignedInUsersTableTableManager(_$LocalDatabase db, $SignedInUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SignedInUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SignedInUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SignedInUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion(id: id, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion.insert(id: id, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignedInUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SignedInUsersTable,
      SignedInUser,
      $$SignedInUsersTableFilterComposer,
      $$SignedInUsersTableOrderingComposer,
      $$SignedInUsersTableAnnotationComposer,
      $$SignedInUsersTableCreateCompanionBuilder,
      $$SignedInUsersTableUpdateCompanionBuilder,
      (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
      SignedInUser,
      PrefetchHooks Function()
    >;
typedef $$RefreshesTableCreateCompanionBuilder = RefreshesCompanion Function({
  required String what,
  required DateTime refreshedAt,
  Value<int> rowid,
});
typedef $$RefreshesTableUpdateCompanionBuilder = RefreshesCompanion Function({
  Value<String> what,
  Value<DateTime> refreshedAt,
  Value<int> rowid,
});

class $$RefreshesTableFilterComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get what => $composableBuilder(column: $table.what, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnFilters(column));
}

class $$RefreshesTableOrderingComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get what =>
      $composableBuilder(column: $table.what, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnOrderings(column));
}

class $$RefreshesTableAnnotationComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get what => $composableBuilder(column: $table.what, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => column);
}

class $$RefreshesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RefreshesTable,
          Refreshe,
          $$RefreshesTableFilterComposer,
          $$RefreshesTableOrderingComposer,
          $$RefreshesTableAnnotationComposer,
          $$RefreshesTableCreateCompanionBuilder,
          $$RefreshesTableUpdateCompanionBuilder,
          (Refreshe, BaseReferences<_$LocalDatabase, $RefreshesTable, Refreshe>),
          Refreshe,
          PrefetchHooks Function()
        > {
  $$RefreshesTableTableManager(_$LocalDatabase db, $RefreshesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RefreshesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RefreshesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RefreshesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> what = const Value.absent(),
            Value<DateTime> refreshedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion(what: what, refreshedAt: refreshedAt, rowid: rowid),
          createCompanionCallback: ({
            required String what,
            required DateTime refreshedAt,
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion.insert(what: what, refreshedAt: refreshedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RefreshesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RefreshesTable,
      Refreshe,
      $$RefreshesTableFilterComposer,
      $$RefreshesTableOrderingComposer,
      $$RefreshesTableAnnotationComposer,
      $$RefreshesTableCreateCompanionBuilder,
      $$RefreshesTableUpdateCompanionBuilder,
      (Refreshe, BaseReferences<_$LocalDatabase, $RefreshesTable, Refreshe>),
      Refreshe,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String idempotencyKey,
  required String userId,
  required String requestId,
  required String animalId,
  required String kind,
  required DateTime createdAt,
  Value<String?> problem,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> idempotencyKey,
  Value<String> userId,
  Value<String> requestId,
  Value<String> animalId,
  Value<String> kind,
  Value<DateTime> createdAt,
  Value<String?> problem,
});

class $$OutboxTableFilterComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get animalId =>
      $composableBuilder(column: $table.animalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get animalId =>
      $composableBuilder(column: $table.animalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get requestId => $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<String> get animalId => $composableBuilder(column: $table.animalId, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get problem => $composableBuilder(column: $table.problem, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> requestId = const Value.absent(),
                Value<String> animalId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                userId: userId,
                requestId: requestId,
                animalId: animalId,
                kind: kind,
                createdAt: createdAt,
                problem: problem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String userId,
                required String requestId,
                required String animalId,
                required String kind,
                required DateTime createdAt,
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                userId: userId,
                requestId: requestId,
                animalId: animalId,
                kind: kind,
                createdAt: createdAt,
                problem: problem,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredRequestsTableTableManager get storedRequests => $$StoredRequestsTableTableManager(_db, _db.storedRequests);
  $$StoredAnimalsTableTableManager get storedAnimals => $$StoredAnimalsTableTableManager(_db, _db.storedAnimals);
  $$SignedInUsersTableTableManager get signedInUsers => $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
  $$RefreshesTableTableManager get refreshes => $$RefreshesTableTableManager(_db, _db.refreshes);
  $$OutboxTableTableManager get outbox => $$OutboxTableTableManager(_db, _db.outbox);
}
