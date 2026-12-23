import 'dart:async';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_sessions.dart';
import 'package:mobile/data/fake_shelter_repository.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_requests.dart';
import 'package:mobile/data/local_first_sessions.dart';
import 'package:mobile/data/seed.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

const lunaRequest = AdoptionRequestId('r-04');

final class SlowAnimals implements AnimalRepository {
  SlowAnimals(this._animals);

  final FakeShelterRepository _animals;
  final asked = Completer<void>();
  final answer = Completer<void>();

  @override
  Future<List<Animal>> animals() async {
    asked.complete();
    await answer.future;
    return _animals.animals();
  }

  @override
  Future<Animal?> find(AnimalId id) => _animals.find(id);

  @override
  Future<Result<Animal>> create(Animal animal) => _animals.create(animal);

  @override
  Future<Result<Animal>> save(Animal animal, {required AnimalStatus from}) => _animals.save(animal, from: from);
}

void main() {
  final clock = FixedClock(DateTime.utc(2026, 12, 20, 10, 2));

  late LocalDatabase database;
  late FakeShelterRepository shelter;
  late FakeWithdrawalServer server;
  late RecordingAlerts alerts;
  late LocalFirstRequests requests;

  LocalFirstRequests open({AnimalRepository? animals}) => LocalFirstRequests(
    requests: FakeAdoptionRequestRepository(shelter),
    animals: animals ?? shelter,
    sender: server,
    database: database,
    clock: clock,
    announceRejection: AnnounceRejection(alerts: alerts),
  );

  LocalFirstSessions sessionsOf(User user) => LocalFirstSessions(
    remote: FakeSessions(signedIn: user),
    database: database,
  );

  Future<void> signIn(User user) => sessionsOf(user).current();

  Future<Result<AdoptionRequest>> withdraw() =>
      WithdrawRequest(requests: requests, clock: clock)(id: lunaRequest, by: ana);

  Future<RequestsSnapshot> shown([User user = ana]) async => (await requests.watch(user).first)!;

  AdoptionRequestStatus statusIn(RequestsSnapshot snapshot) =>
      snapshot.requests.singleWhere((request) => request.id == lunaRequest).status;

  Future<AdoptionRequestStatus> statusOnServer() async =>
      (await FakeAdoptionRequestRepository(shelter).find(lunaRequest))!.status;

  Future<void> decide(AdoptionRequestStatus status) async {
    final repository = FakeAdoptionRequestRepository(shelter);
    final current = (await repository.find(lunaRequest))!;
    await repository.save(current.copyWith(status: status), from: current.status);
  }

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    shelter = FakeShelterRepository(latency: Duration.zero);
    server = FakeWithdrawalServer(shelter);
    alerts = RecordingAlerts();
    requests = open();
    await signIn(ana);
    await requests.refresh(ana);
  });
  tearDown(() => database.close());

  test('a withdrawal without a network is visible at once, waits, and reaches the server later', () async {
    server.failure = RepositoryFailure.unreachable;

    expect(await withdraw(), isA<Success<AdoptionRequest>>());
    await requests.send();

    var now = await shown();
    expect(statusIn(now), AdoptionRequestStatus.withdrawn);
    expect(now.pending, {lunaRequest});
    expect(await statusOnServer(), AdoptionRequestStatus.pending);

    server.failure = null;
    await requests.refresh(ana);

    now = await shown();
    expect(statusIn(now), AdoptionRequestStatus.withdrawn);
    expect(now.pending, isEmpty);
    expect(await statusOnServer(), AdoptionRequestStatus.withdrawn);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('with a network the withdrawal is sent without waiting for a refresh', () async {
    await withdraw();
    await requests.send();

    expect(await statusOnServer(), AdoptionRequestStatus.withdrawn);
    expect((await shown()).pending, isEmpty);
    expect(server.executed, 1);
  });

  test('every failure that can pass keeps the withdrawal in the queue, with the same key', () async {
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();

    for (final failure in [
      RepositoryFailure.unreachable,
      RepositoryFailure.serverError,
      RepositoryFailure.unavailable,
      RepositoryFailure.sessionExpired,
    ]) {
      server.failure = failure;
      await requests.send();
      expect((await shown()).pending, {lunaRequest}, reason: failure.name);
    }

    server.failure = null;
    await requests.send();
    expect((await shown()).pending, isEmpty);
    expect({for (final (_, key) in server.attempts) key}, hasLength(1));
  });

  test('an answer lost on the way is asked for again, and the withdrawal happens once', () async {
    server.loseNextAnswer = true;
    await withdraw();
    await requests.refresh(ana);
    await requests.send();

    expect(server.attempts.length, greaterThan(1));
    expect(server.executed, 1);
    expect((await shown()).pending, isEmpty);
  });

  test('the queue survives closing the app and sends with the key from the moment of the withdrawal', () async {
    await database.close();
    final folder = await Directory.systemTemp.createTemp('utociste');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/utociste.sqlite');
    database = LocalDatabase(NativeDatabase(file));
    requests = open();
    await signIn(ana);
    await requests.refresh(ana);
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();
    final key = (await database.select(database.outbox).getSingle()).idempotencyKey;
    await database.close();

    database = LocalDatabase(NativeDatabase(file));
    addTearDown(database.close);
    requests = open();
    expect((await shown()).pending, {lunaRequest});

    server.failure = null;
    server.attempts.clear();
    await requests.refresh(ana);
    expect(server.attempts, [('r-04', key)]);
    expect(await statusOnServer(), AdoptionRequestStatus.withdrawn);
  });

  test('a withdrawal waits for the adopter who made it and is never sent for another one', () async {
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();
    await sessionsOf(ana).logOut();
    server
      ..failure = null
      ..attempts.clear();

    await requests.send();
    await signIn(marko);
    await requests.refresh(marko);
    expect((await shown(marko)).pending, isEmpty);
    expect(server.attempts, isEmpty);
    expect(await database.select(database.outbox).get(), hasLength(1));

    await sessionsOf(marko).logOut();
    await signIn(ana);
    await requests.refresh(ana);
    expect(server.attempts, hasLength(1));
    expect(await statusOnServer(), AdoptionRequestStatus.withdrawn);
  });

  test('withdrawing twice before it is sent leaves one change in the queue', () async {
    server.failure = RepositoryFailure.unreachable;

    await Future.wait([withdraw(), withdraw()]);
    await requests.send();

    expect(await database.select(database.outbox).get(), hasLength(1));
  });

  test('a refresh that read the server before the withdrawal does not bring the old status back', () async {
    final slow = SlowAnimals(shelter);
    requests = open(animals: slow);

    final refresh = requests.refresh(ana);
    await slow.asked.future;
    await withdraw();
    await requests.send();
    slow.answer.complete();
    await refresh;

    expect(statusIn(await shown()), AdoptionRequestStatus.withdrawn);
  });

  test('a withdrawal the server refuses leaves the queue and takes the status from the server', () async {
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();
    await decide(AdoptionRequestStatus.approved);

    server
      ..failure = null
      ..attempts.clear();
    await requests.refresh(ana);
    await requests.refresh(ana);

    final now = await shown();
    expect(statusIn(now), AdoptionRequestStatus.approved);
    expect(now.pending, isEmpty);
    expect(now.rejections.single.current, AdoptionRequestStatus.approved);
    expect(now.rejections.single.reason, const WithdrawNotAllowed());
    expect(server.attempts, hasLength(1));
  });

  test('a refused withdrawal stays as a message after the app is closed, until it is read', () async {
    await database.close();
    final folder = await Directory.systemTemp.createTemp('utociste');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/utociste.sqlite');
    database = LocalDatabase(NativeDatabase(file));
    requests = open();
    await signIn(ana);
    await requests.refresh(ana);
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();
    await decide(AdoptionRequestStatus.rejected);
    server.failure = null;
    await requests.send();
    await database.close();

    database = LocalDatabase(NativeDatabase(file));
    addTearDown(database.close);
    requests = open();
    final change = (await shown()).rejections.single;
    expect(change.current, AdoptionRequestStatus.rejected);
    expect(change.animalId, const AnimalId('a-02'));

    await requests.acknowledge(change.key);
    expect((await shown()).rejections, isEmpty);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('a refused withdrawal is announced on the phone once, with the animal and the status from the server', () async {
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();
    await decide(AdoptionRequestStatus.approved);
    expect(alerts.told, isEmpty);

    server.failure = null;
    await requests.refresh(ana);
    await requests.refresh(ana);

    final (change, animalName) = alerts.told.single;
    expect(animalName, 'Luna');
    expect(change.requestId, lunaRequest);
    expect(change.current, AdoptionRequestStatus.approved);
    expect(change.key, (await shown()).rejections.single.key);
  });

  test('without permission, without notifications or with a broken channel the refusal stays as a message', () async {
    for (final (answer, broken) in [
      (AlertOutcome.permissionDenied, false),
      (AlertOutcome.notAvailable, false),
      (AlertOutcome.shown, true),
    ]) {
      shelter = FakeShelterRepository(latency: Duration.zero);
      server = FakeWithdrawalServer(shelter)..failure = RepositoryFailure.unreachable;
      alerts = RecordingAlerts()
        ..answer = answer
        ..broken = broken;
      requests = open();
      await requests.refresh(ana);
      await withdraw();
      await requests.send();
      await decide(AdoptionRequestStatus.rejected);

      server.failure = null;
      await requests.refresh(ana);

      expect(alerts.told, hasLength(1));
      final change = (await shown()).rejections.single;
      expect(change.current, AdoptionRequestStatus.rejected);
      await requests.acknowledge(change.key);
    }
  });

  test('an accepted withdrawal is not announced', () async {
    await withdraw();
    await requests.send();

    expect(server.executed, 1);
    expect(alerts.told, isEmpty);
  });

  test('a withdrawal from another phone first is the same intent, not a conflict', () async {
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();
    await decide(AdoptionRequestStatus.withdrawn);

    server.failure = null;
    await requests.refresh(ana);

    final now = await shown();
    expect(now.rejections, isEmpty);
    expect(now.pending, isEmpty);
    expect(statusIn(now), AdoptionRequestStatus.withdrawn);
  });

  test('logging out and an expired session keep the queue and count what waits', () async {
    final remote = FakeSessions(signedIn: ana);
    final sessions = LocalFirstSessions(remote: remote, database: database);
    final unsent = <int>[];
    final counting = requests.watchUnsent().listen(unsent.add);
    addTearDown(counting.cancel);
    server.failure = RepositoryFailure.unreachable;
    await withdraw();
    await requests.send();

    final expired = sessions.expirations.first;
    remote.expire();
    await expired;
    expect(await database.select(database.outbox).get(), hasLength(1));

    await signIn(ana);
    await sessions.logOut();
    expect(await database.select(database.outbox).get(), hasLength(1));
    await pumpEventQueue();
    expect(unsent.last, 1);
  });
}
