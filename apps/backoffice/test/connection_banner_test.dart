import 'dart:async';

import 'package:backoffice/widgets/connection_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the banner shows while the server cannot be reached and offers to try again', (tester) async {
    final reachability = StreamController<bool>();
    addTearDown(reachability.close);
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionBanner(
          reachability: reachability.stream,
          onRetry: () => retries++,
          child: const Text('Životinje'),
        ),
      ),
    );

    expect(find.text(ConnectionBanner.message), findsNothing);

    reachability.add(false);
    await tester.pump();
    expect(find.text(ConnectionBanner.message), findsOneWidget);
    expect(find.text('Životinje'), findsOneWidget);

    await tester.tap(find.text('Pokušaj ponovo'));
    expect(retries, 1);

    reachability.add(true);
    await tester.pump();
    expect(find.text(ConnectionBanner.message), findsNothing);
  });
}
