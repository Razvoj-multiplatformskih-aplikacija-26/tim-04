import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_shelter_repository.dart';

import 'support.dart';

void main() {
  setUpAll(initializeTestEnvironment);

  testWidgets('withdraws a request only after the dialog is confirmed', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(appWith(FakeShelterRepository(latency: Duration.zero)));
    await settle(tester);
    await openTab(tester, 'Moji zahtevi');

    await tester.tap(find.text('Luna'));
    await settle(tester);
    await tester.tap(find.text('Povuci zahtev'));
    await settle(tester);
    expect(find.text('Povući zahtev?'), findsOneWidget);

    await tester.tap(find.text('Odustani'));
    await settle(tester);
    expect(find.text('Na čekanju'), findsWidgets);

    await tester.tap(find.text('Povuci zahtev'));
    await settle(tester);
    await tester.tap(find.text('Povuci'));
    await settle(tester);
    expect(find.text('Zahtev je povučen.'), findsOneWidget);
    expect(find.text('Povučen'), findsWidgets);
    expect(find.text('Povuci zahtev'), findsNothing);
  });

  testWidgets('my requests name their animals even when the catalog did not load', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(appWith(FakeShelterRepository(latency: Duration.zero)..failNextRequest()));
    await settle(tester);
    expect(find.textContaining('Katalog traži vezu sa serverom.'), findsOneWidget);

    await openTab(tester, 'Moji zahtevi');
    expect(find.text('Na mreži'), findsOneWidget);
    expect(find.text('a-02'), findsNothing);

    await tester.tap(find.text('Luna'));
    await settle(tester);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Motivacija'), findsOneWidget);
  });

  testWidgets('a lost connection keeps the requests and lights the lamp until it is back', (tester) async {
    usePhoneSize(tester);
    final repository = FakeShelterRepository(latency: Duration.zero);
    await tester.pumpWidget(appWith(repository));
    await settle(tester);
    await openTab(tester, 'Moji zahtevi');

    repository.failNextRequest();
    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    expect(find.textContaining('Van mreže · poslednja veza'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);

    await tester.tap(find.text('Luna'));
    await settle(tester);
    expect(find.textContaining('Van mreže · poslednja veza'), findsOneWidget);

    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    expect(find.text('Na mreži'), findsOneWidget);
  });

  testWidgets('requests that were never loaded say why there is nothing to show', (tester) async {
    usePhoneSize(tester);
    final repository = FakeShelterRepository(latency: Duration.zero);
    await tester.pumpWidget(appWith(repository));
    await settle(tester);

    repository.failNextRequest();
    await openTab(tester, 'Moji zahtevi');
    expect(find.text('Van mreže'), findsOneWidget);
    expect(find.text('Nema veze sa serverom.'), findsOneWidget);

    await tester.tap(find.text('Pokušaj ponovo'));
    await settle(tester);
    expect(find.text('Na mreži'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
  });
}
