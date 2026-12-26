import 'package:dartz/dartz.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';

/// The trips of the person who is signed in: those of the account and those
/// that are only on this phone. A guest has only the latter. All of them can
/// be opened without a connection once they are on the phone.
abstract class TripHistoryRepository {
  /// Fires after a trip on this phone was added, changed or removed.
  Stream<void> get changes;

  /// What is on this phone, newest first.
  Future<List<Trip>> getStoredTrips();

  /// The trip with [id] as it is on this phone now, or null when it is not.
  Future<Trip?> storedTrip(String id);

  /// Reads the trips of the account, puts them on the phone and returns all
  /// trips, newest first.
  Future<Either<Failure, List<Trip>>> refreshTrips();

  /// Loads the days of trips that came only from the list. A trip that cannot
  /// be loaded is left for the next time.
  Future<void> downloadDays();

  /// Returns [trip] with its days, from the phone when they are there.
  Future<Either<Failure, Trip>> loadTrip(Trip trip);

  /// Keeps a new plan on this phone.
  Future<Trip> keepPlan(
    TripPlan plan,
    TripRequest request, {
    TripCompanion companion,
  });

  /// Stores [trip] in the account, once.
  Future<Either<Failure, Trip>> saveToAccount(Trip trip);

  /// Makes another plan for [trip]. A trip of the account stays as it is and
  /// the new plan becomes a trip of its own.
  Future<Either<Failure, Trip>> regenerate(Trip trip);

  /// Brings back the plan that the last new version of [trip] replaced.
  Future<Trip> undoRegenerate(Trip trip);

  /// Changes what the traveler added to [trip], such as the start date.
  Future<Trip> changeCompanion(
    Trip trip,
    TripCompanion Function(TripCompanion companion) change,
  );

  /// Writes [trip] as it is, for example to undo a deletion.
  Future<void> restore(Trip trip);

  /// Removes a trip that is only on this phone.
  Future<void> delete(Trip trip);
}
