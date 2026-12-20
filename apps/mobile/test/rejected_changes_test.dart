import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/data/fake_sessions.dart';
import 'package:mobile/data/fake_shelter_repository.dart';
import 'package:mobile/data/seed.dart';
import 'package:mobile/dependencies.dart';
import 'package:mobile/widgets/rejected_changes.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

const luna = AdoptionRequestId('r-04');

final class ScriptedFeed implements RequestsFeed {
  ScriptedFeed(this._online);

  final OnlineRequestsFeed _online;
  final _again = StreamController<void>.broadcast();
  RequestsSnapshot? _last;
  Set<AdoptionRequestId> pending = {};
  List<RejectedChange> rejections = [];

  void show({Set<AdoptionRequestId>? pending, List<RejectedChange>? rejections}) {
    this.pending = pending ?? this.pending;
    this.rejections = rejections ?? this.rejections;
    _again.add(null);
  }

  RequestsSnapshot? _shown(RequestsSnapshot? snapshot) => snapshot == null
      ? null
      : RequestsSnapshot(
          requests: snapshot.requests,
          animals: snapshot.animals,
          refreshedAt: snapshot.refreshedAt,
          pending: pending,
          rejections: rejections,
        );

  @override
  Stream<RequestsSnapshot?> watch(User by) => Stream.multi((listener) {
    final online = _online.watch(by).listen((snapshot) => listener.add(_shown(_last = snapshot)));
    final again = _again.stream.listen((_) => listener.add(_shown(_last)));
    listener.onCancel = () => Future.wait([online.cancel(), again.cancel()]);
  });

  @override
  Future<void> refresh(User by) => _online.refresh(by);

  @override
  Future<void> acknowledge(String changeKey) async {
    rejections = [
      for (final change in rejections)
        if (change.key != changeKey) change,
    ];
    _again.add(null);
  }
}

RejectedChange rejected({AdoptionRequestStatus? current, DomainError? reason = const WithdrawNotAllowed()}) =>
    RejectedChange(
      key: 'k-1',
      requestId: luna,
      animalId: const AnimalId('a-02'),
      intended: AdoptionRequestStatus.withdrawn,
      current: current,
      reason: reason,
    );

void main() {
  setUpAll(initializeTestEnvironment);

  late ScriptedFeed feed;

  Future<void> openApp(WidgetTester tester, {Stream<int> unsent = const Stream.empty()}) async {
    usePhoneSize(tester);
    final shelter = FakeShelterRepository(latency: Duration.zero);
    final requests = FakeAdoptionRequestRepository(shelter);
    feed = ScriptedFeed(OnlineRequestsFeed(requests: requests, animals: shelter, clock: const SystemClock()));
    await tester.pumpWidget(
      UtocisteApp(
        dependencies: AppDependencies(
          animals: shelter,
          requests: requests,
          requestsFeed: feed,
          sessions: FakeSessions(signedIn: currentUser),
          queuesChanges: true,
          unsentWithdrawals: unsent,
        ),
      ),
    );
    await settle(tester);
  }

  test('the message says what the server decided meanwhile and what the adopter can do', () {
    expect(
      rejectionMessage(rejected(current: AdoptionRequestStatus.approved), animalName: 'Luna'),
      'Zahtev za udomljavanje (Luna) je u međuvremenu odobren, pa povlačenje nije prihvaćeno. '
      'Ako ne želite udomljavanje, javite se utočištu.',
    );
    expect(
      rejectionMessage(rejected(current: AdoptionRequestStatus.rejected), animalName: 'Luna'),
      'Zahtev za udomljavanje (Luna) je u međuvremenu odbijen, pa povlačenje nije potrebno.',
    );
    expect(
      rejectionMessage(rejected(reason: const NotFound())),
      'Zahtev za udomljavanje nije povučen. Traženi podatak ne postoji.',
    );
    expect(
      rejectionMessage(rejected(reason: null)),
      'Zahtev za udomljavanje nije povučen. Razlog nije poznat ovoj verziji aplikacije.',
    );
  });

  testWidgets('a refused withdrawal stays on my requests and on the detail until it is read', (tester) async {
    await openApp(tester);
    feed.show(rejections: [rejected(current: AdoptionRequestStatus.approved)]);
    await openTab(tester, 'Moji zahtevi');
    expect(find.textContaining('(Luna) je u međuvremenu odobren'), findsOneWidget);

    await tester.tap(find.text('Luna'));
    await settle(tester);
    expect(find.textContaining('(Luna) je u međuvremenu odobren'), findsOneWidget);

    await tester.tap(find.text('U redu'));
    await settle(tester);
    expect(find.textContaining('je u međuvremenu odobren'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.textContaining('je u međuvremenu odobren'), findsNothing);
  });

  testWidgets('logging out with a withdrawal that waits asks first and says who it waits for', (tester) async {
    final unsent = StreamController<int>.broadcast();
    addTearDown(unsent.close);
    await openApp(tester, unsent: unsent.stream);
    feed.show(pending: {luna});
    await openTab(tester, 'Moji zahtevi');
    await openTab(tester, 'Životinje');

    await tester.tap(find.byTooltip('Odjavi se'));
    await settle(tester);
    expect(find.textContaining('Neposlata povlačenja: 1.'), findsOneWidget);
    expect(find.textContaining('kao ${currentUser.name}'), findsOneWidget);

    await tester.tap(find.text('Ostani prijavljen'));
    await settle(tester);
    expect(find.byType(LoginScreen), findsNothing);

    await tester.tap(find.byTooltip('Odjavi se'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Odjavi se'));
    await settle(tester);
    unsent.add(1);
    await settle(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Neposlata povlačenja (1) čekaju da se ponovo prijavite.'), findsOneWidget);
  });

  testWidgets('without waiting withdrawals and with a network the logout asks nothing', (tester) async {
    await openApp(tester);

    await tester.tap(find.byTooltip('Odjavi se'));
    await settle(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
