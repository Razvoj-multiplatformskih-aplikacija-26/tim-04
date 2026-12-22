import 'requests_feed.dart';

enum AlertOutcome { shown, permissionDenied, notAvailable }

abstract interface class DeviceAlerts {
  Future<AlertOutcome> tellRejected(RejectedChange change, {required String animalName});

  Future<AlertOutcome> askPermission();
}

final class NoDeviceAlerts implements DeviceAlerts {
  const NoDeviceAlerts();

  @override
  Future<AlertOutcome> tellRejected(RejectedChange change, {required String animalName}) async =>
      AlertOutcome.notAvailable;

  @override
  Future<AlertOutcome> askPermission() async => AlertOutcome.notAvailable;
}
