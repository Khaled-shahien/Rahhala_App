import 'package:equatable/equatable.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

class TripHistoryState extends Equatable {
  const TripHistoryState({
    this.trips = const [],
    this.isLoading = true,
    this.error,
    this.requiresLogin = false,
  });

  /// Newest first. With [error] these are the trips on this phone.
  final List<Trip> trips;
  final bool isLoading;

  /// Why the account could not be read.
  final String? error;
  final bool requiresLogin;

  @override
  List<Object?> get props => [trips, isLoading, error, requiresLogin];
}
