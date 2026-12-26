import 'dart:async';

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
        super(const TripHistoryState()) {
    // Plans also change while this list is on the screen: one that was just
    // made, or an "Undo" of the page that was open before.
    _changes = repository.changes.listen((_) => unawaited(reloadStored()));
  }

  final TripHistoryRepository _repository;
  late final StreamSubscription<void> _changes;
  bool _isLoading = false;

  /// Reads of the phone run one after the other, so that an older one never
  /// comes last.
  Future<void> _lastRead = Future.value();
  bool _isReloadWaiting = false;

  @override
  Future<void> close() {
    unawaited(_changes.cancel());
    return super.close();
  }

  Future<void> loadTrips() async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      await reloadStored();
      final result = await _repository.refreshTrips();
      // The phone is read again: a trip can change while the account is asked.
      await _read((onPhone) => result.fold(
            (failure) => TripHistoryState(
              trips: onPhone,
              isLoading: false,
              error: failure.message,
              requiresLogin: failure.type == FailureType.unauthorized,
            ),
            (trips) => TripHistoryState(
              trips: _withMissing(onPhone, trips),
              isLoading: false,
            ),
          ));
      if (!isClosed && result.isRight()) await _repository.downloadDays();
    } finally {
      _isLoading = false;
    }
  }

  /// Adds the trips of the account that a full phone could not keep.
  static List<Trip> _withMissing(List<Trip> onPhone, List<Trip> all) {
    final known = {for (final trip in onPhone) trip.serverId};
    return [
      ...onPhone,
      ...all.where((trip) => trip.isInAccount && known.add(trip.serverId)),
    ];
  }

  /// Reads the phone again after a trip was opened, saved or changed.
  Future<void> reloadStored() {
    if (_isReloadWaiting) return _lastRead;
    _isReloadWaiting = true;
    return _read((onPhone) => TripHistoryState(
          trips: onPhone,
          isLoading: state.isLoading,
          error: state.error,
          requiresLogin: state.requiresLogin,
        ));
  }

  Future<void> _read(TripHistoryState Function(List<Trip> onPhone) next) =>
      _lastRead = _lastRead.then((_) async {
        _isReloadWaiting = false;
        final onPhone = await _repository.getStoredTrips();
        if (!isClosed) emit(next(onPhone));
      });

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
