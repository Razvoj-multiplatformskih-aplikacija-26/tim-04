import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'recording_alerts.dart';

void main() {
  const refused = RejectedChange(
    key: 'k-1',
    requestId: AdoptionRequestId('r-01'),
    animalId: AnimalId('a-maza'),
    intended: AdoptionRequestStatus.withdrawn,
    current: AdoptionRequestStatus.approved,
    reason: WithdrawNotAllowed(),
  );

  test('a refused withdrawal is handed to the device with the animal name and its answer comes back', () async {
    final alerts = RecordingAlerts(answer: AlertOutcome.permissionDenied);

    final outcome = await AnnounceRejection(alerts: alerts)(refused, animalName: 'Maza');

    expect(outcome, AlertOutcome.permissionDenied);
    expect(alerts.told, [('k-1', 'Maza')]);
  });

  test('a device that fails to show the alert does not break the caller', () async {
    final outcome = await AnnounceRejection(alerts: BrokenAlerts())(refused, animalName: 'Maza');

    expect(outcome, AlertOutcome.notAvailable);
  });

  test('asking for alerts returns what the device answered', () async {
    final alerts = RecordingAlerts(permission: AlertOutcome.shown);

    expect(await AskForAlerts(alerts: alerts)(), AlertOutcome.shown);
    expect(alerts.asked, 1);
  });

  test('a device that fails while asking for alerts counts as not available', () async {
    expect(await AskForAlerts(alerts: BrokenAlerts())(), AlertOutcome.notAvailable);
  });

  test('without alerts on the device nothing is shown and nothing is asked', () async {
    const none = NoDeviceAlerts();

    expect(await AnnounceRejection(alerts: none)(refused, animalName: 'Maza'), AlertOutcome.notAvailable);
    expect(await AskForAlerts(alerts: none)(), AlertOutcome.notAvailable);
  });
}
