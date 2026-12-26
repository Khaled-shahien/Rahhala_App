import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/errors/error_model.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository_impl.dart';
import 'package:rahhala_app/features/trip_history/data/repositories/trip_history_repository_impl.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';

import 'trip_fakes.dart';

ServerException _status(int code) => ServerException(
      errorModel: ErrorModel(
        message: 'Error $code',
        statusCode: code,
        type: failureTypeForStatus(code),
      ),
    );

void main() {
  late FakeApi api;
  late MemoryTripStore store;
  late TripHistoryRepositoryImpl repository;
  String? owner;

  TripHistoryRepositoryImpl create() => TripHistoryRepositoryImpl(
        api: api,
        plans: GeminiRepositoryImpl(apiConsumer: api),
        store: store,
        owner: () => owner,
        now: () => DateTime(2026, 12, 26, 12),
      );

  setUp(() {
    owner = 'mona@example.com';
    api = FakeApi((_, __, ___) => throw const SocketException('offline'));
    store = MemoryTripStore();
    repository = create();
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

    test('finds the trip of a save that got no answer', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      api.onCall = (_, __, ___) => throw TimeoutException('slow');
      await repository.saveToAccount(draft);

      // The server had stored it after all.
      serveTrips([serverTrip('server-1')]);
      final trips = (await repository.refreshTrips()).getOrElse(() => []);
      expect(trips.single.id, draft.id);
      expect(trips.single.serverId, 'server-1');

      final again = await repository.saveToAccount(draft);
      expect(again.getOrElse(() => draft).serverId, 'server-1');
      expect(api.count('POST', EndPoints.saveTrip), 1);
    });

    test('finds the trip of a save during which the app was closed', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      api.onCall = (_, __, ___) => Completer<Object?>().future;
      unawaited(repository.saveToAccount(draft));
      await Future<void>.delayed(Duration.zero);

      serveTrips([serverTrip('server-1')]);
      final trips = (await create().refreshTrips()).getOrElse(() => []);
      expect(trips.single.serverId, 'server-1');
      expect(trips.single.hasDays, isTrue);
    });

    test('shows the account although nothing can be written', () async {
      serveTrips([serverTrip('one')]);
      store.isBroken = true;
      final trips = (await repository.refreshTrips()).getOrElse(() => []);
      expect(trips.single.serverId, 'one');
    });

    for (final (name, answer) in [
      ('no list', {'success': true}),
      ('no total', {'success': true, 'trips': <Object>[]}),
      ('null', {'success': true, 'totalTrips': 0, 'trips': null}),
    ]) {
      test('an answer with $name detaches nothing', () async {
        serveTrips([serverTrip('one'), serverTrip('two')]);
        await repository.refreshTrips();
        await repository.loadTrip(store.trips['one']!);
        api.onCall = (_, __, ___) => answer;
        await repository.refreshTrips();
        expect(store.trips, hasLength(2));
        expect(store.trips.values.every((trip) => trip.isInAccount), isTrue);
      });
    }

    test('one trip that cannot be loaded does not stop the others', () async {
      serveTrips([
        serverTrip('broken', createdAt: '2026-12-20T10:00:00'),
        serverTrip('fine', createdAt: '2026-10-01T10:00:00'),
      ]);
      await repository.refreshTrips();
      api.onCall = (_, path, __) => path.endsWith('broken')
          ? {'success': true}
          : {'success': true, 'trip': serverTrip('fine', withDays: true)};
      await repository.downloadDays();
      expect(store.trips['fine']!.hasDays, isTrue);
      expect(store.trips['broken']!.hasDays, isFalse);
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

  test('nothing more is written once somebody else signed in', () async {
    serveTrips([serverTrip('one'), serverTrip('two')]);
    store.onSaved = () => owner = 'omar@example.com';
    expect((await repository.refreshTrips()).isLeft(), isTrue);
    expect(store.trips.keys, ['one']);
  });

  test('the days of the next trip are not asked for another account', () async {
    serveTrips([serverTrip('one'), serverTrip('two')]);
    await repository.refreshTrips();
    api.calls.clear();
    final answer = api.onCall;
    api.onCall = (method, path, data) {
      owner = 'omar@example.com';
      return answer(method, path, data);
    };
    await repository.downloadDays();
    expect(api.calls, hasLength(1));
    expect(store.trips.values.any((trip) => trip.hasDays), isFalse);
  });

  test('tells about a change only when there is one', () async {
    serveTrips([serverTrip('one')]);
    var changes = 0;
    final sub = repository.changes.listen((_) => changes++);
    addTearDown(sub.cancel);
    await repository.refreshTrips();
    await repository.refreshTrips();
    await pumpEventQueue();
    expect(changes, 1);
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

    test('returns what was ticked while it was sent', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      final answer = Completer<Object?>();
      api.onCall = (_, __, ___) => answer.future;
      final saving = repository.saveToAccount(draft);
      await pumpEventQueue();
      await repository.changeCompanion(
        draft,
        (companion) => companion.withStop(0, 0, isVisited: true),
      );
      answer.complete({'success': true, 'tripId': 'server-1'});
      final saved = (await saving).getOrElse(() => draft);
      expect(saved.serverId, 'server-1');
      expect(saved.companion.isVisited(0, 0), isTrue);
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

    test('a clear refusal leaves nothing to look for', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      api.onCall = (_, __, ___) => {'success': false, 'message': 'Too many'};
      await repository.saveToAccount(draft);
      expect(store.trips.values.single.saveInterrupted, isFalse);
    });

    for (final (name, answer) in <(String, Object? Function())>[
      ('a bad gateway', () => throw _status(502)),
      ('no id', () => {'success': true}),
      ('text', () => '<html>'),
    ]) {
      test('looks first after an answer with $name', () async {
        final draft = await repository.keepPlan(samplePlan, sampleRequest);
        api.onCall = (_, __, ___) => answer();
        expect((await repository.saveToAccount(draft)).isLeft(), isTrue);
        serveTrips([serverTrip('server-1')]);
        await repository.saveToAccount(draft);
        expect(api.count('POST', EndPoints.saveTrip), 1);
        expect(store.trips.values.single.serverId, 'server-1');
      });
    }

    test('a list that arrives before the answer adds no second trip', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      final answer = Completer<Object?>();
      api.onCall = (_, path, __) => path == EndPoints.saveTrip
          ? answer.future
          : {
              'success': true,
              'totalTrips': 1,
              // The server writes the cost in its own way.
              'trips': [serverTrip('server-1', cost: '900.00 EGP')],
            };
      final saving = repository.saveToAccount(draft);
      await Future<void>.delayed(Duration.zero);
      await repository.refreshTrips();
      answer.complete({'success': true, 'tripId': 'server-1'});
      await saving;
      expect(store.trips.values.single.id, draft.id);
      expect(store.trips.values.single.serverId, 'server-1');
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

    test('keeps the plan before it, also for the next start', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      await repository.regenerate(draft);

      final stored = (await create().getStoredTrips()).single;
      expect(stored.previousPlan, samplePlan);
      final undone = await create().undoRegenerate(stored);
      expect(undone.plan, samplePlan);
      expect(undone.previousPlan, isNull);
      expect(store.trips.values.single.plan, samplePlan);
    });

    test('a trip that was saved in the meantime keeps its plan', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      final answer = Completer<Object?>();
      api.onCall = (_, path, __) => path == EndPoints.saveTrip
          ? {'success': true, 'tripId': 'server-1'}
          : answer.future;
      final regenerating = repository.regenerate(draft);
      await Future<void>.delayed(Duration.zero);
      await repository.saveToAccount(draft);
      answer.complete({
        'success': true,
        'tripData': {...samplePlan.toJson(), 'destination': 'Aswan'},
      });
      final next = (await regenerating).getOrElse(() => draft);

      expect(store.trips, hasLength(2));
      expect(store.trips[draft.id]!.serverId, 'server-1');
      expect(store.trips[draft.id]!.plan, samplePlan);
      expect(next.id, isNot(draft.id));
      expect(next.plan.destination, 'Aswan');
    });

    test('a trip that was deleted in the meantime stays deleted', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      final regenerating = repository.regenerate(draft);
      await repository.delete(draft);
      await regenerating;
      expect(store.trips, isEmpty);
    });

    test('a save that ends after a new version does not claim it', () async {
      final draft = await repository.keepPlan(samplePlan, sampleRequest);
      final answer = Completer<Object?>();
      final version = api.onCall;
      api.onCall = (method, path, data) => path == EndPoints.saveTrip
          ? answer.future
          : version(method, path, data);
      final saving = repository.saveToAccount(draft);
      await Future<void>.delayed(Duration.zero);
      await repository.regenerate(draft);
      answer.complete({'success': true, 'tripId': 'server-1'});
      await saving;
      final stored = store.trips.values.single;
      expect(stored.plan.destination, 'Aswan');
      expect(stored.isInAccount, isFalse);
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

  group('what the traveler adds', () {
    test('is kept on the phone, also for a trip of the account', () async {
      serveTrips([serverTrip('one')]);
      await repository.refreshTrips();
      final trip = store.trips['one']!;
      await repository.changeCompanion(
        trip,
        (companion) => companion.startingOn(DateTime(2027, 1, 5)),
      );
      // The list of the account knows nothing about it.
      await repository.refreshTrips();
      expect(
        (await create().getStoredTrips()).single.companion.startDate,
        DateTime(2027, 1, 5),
      );
    });

    test('starts from what is stored and not from an old copy', () async {
      final trip = await repository.keepPlan(samplePlan, sampleRequest);
      await repository.changeCompanion(
        trip,
        (companion) => companion.withStop(0, 0, isVisited: true),
      );
      final next = await repository.changeCompanion(
        trip,
        (companion) => companion.withPacking(const [PackingItem('Hat')]),
      );
      expect(next.companion.isVisited(0, 0), isTrue);
      expect(next.companion.packing.single.name, 'Hat');
    });

    test('stays on the screen when the phone is full', () async {
      final trip = await repository.keepPlan(samplePlan, sampleRequest);
      store.isBroken = true;
      final next = await repository.changeCompanion(
        trip,
        (companion) => companion.withStop(0, 0, isVisited: true),
      );
      expect(next.companion.isVisited(0, 0), isTrue);
    });

    test('goes along with a new version, without the ticks', () async {
      api.onCall = (_, __, ___) => {
            'success': true,
            'tripData': {...samplePlan.toJson(), 'destination': 'Aswan'},
          };
      final trip = await repository.keepPlan(samplePlan, sampleRequest);
      await repository.changeCompanion(
        trip,
        (companion) => companion
            .startingOn(DateTime(2027, 1, 5))
            .withStop(0, 0, isVisited: true),
      );
      final next = (await repository.regenerate(trip)).getOrElse(() => trip);
      expect(next.companion.startDate, DateTime(2027, 1, 5));
      expect(next.companion.isVisited(0, 0), isFalse);
      final undone = await repository.undoRegenerate(next);
      expect(undone.companion.isVisited(0, 0), isTrue);
    });
  });

  group('a guest', () {
    setUp(() => owner = null);

    test('keeps plans on this phone', () async {
      final trip = await repository.keepPlan(samplePlan, sampleRequest);
      expect(await repository.getStoredTrips(), [trip]);
    });

    test('is not sent to the server for a list', () async {
      final result = await repository.refreshTrips();
      expect(
        result.fold((failure) => failure.type, (_) => null),
        FailureType.unauthorized,
      );
      expect(api.calls, isEmpty);
    });
  });
}
