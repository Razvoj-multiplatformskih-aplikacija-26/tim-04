import 'package:device_notifications/device_notifications.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_shelter_repository.dart';
import 'package:mobile/data/plugin_device_alerts.dart';
import 'package:mobile/widgets/rejected_changes.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

final class AnsweringAlerts implements DeviceAlerts {
  AnsweringAlerts(this.answer);

  final AlertOutcome answer;
  var asked = 0;

  @override
  Future<AlertOutcome> tellRejected(RejectedChange change, {required String animalName}) async => answer;

  @override
  Future<AlertOutcome> askPermission() async {
    asked++;
    return answer;
  }
}

final class RecordingNotifications implements Notifications {
  RecordingNotifications({this.answer = ShowOutcome.shown, this.permission = PermissionOutcome.granted});

  final ShowOutcome answer;
  final PermissionOutcome permission;
  final shown = <DeviceNotification>[];

  @override
  Future<PermissionOutcome> requestPermission() async => permission;

  @override
  Future<ShowOutcome> show(DeviceNotification notification) async {
    shown.add(notification);
    return answer;
  }
}

void main() {
  setUpAll(initializeTestEnvironment);

  const refused = RejectedChange(
    key: 'k-1',
    requestId: AdoptionRequestId('r-01'),
    animalId: AnimalId('a-maza'),
    intended: AdoptionRequestStatus.withdrawn,
    current: AdoptionRequestStatus.approved,
    reason: WithdrawNotAllowed(),
  );

  group('plugin device alerts', () {
    test('a refused withdrawal becomes a notification with the same words as the banner', () async {
      final notifications = RecordingNotifications();

      final outcome = await PluginDeviceAlerts(notifications: notifications).tellRejected(refused, animalName: 'Maza');

      expect(outcome, AlertOutcome.shown);
      final notification = notifications.shown.single;
      expect(notification.id, 'k-1');
      expect(notification.body, rejectionMessage(refused, animalName: 'Maza'));
      expect(notification.link, PluginDeviceAlerts.linkTo(const AdoptionRequestId('r-01')));
    });

    test('a missing permission and a device without notifications are told apart', () async {
      Future<AlertOutcome> showWith(ShowOutcome answer) =>
          PluginDeviceAlerts(notifications: RecordingNotifications(answer: answer))
              .tellRejected(refused, animalName: 'Maza');

      expect(await showWith(ShowOutcome.permissionMissing), AlertOutcome.permissionDenied);
      expect(await showWith(ShowOutcome.unavailable), AlertOutcome.notAvailable);
    });

    test('every permission answer of the device has its own outcome', () async {
      Future<AlertOutcome> askWith(PermissionOutcome permission) =>
          PluginDeviceAlerts(notifications: RecordingNotifications(permission: permission)).askPermission();

      expect(await askWith(PermissionOutcome.granted), AlertOutcome.shown);
      expect(await askWith(PermissionOutcome.denied), AlertOutcome.permissionDenied);
      expect(await askWith(PermissionOutcome.unavailable), AlertOutcome.notAvailable);
    });

    test('a platform without an implementation shows nothing and asks nothing', () async {
      final alerts = PluginDeviceAlerts(notifications: UnavailableNotifications());

      expect(await alerts.tellRejected(refused, animalName: 'Maza'), AlertOutcome.notAvailable);
      expect(await alerts.askPermission(), AlertOutcome.notAvailable);
    });
  });

  group('notifications screen', () {
    Future<AnsweringAlerts> openNotifications(WidgetTester tester, AlertOutcome answer) async {
      usePhoneSize(tester);
      final alerts = AnsweringAlerts(answer);
      await tester.pumpWidget(appWith(FakeShelterRepository(), alerts: alerts));
      await settle(tester);
      await openTab(tester, 'Moji zahtevi');
      await tester.tap(find.byTooltip('Obaveštenja'));
      await settle(tester);
      return alerts;
    }

    testWidgets('allowed notifications are reported as on', (tester) async {
      await openNotifications(tester, AlertOutcome.shown);

      expect(find.text('Obaveštenja su uključena.'), findsOneWidget);
      expect(find.text('Pokušaj ponovo'), findsNothing);
    });

    testWidgets('refused permission tells the adopter where to turn it on and lets them ask again', (tester) async {
      final alerts = await openNotifications(tester, AlertOutcome.permissionDenied);

      expect(find.text('Obaveštenja su isključena. Uključite ih u podešavanjima telefona.'), findsOneWidget);

      await tester.tap(find.text('Pokušaj ponovo'));
      await settle(tester);

      expect(alerts.asked, 2);
    });

    testWidgets('a device without notifications points to the rejected changes banner', (tester) async {
      await openNotifications(tester, AlertOutcome.notAvailable);

      expect(
        find.text('Obaveštenja nisu dostupna na ovom uređaju. Odbijene izmene vidite na ekranu Moji zahtevi.'),
        findsOneWidget,
      );
    });
  });
}
