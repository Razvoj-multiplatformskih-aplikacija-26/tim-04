import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'fake_shelter_repository.dart';

void main() {
  const ana = User(id: UserId('u-ana'), name: 'ana', role: Role.adopter);
  const marko = User(id: UserId('u-marko'), name: 'marko', role: Role.adopter);
  const jelena = User(id: UserId('u-jelena'), name: 'jelena', role: Role.adopter);
  const coordinator = User(id: UserId('u-coord'), name: 'koordinator', role: Role.coordinator);

  final now = DateTime.utc(2026, 10, 28);
  final motivation = RequestMotivation.parse('Imam dvorište i mnogo slobodnog vremena.').valueOrNull!;

  Animal animal(String id, String name) => Animal(
    id: AnimalId(id),
    name: AnimalName.parse(name).valueOrNull!,
    species: Species.dog,
    birthDate: DateTime(2022, 5, 10),
    description: 'Miran pas.',
    enclosureId: const EnclosureId('e-1'),
    status: ReadyForAdoption(since: DateTime(2026, 9, 1)),
    receivedAt: DateTime(2026, 8, 1),
  );

  final rex = animal('a-1', 'Rex');
  final luna = animal('a-2', 'Luna');
  final bobi = animal('a-3', 'Bobi');

  AdoptionRequest request(
    String id,
    User by,
    Animal animal, {
    AdoptionRequestStatus status = AdoptionRequestStatus.pending,
  }) => AdoptionRequest(
    id: AdoptionRequestId(id),
    animalId: animal.id,
    applicantId: by.id,
    motivation: motivation,
    createdAt: DateTime(2026, 10, 1),
    status: status,
  );

  final anasForRex = request('r-1', ana, rex);
  final markosForRex = request('r-2', marko, rex);
  final anasForLuna = request('r-3', ana, luna);
  final jelenasForRex = request('r-4', jelena, rex);

  late FakeShelterRepository repo;

  RequestsLoaded loaded(List<AdoptionRequest> requests, {bool busy = false, RequestsNotice? notice, Animal? changed}) =>
      RequestsLoaded(
        requests: requests,
        animals: {
          for (final animal in [rex, luna, bobi, ?changed])
            if (requests.any((request) => request.animalId == animal.id)) animal.id: animal,
        },
        refreshedAt: now,
        busy: busy,
        notice: notice,
      );

  AdoptionRequestBloc blocWith(User user, List<AdoptionRequest> list, {Duration? refreshEvery}) {
    repo = FakeShelterRepository(animals: [rex, luna, bobi], requests: list);
    final requests = FakeAdoptionRequestRepository(repo);
    final clock = FixedClock(now);
    final feed = OnlineRequestsFeed(requests: requests, animals: repo, clock: clock);
    return AdoptionRequestBloc(
      user: user,
      watchRequests: WatchRequests(feed: feed),
      refreshRequests: RefreshRequests(feed: feed),
      acknowledgeRejection: AcknowledgeRejection(feed: feed),
      submitRequest: SubmitRequest(requests: requests, animals: repo, clock: clock, newId: () => 'r-new'),
      withdrawRequest: WithdrawRequest(requests: requests, clock: clock),
      approveRequest: ApproveRequest(requests: requests, animals: repo, clock: clock, notifier: const NoopNotifier()),
      rejectRequest: RejectRequest(requests: requests, notifier: const NoopNotifier()),
      refreshEvery: refreshEvery,
    );
  }

  group('loading', () {
    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'refreshing keeps the list on screen and shows what others changed meanwhile',
      build: () => blocWith(coordinator, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        await FakeAdoptionRequestRepository(repo).submit(markosForRex);
        final done = Completer<void>();
        bloc.add(RequestsRefreshed(done));
        await done.future;
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex, markosForRex]),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'refreshing without a connection keeps the old list and still finishes',
      build: () => blocWith(coordinator, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        repo.failNextRequest();
        final done = Completer<void>();
        bloc.add(RequestsRefreshed(done));
        await done.future;
      },
      expect: () => [
        const RequestsLoading(),
        loaded([anasForRex]),
        isA<RequestsLoaded>()
            .having((state) => state.requests, 'requests', [anasForRex])
            .having((state) => state.refreshedAt, 'refreshedAt', now)
            .having((state) => state.refreshFailure, 'refreshFailure', isA<RepositoryException>()),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'a refresh that works again clears the failure',
      build: () => blocWith(coordinator, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        repo.failNextRequest();
        bloc.add(const RequestsRefreshed());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const RequestsRefreshed());
      },
      skip: 3,
      expect: () => [
        loaded([anasForRex]),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'a refresh after a failed start shows the list without the old failure',
      build: () {
        final bloc = blocWith(ana, [anasForRex]);
        repo.failNextRequest();
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const RequestsRefreshed());
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex]),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'refreshes by itself while the app is open',
      build: () => blocWith(coordinator, [anasForRex], refreshEvery: const Duration(milliseconds: 20)),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await bloc.stream.firstWhere((state) => state is RequestsLoaded);
        await FakeAdoptionRequestRepository(repo).submit(markosForRex);
        await bloc.stream.firstWhere((state) => state is RequestsLoaded && state.requests.length == 2);
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex, markosForRex]),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'adopter sees only their own requests',
      build: () => blocWith(ana, [anasForRex, markosForRex, anasForLuna]),
      act: (bloc) => bloc.add(const MyRequestsRequested()),
      expect: () => [
        const RequestsLoading(),
        loaded([anasForRex, anasForLuna]),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'coordinator sees every request',
      build: () => blocWith(coordinator, [anasForRex, markosForRex]),
      act: (bloc) => bloc.add(const MyRequestsRequested()),
      expect: () => [
        const RequestsLoading(),
        loaded([anasForRex, markosForRex]),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'fails, then loads again',
      build: () {
        final bloc = blocWith(ana, [anasForRex]);
        repo.failNextRequest();
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MyRequestsRequested());
      },
      expect: () => [
        const RequestsLoading(),
        isA<RequestsFailure>(),
        const RequestsLoading(),
        loaded([anasForRex]),
      ],
    );
  });

  group('submit (P3)', () {
    final anasForLunaNew = AdoptionRequest(
      id: const AdoptionRequestId('r-new'),
      animalId: luna.id,
      applicantId: ana.id,
      motivation: motivation,
      createdAt: now,
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'adds a new pending request',
      build: () => blocWith(ana, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestSubmitted(luna.id, motivation));
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex], busy: true),
        loaded([anasForRex], notice: RequestSaved(anasForLunaNew)),
        loaded([anasForRex, anasForLunaNew], notice: RequestSaved(anasForLunaNew)),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'refuses a third active request and keeps the list',
      build: () => blocWith(ana, [anasForRex, anasForLuna]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestSubmitted(bobi.id, motivation));
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex, anasForLuna], busy: true),
        loaded([anasForRex, anasForLuna], notice: const RequestRefused(TooManyActiveRequests(max: 2))),
      ],
      verify: (_) async => expect(await repo.requests(), hasLength(2)),
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'reports the same refusal again after the notice is acknowledged',
      build: () => blocWith(ana, [anasForRex, anasForLuna]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestSubmitted(bobi.id, motivation));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const RequestsNoticeAcknowledged());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestSubmitted(bobi.id, motivation));
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex, anasForLuna], busy: true),
        loaded([anasForRex, anasForLuna], notice: const RequestRefused(TooManyActiveRequests(max: 2))),
        loaded([anasForRex, anasForLuna]),
        loaded([anasForRex, anasForLuna], busy: true),
        loaded([anasForRex, anasForLuna], notice: const RequestRefused(TooManyActiveRequests(max: 2))),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'keeps the list and reports a failed submission',
      build: () => blocWith(ana, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        repo.failNextRequest();
        bloc.add(RequestSubmitted(luna.id, motivation));
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex], busy: true),
        isA<RequestsLoaded>()
            .having((state) => state.requests, 'requests', [anasForRex])
            .having((state) => state.notice, 'notice', isA<RequestFailed>()),
      ],
    );
  });

  group('withdraw (P4)', () {
    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'withdraws a pending request',
      build: () => blocWith(ana, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestWithdrawn(anasForRex.id));
      },
      skip: 2,
      expect: () {
        final withdrawn = anasForRex.copyWith(status: AdoptionRequestStatus.withdrawn);
        return [
          loaded([anasForRex], busy: true),
          loaded([anasForRex], notice: RequestSaved(withdrawn)),
          loaded([withdrawn], notice: RequestSaved(withdrawn)),
        ];
      },
    );

    final approved = request('r-1', ana, rex, status: AdoptionRequestStatus.approved);

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'cannot withdraw an approved request',
      build: () => blocWith(ana, [approved]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestWithdrawn(approved.id));
      },
      skip: 2,
      expect: () => [
        loaded([approved], busy: true),
        loaded([approved], notice: const RequestRefused(WithdrawNotAllowed())),
      ],
    );
  });

  group('approve (P5)', () {
    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'approves one request, rejects the competing ones and reserves the animal',
      build: () => blocWith(coordinator, [anasForRex, markosForRex, jelenasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestApproved(anasForRex.id));
      },
      skip: 2,
      expect: () {
        final approved = anasForRex.copyWith(status: AdoptionRequestStatus.approved);
        return [
          loaded([anasForRex, markosForRex, jelenasForRex], busy: true),
          loaded([anasForRex, markosForRex, jelenasForRex], notice: RequestSaved(approved)),
          loaded(
            [
              approved,
              markosForRex.copyWith(status: AdoptionRequestStatus.rejected),
              jelenasForRex.copyWith(status: AdoptionRequestStatus.rejected),
            ],
            notice: RequestSaved(approved),
            changed: rex.copyWith(
              status: Reserved(requestId: anasForRex.id, approvedBy: coordinator.id, at: now),
            ),
          ),
        ];
      },
      verify: (_) async {
        final saved = await repo.find(rex.id);
        expect(saved!.status, Reserved(requestId: anasForRex.id, approvedBy: coordinator.id, at: now));
      },
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'adopter is not allowed to approve',
      build: () => blocWith(ana, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestApproved(anasForRex.id));
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex], busy: true),
        loaded([anasForRex], notice: const RequestRefused(NotAllowed())),
      ],
    );

    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'refused because someone else was faster, it shows the reason and the fresh list',
      build: () => blocWith(coordinator, [anasForRex, markosForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        await ApproveRequest(
          requests: FakeAdoptionRequestRepository(repo),
          animals: repo,
          clock: FixedClock(now),
          notifier: const NoopNotifier(),
        )(id: markosForRex.id, by: coordinator);
        bloc.add(RequestApproved(anasForRex.id));
      },
      skip: 2,
      expect: () => [
        loaded([anasForRex, markosForRex], busy: true),
        loaded([anasForRex, markosForRex], notice: const RequestRefused(InvalidRequestTransition())),
        loaded(
          [
            anasForRex.copyWith(status: AdoptionRequestStatus.rejected),
            markosForRex.copyWith(status: AdoptionRequestStatus.approved),
          ],
          notice: const RequestRefused(InvalidRequestTransition()),
          changed: rex.copyWith(
            status: Reserved(requestId: markosForRex.id, approvedBy: coordinator.id, at: now),
          ),
        ),
      ],
    );
  });

  group('reject (P6)', () {
    blocTest<AdoptionRequestBloc, AdoptionRequestState>(
      'rejects a pending request',
      build: () => blocWith(coordinator, [anasForRex]),
      act: (bloc) async {
        bloc.add(const MyRequestsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(RequestRejected(anasForRex.id));
      },
      skip: 2,
      expect: () {
        final rejected = anasForRex.copyWith(status: AdoptionRequestStatus.rejected);
        return [
          loaded([anasForRex], busy: true),
          loaded([anasForRex], notice: RequestSaved(rejected)),
          loaded([rejected], notice: RequestSaved(rejected)),
        ];
      },
    );
  });

  group('without a network', () {
    AdoptionRequestBloc blocOver(_ScriptedFeed feed) {
      final online = blocWith(ana, [anasForRex]);
      addTearDown(online.close);
      return AdoptionRequestBloc(
        user: ana,
        watchRequests: WatchRequests(feed: feed),
        refreshRequests: RefreshRequests(feed: feed),
        acknowledgeRejection: AcknowledgeRejection(feed: feed),
        submitRequest: online.submitRequest,
        withdrawRequest: online.withdrawRequest,
        approveRequest: online.approveRequest,
        rejectRequest: online.rejectRequest,
      );
    }

    final rejection = RejectedChange(
      key: 'key-1',
      requestId: anasForRex.id,
      animalId: rex.id,
      intended: AdoptionRequestStatus.withdrawn,
      current: AdoptionRequestStatus.approved,
      reason: const WithdrawNotAllowed(),
    );
    final stored = RequestsSnapshot(
      requests: [anasForRex],
      animals: {rex.id: rex},
      refreshedAt: now,
      pending: {anasForRex.id},
      rejections: [rejection],
    );

    test('the stored requests are shown with everything the screen needs', () async {
      final bloc = blocOver(_ScriptedFeed(stored))..add(const MyRequestsRequested());
      addTearDown(bloc.close);

      final state = await bloc.stream.firstWhere(
        (state) => state is RequestsLoaded && state.refreshFailure != null,
      ) as RequestsLoaded;

      expect(state.requests, [anasForRex]);
      expect(state.animals, {rex.id: rex});
      expect(state.refreshedAt, now);
      expect(state.pending, {anasForRex.id});
      expect(state.rejections, [rejection]);
    });

    test('with nothing stored it says why instead of loading forever', () async {
      final bloc = blocOver(_ScriptedFeed(null))..add(const MyRequestsRequested());
      addTearDown(bloc.close);

      final failure = await bloc.stream.firstWhere((state) => state is! RequestsLoading);

      expect(failure, isA<RequestsFailure>().having((state) => state.cause, 'cause', isA<RepositoryException>()));
    });

    test('acknowledging a rejection passes its key on', () async {
      final feed = _ScriptedFeed(stored);
      final bloc = blocOver(feed)..add(const RequestRejectionAcknowledged('key-1'));

      await pumpEventQueue();
      await bloc.close();

      expect(feed.acknowledged, ['key-1']);
    });
  });
}

final class _ScriptedFeed implements RequestsFeed {
  _ScriptedFeed(this.stored);

  final RequestsSnapshot? stored;
  final acknowledged = <String>[];

  @override
  Stream<RequestsSnapshot?> watch(User by) => Stream.value(stored);

  @override
  Future<void> refresh(User by) async =>
      throw const RepositoryException('No connection', failure: RepositoryFailure.unreachable);

  @override
  Future<void> acknowledge(String changeKey) async => acknowledged.add(changeKey);
}
