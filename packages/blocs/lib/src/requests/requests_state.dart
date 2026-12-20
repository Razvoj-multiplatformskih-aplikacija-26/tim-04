part of 'requests_bloc.dart';

sealed class AdoptionRequestState extends Equatable {
  const AdoptionRequestState();

  @override
  List<Object?> get props => [];
}

final class RequestsLoading extends AdoptionRequestState {
  const RequestsLoading();
}

final class RequestsFailure extends AdoptionRequestState {
  const RequestsFailure(this.cause);

  final Object cause;
  @override
  List<Object?> get props => [cause];
}

final class RequestsLoaded extends AdoptionRequestState {
  const RequestsLoaded({
    required this.requests,
    this.animals = const {},
    this.refreshedAt,
    this.refreshFailure,
    this.pending = const {},
    this.rejections = const [],
    this.busy = false,
    this.notice,
  });

  final List<AdoptionRequest> requests;
  final Map<AnimalId, Animal> animals;
  final DateTime? refreshedAt;
  final Object? refreshFailure;
  final Set<AdoptionRequestId> pending;
  final List<RejectedChange> rejections;
  final bool busy;
  final RequestsNotice? notice;

  bool get isEmpty => requests.isEmpty;

  @override
  List<Object?> get props => [requests, animals, refreshedAt, refreshFailure, pending, rejections, busy, notice];

  RequestsLoaded copyWith({
    List<AdoptionRequest>? requests,
    Map<AnimalId, Animal>? animals,
    DateTime? refreshedAt,
    Object? refreshFailure,
    bool clearRefreshFailure = false,
    Set<AdoptionRequestId>? pending,
    List<RejectedChange>? rejections,
    bool? busy,
    RequestsNotice? notice,
    bool clearNotice = false,
  }) => RequestsLoaded(
    requests: requests ?? this.requests,
    animals: animals ?? this.animals,
    refreshedAt: refreshedAt ?? this.refreshedAt,
    refreshFailure: clearRefreshFailure ? null : (refreshFailure ?? this.refreshFailure),
    pending: pending ?? this.pending,
    rejections: rejections ?? this.rejections,
    busy: busy ?? this.busy,
    notice: clearNotice ? null : (notice ?? this.notice),
  );
}

bool bringsNotice(AdoptionRequestState previous, AdoptionRequestState current) =>
    current is RequestsLoaded &&
    current.notice != null &&
    (previous is! RequestsLoaded || previous.notice != current.notice);

sealed class RequestsNotice extends Equatable {
  const RequestsNotice();

  @override
  List<Object?> get props => [];
}

final class RequestSaved extends RequestsNotice {
  const RequestSaved(this.request);

  final AdoptionRequest request;

  @override
  List<Object?> get props => [request];
}

final class RequestRefused extends RequestsNotice {
  const RequestRefused(this.error);

  final DomainError error;

  @override
  List<Object?> get props => [error];
}

final class RequestFailed extends RequestsNotice {
  const RequestFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}
