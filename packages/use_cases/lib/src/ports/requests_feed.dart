import 'package:domain/domain.dart';

abstract interface class RequestsFeed {
  Stream<RequestsSnapshot?> watch(User by);

  Future<void> refresh(User by);

  Future<void> acknowledge(String changeKey);
}

final class RequestsSnapshot {
  const RequestsSnapshot({
    required this.requests,
    required this.animals,
    required this.refreshedAt,
    this.pending = const {},
    this.rejections = const [],
  });

  final List<AdoptionRequest> requests;

  final Map<AnimalId, Animal> animals;

  final DateTime refreshedAt;

  final Set<AdoptionRequestId> pending;

  final List<RejectedChange> rejections;
}

final class RejectedChange {
  const RejectedChange({
    required this.key,
    required this.requestId,
    required this.animalId,
    required this.intended,
    required this.current,
    required this.reason,
  });

  final String key;
  final AdoptionRequestId requestId;
  final AnimalId animalId;
  final AdoptionRequestStatus intended;

  final AdoptionRequestStatus? current;

  final DomainError? reason;

  @override
  bool operator ==(Object other) =>
      other is RejectedChange && other.key == key && other.current == current && other.reason == reason;

  @override
  int get hashCode => Object.hash(key, current, reason);

  @override
  String toString() => 'RejectedChange($key, ${intended.name}, now ${current?.name}, $reason)';
}
