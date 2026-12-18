import 'package:domain/domain.dart';

abstract interface class WithdrawalSender {
  Future<Result<AdoptionRequest>> send(AdoptionRequestId id, {required String idempotencyKey});
}
