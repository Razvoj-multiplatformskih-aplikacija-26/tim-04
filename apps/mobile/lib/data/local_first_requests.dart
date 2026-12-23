import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstRequests implements RequestsFeed, AdoptionRequestRepository {
  LocalFirstRequests({
    required AdoptionRequestRepository requests,
    required this.animals,
    required this.sender,
    required this.database,
    required this.clock,
    required this.announceRejection,
    Random? random,
  }) : _server = requests,
       _random = random ?? Random.secure();

  static const _myRequests = 'my-requests';
  static const _withdraw = 'withdraw';

  final AdoptionRequestRepository _server;
  final AnimalRepository animals;
  final WithdrawalSender sender;
  final LocalDatabase database;
  final Clock clock;
  final AnnounceRejection announceRejection;
  final Random _random;
  final _changedAt = <String, int>{};
  var _changes = 0;
  Future<void>? _sending;
  var _sendAgain = false;

  @override
  Stream<RequestsSnapshot?> watch(User by) => database
      .customSelect(
        'SELECT 1',
        readsFrom: {
          database.signedInUsers,
          database.storedRequests,
          database.storedAnimals,
          database.refreshes,
          database.outbox,
        },
      )
      .watch()
      .asyncMap((_) => _stored(by));

  Future<RequestsSnapshot?> _stored(User by) => database.transaction(() async {
    if (!await _isSignedIn(by)) return null;
    final refresh = await (database.select(
      database.refreshes,
    )..where((r) => r.what.equals(_myRequests))).getSingleOrNull();
    if (refresh == null) return null;
    final stored = [for (final row in await database.select(database.storedRequests).get()) _request(row.contract)];
    final queue = await _queueOf(by.id.value);
    final statuses = {for (final request in stored) request.id.value: request.status};
    return RequestsSnapshot(
      requests: stored,
      animals: {
        for (final row in await database.select(database.storedAnimals).get())
          AnimalId(row.id): AnimalDto.fromJson(_object(row.contract)).toDomain(),
      },
      refreshedAt: refresh.refreshedAt,
      pending: {
        for (final change in queue)
          if (change.problem == null) AdoptionRequestId(change.requestId),
      },
      rejections: [
        for (final change in queue)
          if (change.problem case final problem?)
            _rejected(change, ProblemDto.fromJson(_object(problem)), statuses[change.requestId]),
      ],
    );
  });

  @override
  Future<void> refresh(User by) async {
    final readFrom = _changes;
    final mine = await GetRequests(requests: _server)(by);
    final wanted = {for (final request in mine) request.animalId};
    final theirAnimals = [
      if (wanted.isNotEmpty)
        for (final animal in await animals.animals())
          if (wanted.contains(animal.id)) animal,
    ];
    await database.transaction(() async {
      if (!await _isSignedIn(by)) return;
      final newerHere = {
        for (final change in await _queueOf(by.id.value))
          if (change.problem == null) change.requestId,
        for (final MapEntry(key: id, value: changedAt) in _changedAt.entries)
          if (changedAt > readFrom) id,
      };
      await (database.delete(database.storedRequests)..where((r) => r.id.isNotIn(newerHere))).go();
      await database.delete(database.storedAnimals).go();
      await database.batch((batch) {
        batch.insertAll(database.storedRequests, [
          for (final request in mine)
            if (!newerHere.contains(request.id.value))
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
    await send();
  }

  @override
  Future<void> acknowledge(String changeKey) =>
      (database.delete(database.outbox)..where((o) => o.idempotencyKey.equals(changeKey) & o.problem.isNotNull())).go();

  @override
  Future<List<AdoptionRequest>> requests({UserId? applicant, AnimalId? animal}) =>
      _server.requests(applicant: applicant, animal: animal);

  @override
  Future<AdoptionRequest?> find(AdoptionRequestId id) async {
    final stored = await (database.select(
      database.storedRequests,
    )..where((r) => r.id.equals(id.value))).getSingleOrNull();
    return stored == null ? _server.find(id) : _request(stored.contract);
  }

  @override
  Future<Result<AdoptionRequest>> submit(AdoptionRequest request) => _server.submit(request);

  @override
  Future<Result<ApprovalOutcome>> approve(ApprovalOutcome outcome) => _server.approve(outcome);

  @override
  Future<Result<AdoptionRequest>> save(AdoptionRequest request, {required AdoptionRequestStatus from}) async {
    if (request.status != AdoptionRequestStatus.withdrawn) return _server.save(request, from: from);
    await database.transaction(() async {
      final user = await _signedInId();
      if (user == null || user != request.applicantId.value) {
        throw const RepositoryException('The applicant is not signed in', failure: RepositoryFailure.sessionExpired);
      }
      if (await _isWaiting(user, request.id.value)) return;
      await _store(request);
      await database
          .into(database.outbox)
          .insert(
            OutboxCompanion.insert(
              idempotencyKey: _newKey(),
              userId: user,
              requestId: request.id.value,
              animalId: request.animalId.value,
              kind: _withdraw,
              createdAt: clock.now(),
            ),
          );
    });
    unawaited(send());
    return Success(request);
  }

  Stream<int> watchUnsent() {
    final unsent = database.outbox.id.count();
    return (database.selectOnly(database.outbox)
          ..addColumns([unsent])
          ..where(database.outbox.problem.isNull()))
        .map((row) => row.read(unsent) ?? 0)
        .watchSingle();
  }

  Future<void> send() {
    _sendAgain = _sending != null;
    return _sending ??= _sendAll().whenComplete(() => _sending = null);
  }

  Future<void> _sendAll() async {
    do {
      _sendAgain = false;
      while (await _sendNext()) {}
    } while (_sendAgain);
  }

  Future<bool> _sendNext() async {
    final user = await _signedInId();
    if (user == null) return false;
    final next = (await _queueOf(user)).where((change) => change.problem == null).firstOrNull;
    if (next == null) return false;
    final Result<AdoptionRequest> answer;
    try {
      answer = await sender.send(AdoptionRequestId(next.requestId), idempotencyKey: next.idempotencyKey);
    } on RepositoryException catch (error) {
      if (error.failure != RepositoryFailure.refused) return false;
      await _reject(next, ProblemDto(status: 400, code: 'refused', title: error.message));
      return true;
    }
    switch (answer) {
      case Success(value: final request):
        await database.transaction(() async {
          await (database.delete(database.outbox)..where((o) => o.id.equals(next.id))).go();
          await _store(request);
        });
      case Failure(:final error):
        await _reject(next, error.toProblem());
    }
    return true;
  }

  Future<void> _reject(OutboxData change, ProblemDto problem) async {
    AdoptionRequest? current;
    try {
      current = await _server.find(AdoptionRequestId(change.requestId));
    } on RepositoryException {
      current = null;
    }
    await database.transaction(() async {
      await (database.update(
        database.outbox,
      )..where((o) => o.id.equals(change.id))).write(OutboxCompanion(problem: Value(jsonEncode(problem.toJson()))));
      if (current != null) await _store(current);
    });
    await _announce(change, problem, current?.status);
  }

  Future<void> _announce(OutboxData change, ProblemDto problem, AdoptionRequestStatus? current) async {
    if (await _signedInId() != change.userId) return;
    final animal = await (database.select(
      database.storedAnimals,
    )..where((a) => a.id.equals(change.animalId))).getSingleOrNull();
    final name = animal == null ? null : AnimalDto.fromJson(_object(animal.contract)).toDomain().name.text;
    unawaited(announceRejection(_rejected(change, problem, current), animalName: name ?? 'nepoznata životinja'));
  }

  static RejectedChange _rejected(OutboxData change, ProblemDto problem, AdoptionRequestStatus? current) =>
      RejectedChange(
        key: change.idempotencyKey,
        requestId: AdoptionRequestId(change.requestId),
        animalId: AnimalId(change.animalId),
        intended: AdoptionRequestStatus.withdrawn,
        current: current == AdoptionRequestStatus.withdrawn ? null : current,
        reason: problem.toDomainError(),
      );

  Future<void> _store(AdoptionRequest request) async {
    if (await _signedInId() != request.applicantId.value) return;
    _changedAt[request.id.value] = ++_changes;
    await database
        .into(database.storedRequests)
        .insertOnConflictUpdate(
          StoredRequestsCompanion.insert(id: request.id.value, contract: jsonEncode(request.toDto().toJson())),
        );
  }

  Future<List<OutboxData>> _queueOf(String user) =>
      (database.select(database.outbox)
            ..where((o) => o.userId.equals(user))
            ..orderBy([(o) => OrderingTerm.asc(o.id)]))
          .get();

  Future<bool> _isWaiting(String user, String request) async =>
      (await _queueOf(user)).any((change) => change.problem == null && change.requestId == request);

  Future<String?> _signedInId() async => (await database.select(database.signedInUsers).getSingleOrNull())?.id;

  Future<bool> _isSignedIn(User user) async => await _signedInId() == user.id.value;

  String _newKey() {
    final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }

  static AdoptionRequest _request(String contract) => AdoptionRequestDto.fromJson(_object(contract)).toDomain();

  static Map<String, Object?> _object(String json) => jsonDecode(json) as Map<String, Object?>;
}
