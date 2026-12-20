import 'dart:async';

import 'package:domain/domain.dart';

import 'clock.dart';
import 'get_requests.dart';
import 'ports/adoption_request_repository.dart';
import 'ports/animal_repository.dart';
import 'ports/requests_feed.dart';

final class OnlineRequestsFeed implements RequestsFeed {
  OnlineRequestsFeed({required this.requests, required this.animals, required this.clock});

  final AdoptionRequestRepository requests;
  final AnimalRepository animals;
  final Clock clock;
  final _latest = <UserId, RequestsSnapshot>{};
  final _changes = StreamController<(UserId, RequestsSnapshot)>.broadcast();

  @override
  Stream<RequestsSnapshot?> watch(User by) => Stream.multi((listener) {
    listener.add(_latest[by.id]);
    final changes = _changes.stream.where((change) => change.$1 == by.id).listen((change) => listener.add(change.$2));
    listener.onCancel = changes.cancel;
  });

  @override
  Future<void> refresh(User by) async {
    final visible = await GetRequests(requests: requests)(by);
    final wanted = {for (final request in visible) request.animalId};
    final snapshot = RequestsSnapshot(
      requests: visible,
      animals: {
        if (wanted.isNotEmpty)
          for (final animal in await animals.animals())
            if (wanted.contains(animal.id)) animal.id: animal,
      },
      refreshedAt: clock.now(),
    );
    _latest[by.id] = snapshot;
    _changes.add((by.id, snapshot));
  }

  @override
  Future<void> acknowledge(String changeKey) async {}
}
