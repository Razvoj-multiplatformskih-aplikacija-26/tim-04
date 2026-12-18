import 'notifications_api.g.dart';

enum PermissionOutcome { granted, denied, unavailable }

enum ShowOutcome { shown, permissionMissing, unavailable }

final class DeviceNotification {
  const DeviceNotification({required this.id, required this.title, required this.body, required this.link});

  final String id;
  final String title;
  final String body;
  final Uri link;
}

abstract interface class Notifications {
  Future<PermissionOutcome> requestPermission();

  Future<ShowOutcome> show(DeviceNotification notification);
}

abstract final class NotificationsPlatform {
  static Notifications instance = ChannelNotifications();
}

final class ChannelNotifications implements Notifications {
  ChannelNotifications({NotificationsApi? api}) : _api = api ?? NotificationsApi();

  final NotificationsApi _api;

  @override
  Future<PermissionOutcome> requestPermission() async => switch (await _api.requestPermission()) {
    PermissionResult.granted => PermissionOutcome.granted,
    PermissionResult.denied => PermissionOutcome.denied,
    PermissionResult.notSupported => PermissionOutcome.unavailable,
  };

  @override
  Future<ShowOutcome> show(DeviceNotification notification) async {
    final message = NotificationMessage(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      link: notification.link.toString(),
    );
    return switch (await _api.show(message)) {
      ShowResult.shown => ShowOutcome.shown,
      ShowResult.permissionMissing => ShowOutcome.permissionMissing,
      ShowResult.notSupported => ShowOutcome.unavailable,
    };
  }
}

final class UnavailableNotifications implements Notifications {
  static void registerWith() => NotificationsPlatform.instance = UnavailableNotifications();

  @override
  Future<PermissionOutcome> requestPermission() async => PermissionOutcome.unavailable;

  @override
  Future<ShowOutcome> show(DeviceNotification notification) async => ShowOutcome.unavailable;
}
