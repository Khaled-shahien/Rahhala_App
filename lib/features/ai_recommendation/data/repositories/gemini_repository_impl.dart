import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:rahhala_app/core/crash/app_error_reporter.dart';
import 'package:rahhala_app/core/errors/error_model.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/network/api_consumer.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/ask_gemini_request.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

class GeminiRepositoryImpl implements GeminiRepository {
  GeminiRepositoryImpl({required this.apiConsumer});

  final ApiConsumer apiConsumer;

  @override
  Future<Either<Failure, TripPlan>> getTripPlan(TripRequest request) {
    return _post(
      request.isCustom ? EndPoints.generateSpecificPlan : EndPoints.askGemini,
      data: request.isCustom
          ? request.toJson()
          : AskGeminiRequest(
              country: request.place,
              numberOfDays: request.numberOfDays,
              budget: request.budget,
              interestTypes: request.interests,
              season: request.season,
            ).toJson(),
      read: _readPlan,
      fallbackMessage: AppMessages.current.errorTripNotCreated,
    );
  }

  @override
  Future<Either<Failure, String>> saveTripPlan({
    required TripPlan plan,
    required TripRequest request,
  }) {
    return _post(
      EndPoints.saveTrip,
      data: _planBody(plan, request),
      read: (json) => readOptionalString(json['tripId']),
      fallbackMessage: AppMessages.current.errorTripSaveFailed,
    );
  }

  @override
  Future<Either<Failure, TripPlan>> regenerateTripPlan({
    required TripPlan plan,
    required TripRequest request,
  }) {
    return _post(
      EndPoints.regenerateTrip,
      data: _planBody(plan, request),
      read: _readPlan,
      fallbackMessage: AppMessages.current.errorTripRegenerateFailed,
    );
  }

  Map<String, dynamic> _planBody(TripPlan plan, TripRequest request) => {
        'success': true,
        'tripData': {...plan.toJson(), 'tripId': unsavedTripId},
        'geminiRequest': request.toJson(),
      };

  /// A plan without days has nothing to show, so it counts as no plan.
  TripPlan? _readPlan(Map<String, dynamic> json) {
    final plan = TripPlan.fromJson(readMap(json['tripData']));
    return plan.days.isEmpty ? null : plan;
  }

  /// Sends [data] and reads the answer with [read], which returns null when
  /// the answer holds nothing usable.
  Future<Either<Failure, T>> _post<T>(
    String endPoint, {
    required Map<String, dynamic> data,
    required T? Function(Map<String, dynamic> json) read,
    required String fallbackMessage,
  }) async {
    try {
      final response = await apiConsumer.post(endPoint, data: data);
      final json =
          readMap(response is String ? jsonDecode(response) : response);
      final succeeded = readBool(json['success']);
      final result = succeeded ? read(json) : null;
      if (result != null) return Right(result);
      return Left(ServerFailure(
        message: succeeded
            ? fallbackMessage
            : ErrorModel.extractServerMessage(json) ?? fallbackMessage,
        // An empty answer is no refusal: the server may have done the work.
        type: succeeded || json.isEmpty
            ? FailureType.parsing
            : FailureType.server,
      ));
    } catch (error, stackTrace) {
      final failure = failureFromError(error);
      if (failure.type == FailureType.parsing ||
          failure.type == FailureType.unknown) {
        AppErrorReporter.record(
          'GeminiRepository: $endPoint failed',
          error: error,
          stackTrace: stackTrace,
        );
        return Left(ServerFailure(
          message: fallbackMessage,
          type: failure.type,
        ));
      }
      return Left(failure);
    }
  }
}
