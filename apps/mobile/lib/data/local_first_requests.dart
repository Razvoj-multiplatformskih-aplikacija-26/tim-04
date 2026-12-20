import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstRequests implements RequestsFeed {
  LocalFirstRequests({required this.requests, required this.animals, required this.database, required this.clock});

  static const _myRequests = 'my-requests';

  final AdoptionRequestRepository requests;
  final AnimalRepository animals;
  final LocalDatabase database;
  final Clock clock;

  @override
  Stream<RequestsSnapshot?> watch(User by) => database
      .customSelect(
        'SELECT 1',
        readsFrom: {database.signedInUsers, database.storedRequests, database.storedAnimals, database.refreshes},
      )
      .watch()
      .asyncMap((_) => _stored(by));

  Future<RequestsSnapshot?> _stored(User by) => database.transaction(() async {
    if (!await _isSignedIn(by)) return null;
    final refresh = await (database.select(
      database.refreshes,
    )..where((r) => r.what.equals(_myRequests))).getSingleOrNull();
    if (refresh == null) return null;
    return RequestsSnapshot(
      requests: [
        for (final row in await database.select(database.storedRequests).get())
          AdoptionRequestDto.fromJson(_object(row.contract)).toDomain(),
      ],
      animals: {
        for (final row in await database.select(database.storedAnimals).get())
          AnimalId(row.id): AnimalDto.fromJson(_object(row.contract)).toDomain(),
      },
      refreshedAt: refresh.refreshedAt,
    );
  });

  @override
  Future<void> refresh(User by) async {
    final mine = await GetRequests(requests: requests)(by);
    final wanted = {for (final request in mine) request.animalId};
    final theirAnimals = [
      if (wanted.isNotEmpty)
        for (final animal in await animals.animals())
          if (wanted.contains(animal.id)) animal,
    ];
    await database.transaction(() async {
      if (!await _isSignedIn(by)) return;
      await database.delete(database.storedRequests).go();
      await database.delete(database.storedAnimals).go();
      await database.batch((batch) {
        batch.insertAll(database.storedRequests, [
          for (final request in mine)
            StoredRequestsCompanion.insert(id: request.id.value, contract: jsonEncode(request.toDto().toJson())),
        ]);
        batch.insertAll(database.storedAnimals, [
          for (final animal in theirAnimals)
            StoredAnimalsCompanion.insert(id: animal.id.value, contract: jsonEncode(animal.toDto().toJson())),
        ]);
      });
      await database
          .into(database.refreshes)
          .insertOnConflictUpdate(RefreshesCompanion.insert(what: _myRequests, refreshedAt: clock.now()));
    });
  }

  @override
  Future<void> acknowledge(String changeKey) =>
      (database.delete(database.outbox)..where((o) => o.idempotencyKey.equals(changeKey) & o.problem.isNotNull())).go();

  Future<bool> _isSignedIn(User user) async =>
      (await database.select(database.signedInUsers).getSingleOrNull())?.id == user.id.value;

  static Map<String, Object?> _object(String json) => jsonDecode(json) as Map<String, Object?>;
}
