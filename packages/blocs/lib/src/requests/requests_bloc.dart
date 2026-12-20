import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'requests_event.dart';
part 'requests_state.dart';

final class AdoptionRequestBloc extends Bloc<AdoptionRequestEvent, AdoptionRequestState> {
  AdoptionRequestBloc({
    required this.user,
    required this.watchRequests,
    required this.refreshRequests,
    required this.acknowledgeRejection,
    required this.submitRequest,
    required this.withdrawRequest,
    required this.approveRequest,
    required this.rejectRequest,
    this.refreshEvery,
  }) : super(const RequestsLoading()) {
    on<MyRequestsRequested>(_onRequested);
    on<_RequestsArrived>(_onArrived);
    on<RequestsRefreshed>((event, emit) async {
      try {
        await _refresh(emit);
      } finally {
        event.done?.complete();
      }
    });
    on<RequestSubmitted>(
      (event, emit) => _act(
        emit,
        () => submitRequest(animalId: event.animalId, motivation: event.motivation, by: user),
        (request) => request,
      ),
    );
    on<RequestWithdrawn>(
      (event, emit) => _act(emit, () => withdrawRequest(id: event.id, by: user), (request) => request),
    );
    on<RequestRejected>((event, emit) => _act(emit, () => rejectRequest(id: event.id, by: user), (request) => request));
    on<RequestApproved>(
      (event, emit) => _act(emit, () => approveRequest(id: event.id, by: user), (outcome) => outcome.approved),
    );
    on<RequestRejectionAcknowledged>((event, emit) => acknowledgeRejection(event.changeKey));
    on<RequestsNoticeAcknowledged>((event, emit) {
      final current = state;
      if (current is RequestsLoaded && current.notice != null) emit(current.copyWith(clearNotice: true));
    });
  }

  final User user;
  final WatchRequests watchRequests;
  final RefreshRequests refreshRequests;
  final AcknowledgeRejection acknowledgeRejection;
  final SubmitRequest submitRequest;
  final WithdrawRequest withdrawRequest;
  final ApproveRequest approveRequest;
  final RejectRequest rejectRequest;
  final Duration? refreshEvery;

  StreamSubscription<RequestsSnapshot?>? _feed;
  Timer? _poll;
  Object? _refreshFailure;

  Future<void> _onRequested(MyRequestsRequested event, Emitter<AdoptionRequestState> emit) async {
    emit(const RequestsLoading());
    unawaited(_feed?.cancel());
    _feed = watchRequests(user).listen((snapshot) => add(_RequestsArrived(snapshot)), onError: addError);
    _poll?.cancel();
    if (refreshEvery case final every?) _poll = Timer.periodic(every, (_) => add(const RequestsRefreshed()));
    await _refresh(emit);
  }

  void _onArrived(_RequestsArrived event, Emitter<AdoptionRequestState> emit) {
    final snapshot = event.snapshot;
    if (snapshot == null) return;
    emit(
      _loaded.copyWith(
        requests: snapshot.requests,
        animals: snapshot.animals,
        refreshedAt: snapshot.refreshedAt,
        refreshFailure: _refreshFailure,
        pending: snapshot.pending,
        rejections: snapshot.rejections,
      ),
    );
  }

  Future<void> _refresh(Emitter<AdoptionRequestState> emit) async {
    try {
      await refreshRequests(user);
      _refreshFailure = null;
      final current = state;
      if (current is RequestsLoaded && current.refreshFailure != null) {
        emit(current.copyWith(clearRefreshFailure: true));
      }
    } catch (cause) {
      _refreshFailure = cause;
      final current = state;
      emit(
        current is RequestsLoaded && current.refreshedAt != null
            ? current.copyWith(refreshFailure: cause)
            : RequestsFailure(cause),
      );
    }
  }

  Future<void> _act<T>(
    Emitter<AdoptionRequestState> emit,
    Future<Result<T>> Function() action,
    AdoptionRequest Function(T value) saved,
  ) async {
    if (_loaded.busy) return;
    emit(_loaded.copyWith(busy: true, clearNotice: true));
    RequestsNotice notice;
    try {
      notice = switch (await action()) {
        Failure(:final error) => RequestRefused(error),
        Success(:final value) => RequestSaved(saved(value)),
      };
    } catch (cause) {
      notice = RequestFailed(cause);
    }
    emit(_loaded.copyWith(busy: false, notice: notice));
    await _refresh(emit);
  }

  RequestsLoaded get _loaded => switch (state) {
    final RequestsLoaded loaded => loaded,
    _ => const RequestsLoaded(requests: []),
  };

  @override
  Future<void> close() async {
    _poll?.cancel();
    await _feed?.cancel();
    return super.close();
  }
}
