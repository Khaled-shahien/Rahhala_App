import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

/// The trips kept on this phone for the person who is signed in.
///
/// They are there without a connection, and a plan that was not saved to the
/// account yet is only here.
abstract class TripStore {
  Future<List<Trip>> loadAll();

  Future<Trip?> load(String id);

  /// Adds [trip] or replaces the one with the same id.
  Future<void> save(Trip trip);

  /// Changes the stored trip and returns it, or returns null when it is not
  /// (or no longer) on the phone.
  Future<Trip?> update(String id, Trip Function(Trip stored) change);

  Future<void> delete(String id);

  /// Removes every trip of the person who is signed in.
  Future<void> deleteAll();
}
