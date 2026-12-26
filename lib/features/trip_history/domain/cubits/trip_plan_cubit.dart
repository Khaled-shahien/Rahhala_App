import 'dart:async';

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
        super(TripPlanState(trip: trip)) {
    // The same trip can change elsewhere: a new version that was asked for
    // before the page was opened again, or an "Undo" that is still offered.
    _changes = repository.changes.listen((_) => unawaited(_readAgain()));
  }

  final TripHistoryRepository _repository;
  late final StreamSubscription<void> _changes;

  /// Rises with every change made here, which is newer than a read that began
  /// before it.
  int _edits = 0;

  @override
  Future<void> close() {
    unawaited(_changes.cancel());
    return super.close();
  }

  Future<void> _readAgain() async {
    final id = state.trip.id;
    final edits = _edits;
    final stored = await _repository.storedTrip(id);
    // The page of a trip that was deleted keeps showing it.
    if (stored == null || isClosed) return;
    if (edits != _edits || id != state.trip.id) return;
    emit(state.copyWith(trip: stored));
  }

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

  /// Returns how it ended, also when the page was left in the meantime.
  /// Returns null when there is nothing to tell.
  Future<TripPlanState?> regenerate() async {
    if (state.isSaving || state.isRegenerating) return null;
    final before = state.trip;
    emit(state.copyWith(isRegenerating: true));
    final result = await _repository.regenerate(before);
    final isSignedOut = result.fold((f) => f.isUnauthorized, (_) => false);
    if (isClosed && isSignedOut) return null;
    final next = result.fold(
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
    );
    if (!isClosed) emit(next);
    return next;
  }

  /// Brings back the plan that the last new version replaced. It also works
  /// after the page was left, because the notice with "Undo" is still there.
  Future<void> undoRegenerate() async {
    if (!state.canUndo || state.isSaving || state.isRegenerating) return;
    final source = state.source;
    if (state.trip.previousPlan == null && source != null) {
      // The date and the bag belong to the journey, not to one version of it.
      final added = state.trip.companion;
      final trip = await _repository.changeCompanion(
        source,
        (companion) =>
            companion.startingOn(added.startDate).withPacking(added.packing),
      );
      await _repository.delete(state.trip);
      if (!isClosed) emit(state.copyWith(trip: trip, source: () => null));
      return;
    }
    final trip = await _repository.undoRegenerate(state.trip);
    if (!isClosed) emit(state.copyWith(trip: trip));
  }

  /// Changes what the traveler added. The page shows it at once. It also works
  /// after the page was left, for a notice with "Undo".
  Future<void> changeCompanion(
    TripCompanion Function(TripCompanion companion) change,
  ) async {
    final trip = state.trip;
    _edits++;
    if (!isClosed) {
      final changed = trip.copyWith(companion: change(trip.companion));
      emit(state.copyWith(trip: changed));
    }
    await _repository.changeCompanion(trip, change);
  }
}
