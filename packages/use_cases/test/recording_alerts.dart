import 'package:use_cases/use_cases.dart';

final class RecordingAlerts implements DeviceAlerts {
  RecordingAlerts({this.answer = AlertOutcome.shown, this.permission = AlertOutcome.shown});

  final AlertOutcome answer;
  final AlertOutcome permission;
  final told = <(String, String)>[];
  var asked = 0;

  @override
  Future<AlertOutcome> tellRejected(RejectedChange change, {required String animalName}) async {
    told.add((change.key, animalName));
    return answer;
  }

  @override
  Future<AlertOutcome> askPermission() async {
    asked++;
    return permission;
  }
}

final class BrokenAlerts implements DeviceAlerts {
  @override
  Future<AlertOutcome> tellRejected(RejectedChange change, {required String animalName}) =>
      throw Exception('notification channel is gone');

  @override
  Future<AlertOutcome> askPermission() => throw Exception('notification channel is gone');
}
