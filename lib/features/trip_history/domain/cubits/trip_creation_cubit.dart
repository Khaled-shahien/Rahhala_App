import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';

sealed class TripCreationState extends Equatable {
  const TripCreationState();

  @override
  List<Object?> get props => [];
}

class TripCreationIdle extends TripCreationState {
  const TripCreationIdle();
}

class TripCreationInProgress extends TripCreationState {
  const TripCreationInProgress(this.request);

  final TripRequest request;

  @override
  List<Object?> get props => [request];
}

class TripCreationDone extends TripCreationState {
  const TripCreationDone(this.trip);

  final Trip trip;

  @override
  List<Object?> get props => [trip];
}

class TripCreationFailed extends TripCreationState {
  const TripCreationFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Makes a plan and keeps it on the phone.
///
/// Making a plan can take a minute, so this cubit lives as long as the app:
/// the traveler can leave the waiting screen and finds the plan in "My trips".
class TripCreationCubit extends Cubit<TripCreationState> {
  TripCreationCubit({
    required GeminiRepository plans,
    required TripHistoryRepository trips,
  })  : _plans = plans,
        _trips = trips,
        super(const TripCreationIdle());

  final GeminiRepository _plans;
  final TripHistoryRepository _trips;

  /// Whether the waiting screen is open. It shows the result itself.
  bool isWatched = false;

  /// Grows when an answer that is still on its way must be ignored.
  int _run = 0;

  /// Asks for a plan. A second call while one is being made changes nothing.
  Future<void> create(TripRequest request) async {
    if (state is TripCreationInProgress) return;
    final run = ++_run;
    emit(TripCreationInProgress(request));
    final result = await _plans.getTripPlan(request);
    if (run != _run || isClosed) return;
    await result.fold(
      (failure) async => emit(TripCreationFailed(failure.message)),
      (plan) async {
        final trip = await _trips.keepPlan(plan, request);
        if (run == _run && !isClosed) emit(TripCreationDone(trip));
      },
    );
  }

  /// Marks the result as shown.
  void acknowledge() {
    if (state is! TripCreationInProgress) emit(const TripCreationIdle());
  }

  /// Forgets a plan that is being made, because the session ended.
  void reset() {
    _run++;
    emit(const TripCreationIdle());
  }
}
