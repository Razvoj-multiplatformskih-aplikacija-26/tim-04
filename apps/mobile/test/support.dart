import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/app.dart';
import 'package:mobile/data/fake_shelter_repository.dart';
import 'package:mobile/dependencies.dart';
import 'package:use_cases/use_cases.dart';

Future<void> initializeTestEnvironment() => initializeDateFormatting('sr_Latn');

Widget appWith(FakeShelterRepository repository, {SessionRepository? sessions, DeviceAlerts? alerts}) => UtocisteApp(
  dependencies: AppDependencies.fake(repository: repository, sessions: sessions, alerts: alerts),
);

Future<void> settle(WidgetTester tester) => tester.pumpAndSettle(const Duration(milliseconds: 100));

void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
  await settle(tester);
}

Future<void> openRequestForm(WidgetTester tester, String animalName) async {
  await tester.tap(find.text(animalName));
  await settle(tester);
  await tester.tap(find.text('Podnesi zahtev'));
  await settle(tester);
}

final class RecordingAlerts implements DeviceAlerts {
  final told = <(RejectedChange, String)>[];
  AlertOutcome answer = AlertOutcome.shown;
  bool broken = false;

  @override
  Future<AlertOutcome> tellRejected(RejectedChange change, {required String animalName}) async {
    told.add((change, animalName));
    if (broken) throw Exception('notification channel is gone');
    return answer;
  }

  @override
  Future<AlertOutcome> askPermission() async => answer;
}

final class FakeWithdrawalServer implements WithdrawalSender {
  FakeWithdrawalServer(this.shelter);

  final FakeShelterRepository shelter;
  final attempts = <(String, String)>[];
  final _answers = <String, Result<AdoptionRequest>>{};
  RepositoryFailure? failure;
  bool loseNextAnswer = false;

  int get executed => _answers.length;

  @override
  Future<Result<AdoptionRequest>> send(AdoptionRequestId id, {required String idempotencyKey}) async {
    attempts.add((id.value, idempotencyKey));
    if (failure case final failure?) throw RepositoryException('Simulated failure', failure: failure);
    final answer = _answers[idempotencyKey] ??= await _withdraw(id);
    if (loseNextAnswer) {
      loseNextAnswer = false;
      throw const RepositoryException('Answer lost', failure: RepositoryFailure.unreachable);
    }
    return answer;
  }

  Future<Result<AdoptionRequest>> _withdraw(AdoptionRequestId id) async {
    final requests = FakeAdoptionRequestRepository(shelter);
    final current = await requests.find(id);
    return switch (current) {
      null => const Failure(NotFound()),
      AdoptionRequest(status: AdoptionRequestStatus.withdrawn) => Success(current),
      AdoptionRequest(status: AdoptionRequestStatus.pending) => requests.save(
        current.copyWith(status: AdoptionRequestStatus.withdrawn),
        from: AdoptionRequestStatus.pending,
      ),
      _ => const Failure(WithdrawNotAllowed()),
    };
  }
}
