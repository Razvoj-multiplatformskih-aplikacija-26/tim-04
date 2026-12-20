import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'in_memory_animals.dart';
import 'in_memory_requests.dart';

void main() {
  const ana = User(id: UserId('u-ana'), name: 'Ana', role: Role.adopter);
  const marko = User(id: UserId('u-marko'), name: 'Marko', role: Role.adopter);
  const coordinator = User(id: UserId('u-coordinator'), name: 'Koordinator', role: Role.coordinator);
  final clock = FixedClock(DateTime.utc(2026, 12, 18, 9));

  Animal animal(String id, String name) => Animal(
    id: AnimalId(id),
    name: AnimalName.parse(name).valueOrNull!,
    species: Species.dog,
    birthDate: DateTime.utc(2022, 5, 10),
    description: 'Miran i druželjubiv pas.',
    enclosureId: const EnclosureId('e-1'),
    status: InQuarantine(since: DateTime.utc(2026, 11, 1), until: DateTime.utc(2026, 11, 20)),
    receivedAt: DateTime.utc(2026, 11, 1),
  );

  AdoptionRequest request(String id, User by, Animal animal) => AdoptionRequest(
    id: AdoptionRequestId(id),
    animalId: animal.id,
    applicantId: by.id,
    motivation: RequestMotivation.parse('Imamo veliko dvorište i mnogo slobodnog vremena.').valueOrNull!,
    createdAt: DateTime.utc(2026, 12, 1),
  );

  final rex = animal('a-rex', 'Rex');
  final luna = animal('a-luna', 'Luna');
  final anas = request('r-ana', ana, rex);
  final markos = request('r-marko', marko, luna);

  OnlineRequestsFeed feedOver(AdoptionRequestRepository requests) =>
      OnlineRequestsFeed(requests: requests, animals: InMemoryAnimals([rex, luna]), clock: clock);

  test('nothing is known before the first refresh', () async {
    final watch = WatchRequests(feed: feedOver(InMemoryRequests([anas])));

    expect(await watch(ana).first, isNull);
  });

  test('a refresh brings an adopter their own requests and only the animals from them', () async {
    final feed = feedOver(InMemoryRequests([anas, markos]));

    await RefreshRequests(feed: feed)(ana);
    final snapshot = (await WatchRequests(feed: feed)(ana).first)!;

    expect(snapshot.requests, [anas]);
    expect(snapshot.animals, {rex.id: rex});
    expect(snapshot.refreshedAt, clock.now());
    expect(snapshot.pending, isEmpty);
    expect(snapshot.rejections, isEmpty);
  });

  test('staff get every request', () async {
    final feed = feedOver(InMemoryRequests([anas, markos]));

    await feed.refresh(coordinator);

    expect((await feed.watch(coordinator).first)!.requests, [anas, markos]);
  });

  test('whoever is already watching gets every refresh', () async {
    final requests = InMemoryRequests([anas]);
    final feed = feedOver(requests);
    final seen = expectLater(
      feed.watch(ana).map((snapshot) => snapshot?.requests.single.status),
      emitsInOrder([null, AdoptionRequestStatus.pending, AdoptionRequestStatus.withdrawn]),
    );

    await feed.refresh(ana);
    await requests.save(anas.copyWith(status: AdoptionRequestStatus.withdrawn), from: AdoptionRequestStatus.pending);
    await feed.refresh(ana);

    await seen;
  });

  test('one user does not see what was refreshed for another', () async {
    final feed = feedOver(InMemoryRequests([anas, markos]));

    await feed.refresh(ana);

    expect(await feed.watch(marko).first, isNull);
  });

  test('a refresh that fails keeps the last requests', () async {
    final requests = _Unreliable([anas]);
    final feed = feedOver(requests);
    await feed.refresh(ana);

    requests.reachable = false;

    await expectLater(feed.refresh(ana), throwsA(isA<RepositoryException>()));
    expect((await feed.watch(ana).first)!.requests, [anas]);
  });
}

class _Unreliable extends InMemoryRequests {
  _Unreliable(super.requests);

  var reachable = true;

  @override
  Future<List<AdoptionRequest>> requests({UserId? applicant, AnimalId? animal}) async {
    if (!reachable) throw const RepositoryException('No connection', failure: RepositoryFailure.unreachable);
    return super.requests(applicant: applicant, animal: animal);
  }
}
