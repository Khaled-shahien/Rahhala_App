import 'package:dartz/dartz.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

/// The endpoints that make, change and store trip plans.
///
/// None of them is repeated automatically: they are not idempotent, so a
/// second call could make or store a second plan (DECISIONS D-12).
abstract class GeminiRepository {
  /// Makes a plan. A custom [request] goes to the endpoint for governorates.
  Future<Either<Failure, TripPlan>> getTripPlan(TripRequest request);

  /// Stores [plan] in the account and returns the id of the new trip.
  Future<Either<Failure, String>> saveTripPlan({
    required TripPlan plan,
    required TripRequest request,
  });

  /// Makes another plan for the same [request] that differs from [plan].
  Future<Either<Failure, TripPlan>> regenerateTripPlan({
    required TripPlan plan,
    required TripRequest request,
  });
}
