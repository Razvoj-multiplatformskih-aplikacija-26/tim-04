import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/data/fake_sessions.dart';
import 'package:mobile/data/fake_shelter_repository.dart';
import 'package:mobile/data/seed.dart';
import 'package:mobile/dependencies.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

final class QueueingFeed implements RequestsFeed {
  QueueingFeed(this._online);

  final OnlineRequestsFeed _online;
  int refreshes = 0;

  @override
  Stream<RequestsSnapshot?> watch(User by) => _online
      .watch(by)
      .map(
        (snapshot) => snapshot == null
            ? null
            : RequestsSnapshot(
                requests: snapshot.requests,
                animals: snapshot.animals,
                refreshedAt: snapshot.refreshedAt,
                pending: {
                  for (final request in snapshot.requests)
                    if (request.id.value == 'r-04' && request.status == AdoptionRequestStatus.withdrawn) request.id,
                },
              ),
      );

  @override
  Future<void> refresh(User by) {
    refreshes++;
    return _online.refresh(by);
  }

  @override
  Future<void> acknowledge(String changeKey) => _online.acknowledge(changeKey);
}

void main() {
  setUpAll(initializeTestEnvironment);

  late QueueingFeed feed;

  Future<void> openApp(WidgetTester tester) async {
    usePhoneSize(tester);
    final shelter = FakeShelterRepository(latency: Duration.zero);
    final requests = FakeAdoptionRequestRepository(shelter);
    feed = QueueingFeed(OnlineRequestsFeed(requests: requests, animals: shelter, clock: const SystemClock()));
    await tester.pumpWidget(
      UtocisteApp(
        dependencies: AppDependencies(
          animals: shelter,
          requests: requests,
          requestsFeed: feed,
          sessions: FakeSessions(signedIn: currentUser),
          queuesChanges: true,
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('a withdrawal that waits is marked on the detail and in the list', (tester) async {
    await openApp(tester);
    await openTab(tester, 'Moji zahtevi');
    expect(find.text('Čeka slanje'), findsNothing);

    await tester.tap(find.text('Luna'));
    await settle(tester);
    await tester.tap(find.text('Povuci zahtev'));
    await settle(tester);
    await tester.tap(find.text('Povuci'));
    await settle(tester);

    expect(find.text('Povlačenje je sačuvano na telefonu i šalje se na server.'), findsOneWidget);
    expect(find.text('Čeka slanje'), findsOneWidget);
    expect(find.text('Povuci zahtev'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Čeka slanje'), findsOneWidget);
  });

  testWidgets('what waits is sent when the app starts and when the adopter returns to it', (tester) async {
    await openApp(tester);
    expect(feed.refreshes, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(feed.refreshes, 2);
  });
}
