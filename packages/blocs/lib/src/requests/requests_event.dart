part of 'requests_bloc.dart';

sealed class AdoptionRequestEvent {
  const AdoptionRequestEvent();
}

final class MyRequestsRequested extends AdoptionRequestEvent {
  const MyRequestsRequested();
}

final class _RequestsArrived extends AdoptionRequestEvent {
  const _RequestsArrived(this.snapshot);

  final RequestsSnapshot? snapshot;
}

final class RequestSubmitted extends AdoptionRequestEvent {
  const RequestSubmitted(this.animalId, this.motivation);

  final AnimalId animalId;
  final RequestMotivation motivation;
}

final class RequestWithdrawn extends AdoptionRequestEvent {
  const RequestWithdrawn(this.id);

  final AdoptionRequestId id;
}

final class RequestApproved extends AdoptionRequestEvent {
  const RequestApproved(this.id);

  final AdoptionRequestId id;
}

final class RequestRejected extends AdoptionRequestEvent {
  const RequestRejected(this.id);

  final AdoptionRequestId id;
}

final class RequestRejectionAcknowledged extends AdoptionRequestEvent {
  const RequestRejectionAcknowledged(this.changeKey);

  final String changeKey;
}

final class RequestsNoticeAcknowledged extends AdoptionRequestEvent {
  const RequestsNoticeAcknowledged();
}

final class RequestsRefreshed extends AdoptionRequestEvent {
  const RequestsRefreshed([this.done]);

  final Completer<void>? done;
}
