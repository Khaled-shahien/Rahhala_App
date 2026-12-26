import 'dart:convert';
import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:rahhala_app/core/crash/app_error_reporter.dart';
import 'package:rahhala_app/core/errors/error_model.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/network/api_consumer.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_store.dart';

class TripHistoryRepositoryImpl implements TripHistoryRepository {
  TripHistoryRepositoryImpl({
    required ApiConsumer api,
    required GeminiRepository plans,
    required TripStore store,
    required String? Function() owner,
    DateTime Function() now = DateTime.now,
  })  : _api = api,
        _plans = plans,
        _store = store,
        _owner = owner,
        _now = now;

  /// Most trips whose days are loaded in one go.
  static const int _maxDownloads = 20;

  final ApiConsumer _api;
  final GeminiRepository _plans;
  final TripStore _store;

  /// The account that is signed in. An answer that arrives after a sign-out
  /// must not end up among the trips of the next person.
  final String? Function() _owner;
  final DateTime Function() _now;
  final Random _random = Random();

  @override
  Future<List<Trip>> getStoredTrips() async {
    try {
      return _newestFirst(await _store.loadAll());
    } on Object catch (error, stackTrace) {
      _report('getStoredTrips', error, stackTrace);
      return const [];
    }
  }

  @override
  Future<Either<Failure, List<Trip>>> refreshTrips() async {
    // A trip that is saved while the list is on its way is missing in it.
    // Only trips that were in the account before count as gone.
    final owner = _owner();
    final before = {
      for (final trip in await getStoredTrips())
        if (trip.serverId != null) trip.serverId!,
    };
    final result = await _fetchList();
    return result.fold(
      (failure) async => Left(failure),
      (list) async {
        if (_owner() != owner) return Left(_signedOut());
        final stored = {
          for (final trip in await getStoredTrips())
            if (trip.serverId != null) trip.serverId!: trip,
        };
        for (final server in list.trips) {
          final mine = stored.remove(server.serverId);
          final trip = mine?.updatedFrom(server) ?? server;
          if (trip != mine) await restore(trip);
        }
        if (list.isComplete) {
          for (final gone in stored.values) {
            if (!before.contains(gone.serverId)) continue;
            // The plan stays readable. The traveler can delete it.
            gone.hasDays
                ? await restore(gone.copyWith(serverId: () => null))
                : await delete(gone);
          }
        }
        return Right(await getStoredTrips());
      },
    );
  }

  @override
  Future<void> downloadDays() async {
    final trips = await getStoredTrips();
    for (final trip
        in trips.where((trip) => !trip.hasDays).take(_maxDownloads)) {
      if ((await loadTrip(trip)).isLeft()) return;
    }
  }

  @override
  Future<Either<Failure, Trip>> loadTrip(Trip trip) async {
    final owner = _owner();
    final stored = await _tryLoad(trip.id) ?? trip;
    final serverId = stored.serverId;
    if (stored.hasDays || serverId == null) return Right(stored);
    final result = await _request(
      call: () => _api.get(EndPoints.myTripById(serverId)),
      read: (json) {
        final server = Trip.fromServer({
          ...readMap(json['trip'] ?? json['tripData']),
          'tripId': serverId,
        });
        if (!server.hasDays) throw const FormatException('Trip without days');
        return server;
      },
      fallbackMessage: AppMessages.current.errorTripDetailsLoadFailed,
      operation: 'loadTrip',
    );
    return result.fold(
      (failure) async => Left(failure),
      (server) async {
        final loaded = stored.updatedFrom(server);
        if (_owner() == owner) await restore(loaded);
        return Right(loaded);
      },
    );
  }

  @override
  Future<Trip> keepPlan(TripPlan plan, TripRequest request) async {
    final now = _now();
    final trip = Trip.created(
      id: 'local-${now.microsecondsSinceEpoch}-${_random.nextInt(1 << 20)}',
      plan: plan,
      request: request,
      createdAt: now,
    );
    await restore(trip);
    return trip;
  }

  @override
  Future<Either<Failure, Trip>> saveToAccount(Trip trip) async {
    final owner = _owner();
    final current = await _tryLoad(trip.id) ?? trip;
    final request = current.request;
    if (current.isInAccount) return Right(current);
    if (request == null) {
      return Left(
        ServerFailure(message: AppMessages.current.errorTripSaveFailed),
      );
    }

    if (current.saveInterrupted) {
      final found = await _findStoredByServer(current);
      final failure = found.fold((failure) => failure, (_) => null);
      if (failure != null) return Left(failure);
      final serverId = found.getOrElse(() => null);
      if (_owner() != owner) return Left(_signedOut());
      if (serverId != null) return Right(await _markSaved(current, serverId));
    }

    final result = await _plans.saveTripPlan(
      plan: current.plan,
      request: request,
    );
    if (_owner() != owner) return Left(_signedOut());
    return result.fold(
      (failure) async {
        if (failure.isConnectivity) {
          await restore(current.copyWith(saveInterrupted: true));
        }
        return Left(failure);
      },
      (serverId) async => Right(await _markSaved(current, serverId)),
    );
  }

  Future<Trip> _markSaved(Trip trip, String serverId) async {
    final saved = trip.copyWith(
      serverId: () => serverId,
      saveInterrupted: false,
    );
    await restore(saved);
    return saved;
  }

  /// Looks in the account for [trip], whose last save got no answer.
  Future<Either<Failure, String?>> _findStoredByServer(Trip trip) async {
    final known = {
      for (final stored in await getStoredTrips()) stored.serverId,
    };
    final result = await _fetchList();
    return result.map((list) {
      for (final server in list.trips) {
        if (!known.contains(server.serverId) &&
            server.plan.destination == trip.plan.destination &&
            server.plan.totalEstimatedCost == trip.plan.totalEstimatedCost &&
            server.numberOfDays == trip.numberOfDays) {
          return server.serverId;
        }
      }
      return null;
    });
  }

  @override
  Future<Either<Failure, Trip>> regenerate(Trip trip) async {
    final owner = _owner();
    final request = trip.request;
    if (request == null) {
      return Left(
        ServerFailure(message: AppMessages.current.errorTripRegenerateFailed),
      );
    }
    // The endpoint for new versions knows no governorates, so a custom trip
    // is asked for again.
    final result = request.isCustom
        ? await _plans.getTripPlan(request)
        : await _plans.regenerateTripPlan(plan: trip.plan, request: request);
    if (_owner() != owner) return Left(_signedOut());
    return result.fold(
      (failure) async => Left(failure),
      (plan) async {
        if (trip.isInAccount) return Right(await keepPlan(plan, request));
        final changed = trip.copyWith(
          plan: plan,
          numberOfDays: plan.days.length,
          saveInterrupted: false,
        );
        await restore(changed);
        return Right(changed);
      },
    );
  }

  @override
  Future<void> restore(Trip trip) async {
    try {
      await _store.save(trip);
    } on Object catch (error, stackTrace) {
      // The trip is still on the screen. A full disk must not take it away.
      _report('restore', error, stackTrace);
    }
  }

  @override
  Future<void> delete(Trip trip) async {
    try {
      await _store.delete(trip.id);
    } on Object catch (error, stackTrace) {
      _report('delete', error, stackTrace);
    }
  }

  Future<Trip?> _tryLoad(String id) async {
    try {
      return await _store.load(id);
    } on Object catch (error, stackTrace) {
      _report('load', error, stackTrace);
      return null;
    }
  }

  Future<Either<Failure, ({List<Trip> trips, bool isComplete})>> _fetchList() {
    return _request(
      call: () => _api.get(EndPoints.myTrips),
      read: (json) {
        final trips = readMapList(json['trips'])
            .map(Trip.fromServer)
            .where((trip) => trip.id.isNotEmpty)
            .toList();
        return (
          trips: trips,
          isComplete: trips.length >= readInt(json['totalTrips']),
        );
      },
      fallbackMessage: AppMessages.current.errorTripsLoadFailed,
      operation: 'refreshTrips',
    );
  }

  /// Runs [call], checks the backend's `success` flag and reads the body.
  /// Every error becomes a typed [Failure] with a message for the traveler.
  Future<Either<Failure, T>> _request<T>({
    required Future<dynamic> Function() call,
    required T Function(Map<String, dynamic> json) read,
    required String fallbackMessage,
    required String operation,
  }) async {
    try {
      final response = await call();
      final json =
          readMap(response is String ? jsonDecode(response) : response);
      if (!readBool(json['success'])) {
        return Left(ServerFailure(
          message: ErrorModel.extractServerMessage(json) ?? fallbackMessage,
        ));
      }
      return Right(read(json));
    } catch (error, stackTrace) {
      final failure = failureFromError(error);
      if (failure.type == FailureType.parsing ||
          failure.type == FailureType.unknown) {
        _report(operation, error, stackTrace);
        return Left(
          ServerFailure(message: fallbackMessage, type: failure.type),
        );
      }
      return Left(failure);
    }
  }

  Failure _signedOut() => ServerFailure(
        message: AppMessages.current.errorSessionExpired,
        type: FailureType.unauthorized,
      );

  void _report(String operation, Object error, StackTrace stackTrace) =>
      AppErrorReporter.record(
        'TripHistoryRepository.$operation failed',
        error: error,
        stackTrace: stackTrace,
      );

  static List<Trip> _newestFirst(List<Trip> trips) => [...trips]..sort((a, b) {
      final byDate = b.createdAt.compareTo(a.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
}
