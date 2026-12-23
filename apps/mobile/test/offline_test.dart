import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_shelter_repository.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_requests.dart';
import 'package:mobile/data/local_first_sessions.dart';
import 'package:mobile/data/seed.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

final class FakeServerSessions implements SessionRepository {
  RepositoryFailure? failure;
  User? user = ana;
  final _expirations = StreamController<void>.broadcast();

  void expire() => _expirations.add(null);

  void _answer() {
    if (failure case final failure?) throw RepositoryException('Simulated failure', failure: failure);
  }

  @override
  Future<User?> logIn({required String username, required String password}) async {
    _answer();
    return user;
  }

  @override
  Future<User?> current() async {
    _answer();
    return user;
  }

  @override
  Future<void> logOut() async => _answer();

  @override
  Stream<void> get expirations => _expirations.stream;
}

void main() {
  final clock = FixedClock(DateTime.utc(2026, 12, 18, 9, 42));

  late LocalDatabase database;
  late FakeServerSessions server;
  late LocalFirstSessions sessions;
  late FakeShelterRepository shelter;
  late LocalFirstRequests requests;

  LocalFirstRequests requestsOver(FakeShelterRepository shelter) => LocalFirstRequests(
    requests: FakeAdoptionRequestRepository(shelter),
    animals: shelter,
    sender: FakeWithdrawalServer(shelter),
    database: database,
    clock: clock,
    announceRejection: const AnnounceRejection(alerts: NoDeviceAlerts()),
  );

  Future<void> logInAs(User user) async {
    server.user = user;
    await sessions.logIn(username: 'udomitelj', password: 'secret');
  }

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    server = FakeServerSessions();
    sessions = LocalFirstSessions(remote: server, database: database);
    shelter = FakeShelterRepository(latency: Duration.zero);
    requests = requestsOver(shelter);
    await logInAs(ana);
  });
  tearDown(() => database.close());

  Future<void> expectNothingLeftOnThePhone() async {
    for (final table in database.allTables.where((table) => table != database.outbox)) {
      expect(await database.select(table).get(), isEmpty, reason: table.actualTableName);
    }
  }

  Iterable<String> idsOf(RequestsSnapshot? snapshot) => snapshot!.requests.map((request) => request.id.value);

  test('requests that were never loaded are not shown as an empty list', () async {
    expect(await requests.watch(ana).first, isNull);
  });

  test('a refresh stores my requests and only the animals from them', () async {
    await requests.refresh(ana);

    final stored = (await requests.watch(ana).first)!;
    expect(idsOf(stored), unorderedEquals(['r-04', 'r-06', 'r-07']));
    expect(stored.animals.keys.map((id) => id.value), unorderedEquals(['a-02', 'a-04', 'a-09']));
    expect(stored.animals[const AnimalId('a-02')]!.name.text, 'Luna');
    expect(stored.animals[const AnimalId('a-02')]!.photoUrl, 'assets/animals/luna.jpg');
    expect(stored.refreshedAt, clock.now());
  });

  test('an adopter without requests gets an empty list, not a missing one', () async {
    requests = requestsOver(FakeShelterRepository(latency: Duration.zero, requests: []));

    await requests.refresh(ana);

    final stored = (await requests.watch(ana).first)!;
    expect(stored.requests, isEmpty);
    expect(stored.animals, isEmpty);
  });

  test('the last requests stay readable when the server cannot be reached', () async {
    await requests.refresh(ana);

    shelter.failingRequests = 1;
    await expectLater(requests.refresh(ana), throwsA(isA<RepositoryException>()));

    final stored = (await requests.watch(ana).first)!;
    expect(idsOf(stored), contains('r-04'));
    expect(stored.refreshedAt, clock.now());
  });

  test('a screen that is watching gets every refresh, with the animals of its requests', () async {
    final seen = <RequestsSnapshot?>[];
    final watching = requests.watch(ana).listen(seen.add);
    await requests.refresh(ana);
    final changed = requestsOver(
      FakeShelterRepository(
        latency: Duration.zero,
        requests: [for (final request in seedRequests) request.copyWith(status: AdoptionRequestStatus.withdrawn)],
      ),
    );

    await changed.refresh(ana);
    await pumpEventQueue();
    await watching.cancel();

    expect(seen.last!.requests.map((request) => request.status).toSet(), {AdoptionRequestStatus.withdrawn});
    for (final snapshot in seen.nonNulls) {
      expect(snapshot.animals.keys.toSet(), {for (final request in snapshot.requests) request.animalId});
    }
  });

  test('an adopter who was signed in starts the app without a network', () async {
    await requests.refresh(ana);

    for (final failure in [RepositoryFailure.unreachable, RepositoryFailure.serverError]) {
      server.failure = failure;
      expect(await sessions.current(), ana);
    }
    expect(idsOf(await requests.watch(ana).first), contains('r-04'));
  });

  test('logging out leaves no requests on the phone, even without a network', () async {
    await requests.refresh(ana);

    server.failure = RepositoryFailure.unreachable;
    await expectLater(sessions.logOut(), throwsA(isA<RepositoryException>()));

    await expectNothingLeftOnThePhone();
    expect(await sessions.current(), isNull);
  });

  test('an expired session leaves no requests on the phone', () async {
    await requests.refresh(ana);

    final reported = sessions.expirations.first;
    server.expire();
    await reported;

    await expectNothingLeftOnThePhone();
  });

  test('a session the server no longer knows at startup leaves no requests on the phone', () async {
    await requests.refresh(ana);

    server.user = null;

    expect(await sessions.current(), isNull);
    await expectNothingLeftOnThePhone();
  });

  test('a refresh that answers after logout does not bring the requests back', () async {
    final slow = requestsOver(FakeShelterRepository(latency: const Duration(milliseconds: 50)));

    final refresh = slow.refresh(ana);
    await sessions.logOut();
    await refresh;

    await expectNothingLeftOnThePhone();
  });

  test('another adopter on the same phone does not see the requests of the first one', () async {
    await requests.refresh(ana);

    await logInAs(marko);

    expect(await requests.watch(marko).first, isNull);
    expect(await requests.watch(ana).first, isNull);
    expect(await database.select(database.storedRequests).get(), isEmpty);
  });

  test('a refresh of the first adopter that answers late does not reach the second one', () async {
    final slow = requestsOver(FakeShelterRepository(latency: const Duration(milliseconds: 50)));

    final refresh = slow.refresh(ana);
    await logInAs(marko);
    await refresh;

    expect(await requests.watch(marko).first, isNull);
    expect(await database.select(database.storedRequests).get(), isEmpty);
  });

  test('opened again without a network, the screen shows the stored requests and why they are not fresh', () async {
    await requests.refresh(ana);
    final offline = FakeShelterRepository(latency: Duration.zero)..failingRequests = 1;
    final feed = requestsOver(offline);
    final repository = FakeAdoptionRequestRepository(offline);
    final bloc = AdoptionRequestBloc(
      user: ana,
      watchRequests: WatchRequests(feed: feed),
      refreshRequests: RefreshRequests(feed: feed),
      acknowledgeRejection: AcknowledgeRejection(feed: feed),
      submitRequest: SubmitRequest(requests: repository, animals: offline, clock: clock, newId: () => 'r-new'),
      withdrawRequest: WithdrawRequest(requests: repository, clock: clock),
      approveRequest: ApproveRequest(
        requests: repository,
        animals: offline,
        clock: clock,
        notifier: const NoopNotifier(),
      ),
      rejectRequest: RejectRequest(requests: repository, notifier: const NoopNotifier()),
    );
    addTearDown(bloc.close);

    bloc.add(const MyRequestsRequested());
    final shown = await bloc.stream.firstWhere(
      (state) => state is RequestsLoaded && state.refreshFailure != null,
    ) as RequestsLoaded;

    expect(shown.requests.map((request) => request.id.value), contains('r-04'));
    expect(shown.animals[const AnimalId('a-02')]!.name.text, 'Luna');
    expect(shown.refreshedAt, clock.now());
    expect(shown.refreshFailure, isA<RepositoryException>());

    bloc.add(const RequestsRefreshed());
    final fresh = await bloc.stream.firstWhere(
      (state) => state is RequestsLoaded && state.refreshFailure == null,
    ) as RequestsLoaded;
    expect(fresh.requests, hasLength(3));
  });
}
