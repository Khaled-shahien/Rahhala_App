import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_state.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';

/// The list of trips. It shows what is on the phone at once and then adds
/// what the account holds.
class TripHistoryCubit extends Cubit<TripHistoryState> {
  TripHistoryCubit({required TripHistoryRepository repository})
      : _repository = repository,
        super(const TripHistoryState());

  final TripHistoryRepository _repository;
  bool _refreshing = false;

  Future<void> loadTrips() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final stored = await _repository.getStoredTrips();
      if (isClosed) return;
      emit(TripHistoryState(trips: stored));

      final result = await _repository.refreshTrips();
      if (isClosed) return;
      emit(result.fold(
        (failure) => TripHistoryState(
          trips: stored,
          isLoading: false,
          error: failure.message,
          requiresLogin: failure.type == FailureType.unauthorized,
        ),
        (trips) => TripHistoryState(trips: trips, isLoading: false),
      ));
      if (result.isRight()) await _repository.downloadDays();
    } finally {
      _refreshing = false;
    }
  }

  /// Reads the phone again after a trip was opened, saved or changed.
  Future<void> reloadStored() async {
    final stored = await _repository.getStoredTrips();
    if (isClosed) return;
    emit(TripHistoryState(
      trips: stored,
      isLoading: state.isLoading,
      error: state.error,
      requiresLogin: state.requiresLogin,
    ));
  }

  /// Removes a trip that is only on this phone.
  Future<void> delete(Trip trip) async {
    await _repository.delete(trip);
    await reloadStored();
  }

  /// Brings back a trip that was just deleted.
  Future<void> undoDelete(Trip trip) async {
    await _repository.restore(trip);
    await reloadStored();
  }
}
