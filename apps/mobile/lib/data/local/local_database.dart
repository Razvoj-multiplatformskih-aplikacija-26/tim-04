import 'package:drift/drift.dart';

part 'local_database.g.dart';

class StoredRequests extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StoredAnimals extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SignedInUsers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Refreshes extends Table {
  TextColumn get what => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {what};
}

class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get userId => text()();
  TextColumn get requestId => text()();
  TextColumn get animalId => text()();
  TextColumn get kind => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get problem => text().nullable()();
}

@DriftDatabase(tables: [StoredRequests, StoredAnimals, SignedInUsers, Refreshes, Outbox])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  Future<void> clearCache() => transaction(() async {
    await delete(storedRequests).go();
    await delete(storedAnimals).go();
    await delete(signedInUsers).go();
    await delete(refreshes).go();
  });
}
