import 'package:device_notifications/device_notifications.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import '../widgets/rejected_changes.dart';

final class PluginDeviceAlerts implements DeviceAlerts {
  PluginDeviceAlerts({this.notifications});

  final Notifications? notifications;

  static Uri linkTo(AdoptionRequestId id) => Uri(scheme: 'utociste', host: 'app', path: '/requests/${id.value}');

  Notifications get _platform => notifications ?? NotificationsPlatform.instance;

  @override
  Future<AlertOutcome> tellRejected(RejectedChange change, {required String animalName}) async {
    final notification = DeviceNotification(
      id: change.key,
      title: 'Povlačenje nije prihvaćeno',
      body: rejectionMessage(change, animalName: animalName),
      link: linkTo(change.requestId),
    );
    return switch (await _platform.show(notification)) {
      ShowOutcome.shown => AlertOutcome.shown,
      ShowOutcome.permissionMissing => AlertOutcome.permissionDenied,
      ShowOutcome.unavailable => AlertOutcome.notAvailable,
    };
  }

  @override
  Future<AlertOutcome> askPermission() async => switch (await _platform.requestPermission()) {
    PermissionOutcome.granted => AlertOutcome.shown,
    PermissionOutcome.denied => AlertOutcome.permissionDenied,
    PermissionOutcome.unavailable => AlertOutcome.notAvailable,
  };
}
