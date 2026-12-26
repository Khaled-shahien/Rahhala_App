import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';

enum TripNoticeKind { saved, regenerated, failed }

/// Something to tell the traveler once. Two notices are never equal, so the
/// same text is shown again when it happens again.
class TripNotice {
  TripNotice(this.kind, [this.message]);

  final TripNoticeKind kind;

  /// Set for [TripNoticeKind.failed].
  final String? message;
}

class TripPlanState extends Equatable {
  const TripPlanState({
    required this.trip,
    this.isLoading = false,
    this.isSaving = false,
    this.isRegenerating = false,
    this.source,
    this.loadError,
    this.notice,
  });

  final Trip trip;
  final bool isLoading;
  final bool isSaving;
  final bool isRegenerating;

  /// The trip of the account that [trip] is a new version of.
  final Trip? source;

  /// Whether the last new version can be taken back.
  bool get canUndo =>
      !trip.isInAccount && (trip.previousPlan != null || source != null);

  /// Why the days are missing.
  final String? loadError;
  final TripNotice? notice;

  TripPlanState copyWith({
    Trip? trip,
    bool? isLoading,
    bool? isSaving,
    bool? isRegenerating,
    Trip? Function()? source,
    String? Function()? loadError,
    TripNotice? notice,
  }) =>
      TripPlanState(
        trip: trip ?? this.trip,
        isLoading: isLoading ?? this.isLoading,
        isSaving: isSaving ?? this.isSaving,
        isRegenerating: isRegenerating ?? this.isRegenerating,
        source: source == null ? this.source : source(),
        loadError: loadError == null ? this.loadError : loadError(),
        notice: notice ?? this.notice,
      );

  @override
  List<Object?> get props =>
      [trip, isLoading, isSaving, isRegenerating, source, loadError, notice];
}

/// One open trip: loads its days, saves it and asks for another version.
class TripPlanCubit extends Cubit<TripPlanState> {
  TripPlanCubit({required Trip trip, required TripHistoryRepository repository})
      : _repository = repository,
        super(TripPlanState(trip: trip));

  final TripHistoryRepository _repository;

  Future<void> load() async {
    if (state.isLoading || state.trip.hasDays) return;
    emit(state.copyWith(isLoading: true, loadError: () => null));
    final result = await _repository.loadTrip(state.trip);
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.copyWith(
        isLoading: false,
        loadError: () => failure.message,
      ),
      (trip) => state.copyWith(isLoading: false, trip: trip),
    ));
  }

  Future<void> save() async {
    if (state.isSaving || state.isRegenerating || state.trip.isInAccount) {
      return;
    }
    emit(state.copyWith(isSaving: true));
    final result = await _repository.saveToAccount(state.trip);
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.copyWith(
        isSaving: false,
        notice: TripNotice(TripNoticeKind.failed, failure.message),
      ),
      (trip) => state.copyWith(
        isSaving: false,
        trip: trip,
        notice: TripNotice(TripNoticeKind.saved),
      ),
    ));
  }

  Future<void> regenerate() async {
    if (state.isSaving || state.isRegenerating) return;
    final before = state.trip;
    emit(state.copyWith(isRegenerating: true));
    final result = await _repository.regenerate(before);
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.copyWith(
        isRegenerating: false,
        notice: TripNotice(TripNoticeKind.failed, failure.message),
      ),
      (trip) => state.copyWith(
        isRegenerating: false,
        trip: trip,
        source: trip.id == before.id ? null : () => before,
        notice: TripNotice(TripNoticeKind.regenerated),
      ),
    ));
  }

  /// Brings back the plan that the last new version replaced. It also works
  /// after the page was left, because the notice with "Undo" is still there.
  Future<void> undoRegenerate() async {
    if (!state.canUndo || state.isSaving || state.isRegenerating) return;
    final source = state.source;
    if (state.trip.previousPlan == null && source != null) {
      await _repository.delete(state.trip);
      if (!isClosed) emit(state.copyWith(trip: source, source: () => null));
      return;
    }
    final trip = await _repository.undoRegenerate(state.trip);
    if (!isClosed) emit(state.copyWith(trip: trip));
  }

  /// Changes what the traveler added. The page shows it at once.
  Future<void> changeCompanion(
    TripCompanion Function(TripCompanion companion) change,
  ) async {
    final trip = state.trip;
    emit(
        state.copyWith(trip: trip.copyWith(companion: change(trip.companion))));
    await _repository.changeCompanion(trip, change);
  }
}
