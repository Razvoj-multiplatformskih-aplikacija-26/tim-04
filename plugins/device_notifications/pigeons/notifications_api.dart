import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/notifications_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/raf/rma/device_notifications/NotificationsApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.rma.device_notifications'),
  ),
)
class NotificationMessage {
  NotificationMessage({required this.id, required this.title, required this.body, required this.link});

  String id;
  String title;
  String body;
  String link;
}

enum PermissionResult { granted, denied, notSupported }

enum ShowResult { shown, permissionMissing, notSupported }

@HostApi()
abstract class NotificationsApi {
  @async
  PermissionResult requestPermission();

  ShowResult show(NotificationMessage message);
}
