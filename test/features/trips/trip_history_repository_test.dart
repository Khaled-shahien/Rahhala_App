import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository_impl.dart';
import 'package:rahhala_app/features/trip_history/data/repositories/trip_history_repository_impl.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

import 'trip_fakes.dart';

void main() {
  late FakeApi api;
  late MemoryTripStore store;
  late TripHistoryRepositoryImpl repository;
  String? owner;

  setUp(() {
    owner = 'mona@example.com';
    api = FakeApi((_, __, ___) => throw const SocketException('offline'));
    store = MemoryTripStore();
    repository = TripHistoryRepositoryImpl(
      api: api,
      plans: GeminiRepositoryImpl(apiConsumer: api),
      store: store,
      owner: () => owner,
      now: () => DateTime(2026, 12, 26, 12),
    );
  });

  void serveTrips(List<Map<String, dynamic>> trips, {int? total}) {
    api.onCall = (method, path, _) {
      if (path == EndPoints.myTrips) {
        return {
          'success': true,
          'totalTrips': total ?? trips.length,
          'trips': trips,
        };
      }
      final id = path.split('/').last;
      return {'success': true, 'trip': serverTrip(id, withDays: true)};
    };
  }

  test('a new plan is on the phone before anyone presses save', () async {
    final trip = await repository.keepPlan(samplePlan, sampleRequest);

    expect(trip.isInAccount, isFalse);
    expect(await repository.getStoredTrips(), [trip]);
  });

  test('a full disk does not take the new plan away', () async {
    store.isBroken = true;
    final trip = await repository.keepPlan(samplePlan, sampleRequest);
    expect(trip.plan, samplePlan);
    expect(await repository.getStoredTrips(), isEmpty);
  });

  group('refreshTrips', () {
    test('puts the trips of the account on the phone, newest first', () async {
      serveTrips([
        serverTrip('old', createdAt: '2026-10-01T10:00:00'),
        serverTrip('new', createdAt: '2026-12-20T10:00:00'),
      ]);
      final draft = await repository.keepPlan(samplePlan, sampleRequest);

      final trips = (await repository.refreshTrips()).getOrElse(() => []);
      expect(trips.map((trip) => trip.id), [draft.id, 'new', 'old']);
      expect(trips.map((trip) => trip.isInAccount), [false, true, true]);
    });

    test('keeps the trips on the phone when there is no connection', () async {
      serveTrips([serverTrip('one')]);
      await repository.refreshTrips();
      api.onCall = (_, __, ___) => throw const SocketException('offline');

      final result = await repository.refreshTrips();
      expect(
        result.fold((failure) => failure.type, (_) => null),
        FailureType.network,
      );
      expect((await repository.getStoredTrips()).single.id, 'one');
    });

    test('does not lose days that were already loaded', () async {
      serveTrips([serverTrip('one')]);
      await repository.refreshTrips();
      await repository.downloadDays();
      await repository.refreshTrips();
      expect((await repository.getStoredTrips()).single.hasDays, isTrue);
    });

    test('a trip that left the account stays readable on the phone', () async {
      serveTrips([serverTrip('one'), serverTrip('two')]);
      await repository.refreshTrips();
      await repository.loadTrip(store.trips['one']!);

      serveTrips([]);
      final trips = (await repository.refreshTrips()).getOrElse(() => []);
      // Only "one" has something to read.
      expect(trips.single.id, 'one');
      expect(trips.single.isInAccount, isFalse);
    });

    test('a list that is cut short removes nothing', () async {
      serveTrips([serverTrip('one'), serverTrip('two')]);
      await repository.refreshTrips();
      serveTrips([serverTrip('one')], total: 2);
      final trips = (await repository.refreshTrips()).getOrElse(() => []);
      expect(trips, hasLength(2));
      expect(trips.every((trip) => trip.isInAccount), isTrue);
    });

    test('a trip saved while the list is on its way stays saved', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      final list = Completer<Object?>();
      api.onCall = (_, path, __) => path == EndPoints.myTrips
          ? list.future
          : {'success': true, 'tripId': 'server-1'};

      final refresh = repository.refreshTrips();
      await Future<void>.delayed(Duration.zero);
      await repository.saveToAccount(draft);
      list.complete(
        {'success': true, 'totalTrips': 0, 'trips': <Object>[]},
      );
      await refresh;
      expect((await repository.getStoredTrips()).single.serverId, 'server-1');
    });

    test('an answer after a sign-out is not stored for the next person',
        () async {
      final list = Completer<Object?>();
      api.onCall = (_, __, ___) => list.future;
      final refresh = repository.refreshTrips();
      await Future<void>.delayed(Duration.zero);
      owner = 'omar@example.com';
      list.complete({
        'success': true,
        'totalTrips': 1,
        'trips': [serverTrip('one')],
      });
      expect((await refresh).isLeft(), isTrue);
      expect(store.trips, isEmpty);
    });
  });

  group('loadTrip', () {
    test('opens a trip without a connection once it was loaded', () async {
      serveTrips([serverTrip('one')]);
      await repository.refreshTrips();
      final summary = store.trips['one']!;
      expect(summary.hasDays, isFalse);
      await repository.loadTrip(summary);

      api.onCall = (_, __, ___) => throw const SocketException('offline');
      final trip = await repository.loadTrip(summary);
      expect(trip.getOrElse(() => summary).plan.days, samplePlan.days);
      expect(trip.getOrElse(() => summary).request!.season, 'winter');
    });

    test('an answer without days is an error, not an empty plan', () async {
      serveTrips([serverTrip('one')]);
      await repository.refreshTrips();
      api.onCall =
          (_, __, ___) => {'success': true, 'trip': <String, Object>{}};
      final result = await repository.loadTrip(store.trips['one']!);
      expect(result.isLeft(), isTrue);
      expect(store.trips['one'], isNotNull);
    });
  });

  group('saveToAccount', () {
    test('stores a trip once, however often it is asked', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      api.onCall = (_, __, ___) => {'success': true, 'tripId': 'server-1'};

      final first = await repository.saveToAccount(draft);
      final second = await repository.saveToAccount(draft);

      expect(first.getOrElse(() => draft).serverId, 'server-1');
      expect(second.getOrElse(() => draft).serverId, 'server-1');
      expect(api.count('POST', EndPoints.saveTrip), 1);
      expect(store.trips, hasLength(1));
    });

    test('looks in the account after a save that got no answer', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      api.onCall = (_, __, ___) => throw TimeoutException('slow');
      expect((await repository.saveToAccount(draft)).isLeft(), isTrue);

      // The server had stored it after all.
      serveTrips([serverTrip('other', cost: '1 EGP'), serverTrip('server-1')]);
      final result = await repository.saveToAccount(draft);
      expect(result.getOrElse(() => draft).serverId, 'server-1');
      expect(api.count('POST', EndPoints.saveTrip), 1);
    });

    test('saves again when the account does not have it', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      api.onCall = (_, __, ___) => throw TimeoutException('slow');
      await repository.saveToAccount(draft);

      api.onCall = (method, path, _) => path == EndPoints.saveTrip
          ? {'success': true, 'tripId': 'server-2'}
          : {'success': true, 'totalTrips': 0, 'trips': <Object>[]};
      final result = await repository.saveToAccount(draft);
      expect(result.getOrElse(() => draft).serverId, 'server-2');
      expect(store.trips.values.single.saveInterrupted, isFalse);
    });

    test('a saved draft and the trip of the account are one trip', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      api.onCall = (_, __, ___) => {'success': true, 'tripId': 'server-1'};
      await repository.saveToAccount(draft);

      serveTrips([serverTrip('server-1')]);
      final trips = (await repository.refreshTrips()).getOrElse(() => []);
      expect(trips.single.id, draft.id);
      expect(trips.single.hasDays, isTrue);
    });
  });

  group('regenerate', () {
    setUp(() {
      api.onCall = (_, __, ___) => {
            'success': true,
            'tripData': {...samplePlan.toJson(), 'destination': 'Aswan'},
          };
    });

    test('replaces the plan of a draft', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      final result = await repository.regenerate(draft);
      expect(store.trips.values.single.id, draft.id);
      expect(store.trips.values.single.plan.destination, 'Aswan');
      expect(result.isRight(), isTrue);
      expect(api.calls.single.$2, EndPoints.regenerateTrip);
    });

    test('leaves a trip of the account as it is', () async {
      final saved = Trip.fromServer(serverTrip('one', withDays: true));
      await repository.restore(saved);
      final result = await repository.regenerate(saved);
      final next = result.getOrElse(() => saved);
      expect(next.id, isNot('one'));
      expect(next.isInAccount, isFalse);
      expect(store.trips['one'], saved);
    });

    test('asks for a custom trip again', () async {
      final custom = await repository.keepPlan(samplePlan, customRequest);
      await repository.regenerate(custom);
      expect(api.calls.single.$2, EndPoints.generateSpecificPlan);
    });
  });
}
