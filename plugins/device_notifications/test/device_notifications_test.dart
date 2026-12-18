import 'package:device_notifications/device_notifications.dart';
import 'package:device_notifications/src/notifications_api.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _prefix = 'dev.flutter.pigeon.device_notifications.NotificationsApi';

List<Object?> answerOnChannel(String method, Object answer) {
  final received = <Object?>[];
  final channel = '$_prefix.$method';
  const codec = NotificationsApi.pigeonChannelCodec;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, (message) async {
    final arguments = codec.decodeMessage(message) as List<Object?>?;
    received.add(arguments?.single);
    return codec.encodeMessage([answer]);
  });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, null),
  );
  return received;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final notification = DeviceNotification(
    id: 'rejected-key-1',
    title: 'Povlačenje nije prihvaćeno',
    body: 'Zahtev za Lunu je u međuvremenu odobren.',
    link: Uri.parse('utociste://app/requests/r-04'),
  );

  test('the notification crosses the channel with every field and Android answers that it is shown', () async {
    final received = answerOnChannel('show', ShowResult.shown);

    expect(await ChannelNotifications().show(notification), ShowOutcome.shown);
    final sent = received.single! as NotificationMessage;
    expect(
      (sent.id, sent.title, sent.body, sent.link),
      (
        'rejected-key-1',
        'Povlačenje nije prihvaćeno',
        'Zahtev za Lunu je u međuvremenu odobren.',
        'utociste://app/requests/r-04',
      ),
    );
  });

  test('a notification without permission is reported as permission missing', () async {
    answerOnChannel('show', ShowResult.permissionMissing);

    expect(await ChannelNotifications().show(notification), ShowOutcome.permissionMissing);
  });

  test('a device that cannot show it is reported as unavailable', () async {
    answerOnChannel('show', ShowResult.notSupported);

    expect(await ChannelNotifications().show(notification), ShowOutcome.unavailable);
  });

  test('the answer to the permission request comes back from Android', () async {
    for (final (answer, outcome) in [
      (PermissionResult.granted, PermissionOutcome.granted),
      (PermissionResult.denied, PermissionOutcome.denied),
      (PermissionResult.notSupported, PermissionOutcome.unavailable),
    ]) {
      answerOnChannel('requestPermission', answer);

      expect(await ChannelNotifications().requestPermission(), outcome);
    }
  });

  test('a platform without an implementation registers the Dart class that answers unavailable', () async {
    UnavailableNotifications.registerWith();
    addTearDown(() => NotificationsPlatform.instance = ChannelNotifications());

    expect(await NotificationsPlatform.instance.show(notification), ShowOutcome.unavailable);
    expect(await NotificationsPlatform.instance.requestPermission(), PermissionOutcome.unavailable);
  });

  test('a channel without a receiver fails loudly instead of answering for the platform', () async {
    await expectLater(ChannelNotifications().show(notification), throwsA(isA<PlatformException>()));
  });
}
