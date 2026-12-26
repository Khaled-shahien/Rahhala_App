import 'dart:async';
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
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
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
  final StreamController<void> _changes = StreamController.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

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
    if (owner == null) return Left(_signedOut());
    final before = {
      for (final trip in await getStoredTrips())
        if (trip.serverId != null) trip.serverId!,
    };
    final result = await _fetchList();
    return result.fold(
      (failure) async => Left(failure),
      (list) async {
        if (_owner() != owner) return Left(_signedOut());
        final stored = <String, Trip>{};
        final interrupted = <Trip>[];
        for (final trip in await getStoredTrips()) {
          if (trip.serverId != null) {
            stored[trip.serverId!] = trip;
          } else if (trip.saveInterrupted) {
            interrupted.add(trip);
          }
        }
        for (final server in list.trips) {
          if (_owner() != owner) return Left(_signedOut());
          var mine = stored.remove(server.serverId);
          if (mine == null) {
            // The server may have stored a trip without us hearing about it.
            final match = interrupted.indexWhere((t) => _isSame(server, t));
            if (match >= 0) mine = interrupted.removeAt(match);
          }
          mine == null
              ? await restore(server)
              : await _change(mine.id, (trip) => trip.updatedFrom(server));
        }
        if (list.isComplete) {
          for (final gone in stored.values) {
            if (!before.contains(gone.serverId)) continue;
            if (_owner() != owner) return Left(_signedOut());
            // The plan stays readable. The traveler can delete it.
            gone.hasDays
                ? await _change(
                    gone.id,
                    (trip) => trip.copyWith(serverId: () => null),
                  )
                : await delete(gone);
          }
        }
        final trips = await getStoredTrips();
        final onPhone = {for (final trip in trips) trip.serverId};
        return Right(_newestFirst([
          ...trips,
          // On a full disk the trips are at least on the screen.
          ...list.trips.where((trip) => !onPhone.contains(trip.serverId)),
        ]));
      },
    );
  }

  @override
  Future<void> downloadDays() async {
    final owner = _owner();
    final trips = await getStoredTrips();
    for (final trip
        in trips.where((trip) => !trip.hasDays).take(_maxDownloads)) {
      if (_owner() != owner) return;
      final failure = (await loadTrip(trip)).fold((f) => f, (_) => null);
      if (failure != null &&
          (failure.isConnectivity || failure.isUnauthorized)) {
        return;
      }
    }
  }

  @override
  Future<Either<Failure, Trip>> loadTrip(Trip trip) async {
    final owner = _owner();
    final stored = await storedTrip(trip.id) ?? trip;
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
        if (_owner() != owner) return Right(loaded);
        final changed =
            await _change(stored.id, (trip) => trip.updatedFrom(server));
        if (changed == null) await restore(loaded);
        return Right(changed ?? loaded);
      },
    );
  }

  @override
  Future<Trip> keepPlan(
    TripPlan plan,
    TripRequest request, {
    TripCompanion companion = const TripCompanion(),
  }) async {
    final now = _now();
    final trip = Trip.created(
      id: 'local-${now.microsecondsSinceEpoch}-${_random.nextInt(1 << 20)}',
      plan: plan,
      request: request,
      createdAt: now,
      companion: companion,
    );
    await restore(trip);
    return trip;
  }

  @override
  Future<Either<Failure, Trip>> saveToAccount(Trip trip) async {
    final owner = _owner();
    final current = await storedTrip(trip.id) ?? trip;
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

    // Written before the trip is sent: the app can be closed, or the answer
    // can get lost, after the server has stored it.
    await _change(current.id, (trip) => trip.copyWith(saveInterrupted: true));
    final result = await _plans.saveTripPlan(
      plan: current.plan,
      request: request,
    );
    if (_owner() != owner) return Left(_signedOut());
    return result.fold(
      (failure) async {
        // The list of the account may have brought the trip in the meantime.
        final stored = await storedTrip(current.id);
        if (stored != null && stored.isInAccount) return Right(stored);
        if (_isRefusal(failure)) {
          await _change(
            current.id,
            (trip) => trip.copyWith(saveInterrupted: false),
          );
        }
        return Left(failure);
      },
      (serverId) async => Right(await _markSaved(current, serverId)),
    );
  }

  /// Whether [failure] says that the server did not store the trip. After a
  /// lost connection, an error of the server or an answer that cannot be read
  /// it may have.
  static bool _isRefusal(Failure failure) =>
      switch (failure.type) {
        FailureType.network ||
        FailureType.timeout ||
        FailureType.cancelled ||
        FailureType.parsing ||
        FailureType.unknown =>
          false,
        _ => true,
      } &&
      (failure.statusCode ?? 0) < 500;

  Future<Trip> _markSaved(Trip trip, String serverId) async {
    Trip saved(Trip trip) => trip.copyWith(
          serverId: () => serverId,
          saveInterrupted: false,
          previousPlan: () => null,
        );
    // A newer version of the plan is not what the account has.
    final changed = await _change(
      trip.id,
      (stored) => stored.plan == trip.plan ? saved(stored) : stored,
    );
    // A list that was faster has put the trip on the phone a second time.
    for (final other in await getStoredTrips()) {
      if (other.serverId == serverId && other.id != trip.id) {
        await delete(other);
      }
    }
    // The traveler may have ticked a stop while the answer was on its way.
    return changed != null && changed.isInAccount ? changed : saved(trip);
  }

  /// Looks in the account for [trip], whose last save got no answer.
  Future<Either<Failure, String?>> _findStoredByServer(Trip trip) async {
    final known = {
      for (final stored in await getStoredTrips()) stored.serverId,
    };
    final result = await _fetchList();
    return result.map((list) {
      for (final server in list.trips) {
        if (!known.contains(server.serverId) && _isSame(server, trip)) {
          return server.serverId;
        }
      }
      return null;
    });
  }

  static bool _isSame(Trip server, Trip trip) =>
      server.plan.destination == trip.plan.destination &&
      server.plan.totalEstimatedCost == trip.plan.totalEstimatedCost &&
      server.numberOfDays == trip.numberOfDays;

  @override
  Future<Either<Failure, Trip>> regenerate(Trip trip) async {
    final owner = _owner();
    final request = trip.request;
    if (request == null) {
      return Left(
        ServerFailure(message: AppMessages.current.errorTripRegenerateFailed),
      );
    }
    final wasOnPhone = await storedTrip(trip.id) != null;
    // The endpoint for new versions knows no governorates, so a custom trip
    // is asked for again.
    final result = request.isCustom
        ? await _plans.getTripPlan(request)
        : await _plans.regenerateTripPlan(plan: trip.plan, request: request);
    if (_owner() != owner) return Left(_signedOut());
    return result.fold(
      (failure) async => Left(failure),
      (plan) async {
        // The trip may have been saved to the account in the meantime.
        var isInAccount = trip.isInAccount;
        final changed = await _change(trip.id, (stored) {
          isInAccount = isInAccount || stored.isInAccount;
          return isInAccount ? stored : stored.withNewPlan(plan);
        });
        if (isInAccount) {
          final companion = (await storedTrip(trip.id) ?? trip).companion;
          return Right(
            await keepPlan(
              plan,
              request,
              // The date and the bag stay useful for the new version.
              companion: companion.forNewPlan(),
            ),
          );
        }
        final next = changed ?? trip.withNewPlan(plan);
        // A trip that was deleted in the meantime stays deleted.
        if (changed == null && !wasOnPhone) await restore(next);
        return Right(next);
      },
    );
  }

  @override
  Future<Trip> undoRegenerate(Trip trip) async =>
      await _change(trip.id, (stored) => stored.withPreviousPlan()) ??
      trip.withPreviousPlan();

  @override
  Future<Trip> changeCompanion(
    Trip trip,
    TripCompanion Function(TripCompanion companion) change,
  ) async {
    Trip changed(Trip trip) => trip.copyWith(companion: change(trip.companion));
    return await _change(trip.id, changed) ?? changed(trip);
  }

  @override
  Future<void> restore(Trip trip) async {
    try {
      await _store.save(trip);
      _changes.add(null);
    } on Object catch (error, stackTrace) {
      // The trip is still on the screen. A full disk must not take it away.
      _report('restore', error, stackTrace);
    }
  }

  @override
  Future<void> delete(Trip trip) async {
    try {
      await _store.delete(trip.id);
      _changes.add(null);
    } on Object catch (error, stackTrace) {
      _report('delete', error, stackTrace);
    }
  }

  /// Changes the stored trip, which can be newer than the one a request was
  /// started with. Returns null when it is not on the phone.
  Future<Trip?> _change(String id, Trip Function(Trip stored) change) async {
    try {
      var isDifferent = false;
      final changed = await _store.update(id, (stored) {
        final next = change(stored);
        isDifferent = next != stored;
        return next;
      });
      if (isDifferent) _changes.add(null);
      return changed;
    } on Object catch (error, stackTrace) {
      _report('change', error, stackTrace);
      return null;
    }
  }

  @override
  Future<Trip?> storedTrip(String id) async {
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
          // Only a list with its length says which trips are gone.
          isComplete: json['trips'] is List &&
              json['totalTrips'] != null &&
              trips.length >= readInt(json['totalTrips']),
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
