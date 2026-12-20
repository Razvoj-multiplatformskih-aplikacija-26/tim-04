import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/local/local_database.dart';

void main() {
  final recordedAt = DateTime.utc(2026, 12, 18, 9, 2);

  OutboxCompanion withdrawal({String key = 'key-1'}) => OutboxCompanion.insert(
    idempotencyKey: key,
    userId: 'u-1',
    requestId: 'r-1',
    animalId: 'a-1',
    kind: 'withdraw',
    createdAt: recordedAt,
  );

  Future<void> fill(LocalDatabase database) async {
    await database
        .into(database.storedRequests)
        .insert(StoredRequestsCompanion.insert(id: 'r-1', contract: '{"id":"r-1"}'));
    await database
        .into(database.storedAnimals)
        .insert(StoredAnimalsCompanion.insert(id: 'a-1', contract: '{"id":"a-1"}'));
    await database
        .into(database.signedInUsers)
        .insert(SignedInUsersCompanion.insert(id: 'u-1', contract: '{"id":"u-1"}'));
    await database
        .into(database.refreshes)
        .insert(RefreshesCompanion.insert(what: 'my-requests', refreshedAt: recordedAt));
    await database.into(database.outbox).insert(withdrawal());
  }

  test('clearing the cache removes everything except the outbox', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await fill(database);

    await database.clearCache();

    for (final table in database.allTables) {
      final rows = await database.select(table).get();
      expect(rows, hasLength(table == database.outbox ? 1 : 0), reason: table.actualTableName);
    }
  });

  test('stored data and the outbox survive closing the app', () async {
    final folder = await Directory.systemTemp.createTemp('utociste_local_database');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/utociste.sqlite');

    final before = LocalDatabase(NativeDatabase(file));
    await fill(before);
    await before.close();

    final after = LocalDatabase(NativeDatabase(file));
    final request = await after.select(after.storedRequests).getSingle();
    final refresh = await after.select(after.refreshes).getSingle();
    final change = await after.select(after.outbox).getSingle();
    await after.close();

    expect(request.contract, '{"id":"r-1"}');
    expect(refresh.refreshedAt, recordedAt);
    expect(change.idempotencyKey, 'key-1');
    expect(change.createdAt, recordedAt);
    expect(change.problem, isNull);
  });

  test('two changes cannot share an idempotency key', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.into(database.outbox).insert(withdrawal());

    await expectLater(database.into(database.outbox).insert(withdrawal()), throwsA(isA<SqliteException>()));
    await database.into(database.outbox).insert(withdrawal(key: 'key-2'));

    expect(await database.select(database.outbox).get(), hasLength(2));
  });
}
