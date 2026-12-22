import 'ports/device_alerts.dart';
import 'ports/requests_feed.dart';

final class AnnounceRejection {
  const AnnounceRejection({required this.alerts});

  final DeviceAlerts alerts;

  Future<AlertOutcome> call(RejectedChange change, {required String animalName}) async {
    try {
      return await alerts.tellRejected(change, animalName: animalName);
    } on Exception {
      return AlertOutcome.notAvailable;
    }
  }
}

final class AskForAlerts {
  const AskForAlerts({required this.alerts});

  final DeviceAlerts alerts;

  Future<AlertOutcome> call() async {
    try {
      return await alerts.askPermission();
    } on Exception {
      return AlertOutcome.notAvailable;
    }
  }
}
