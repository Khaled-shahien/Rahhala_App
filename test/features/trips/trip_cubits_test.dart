import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository.dart';
import 'package:rahhala_app/features/custom_trip/presentation/cubit/custom_trip_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';

import 'trip_fakes.dart';

class _MockPlans extends Mock implements GeminiRepository {}

class _MockTrips extends Mock implements TripHistoryRepository {}

final _draft = Trip.created(
  id: 'local-1',
  plan: samplePlan,
  request: sampleRequest,
  createdAt: DateTime(2026, 12, 26),
);
final _saved = _draft.copyWith(serverId: () => 'server-1');
const _offline = ServerFailure(message: 'offline', type: FailureType.network);

final _packed = const TripCompanion()
    .startingOn(DateTime(2027, 1, 5))
    .withPacking(const [PackingItem('Camera', isPacked: true)]);

/// Lets [trips] keep what the traveler adds in [onPhone].
void _keepCompanions(_MockTrips trips, Map<String, Trip> onPhone) {
  when(() => trips.changeCompanion(any(), any())).thenAnswer((call) async {
    final trip = call.positionalArguments[0] as Trip;
    final change =
        call.positionalArguments[1] as TripCompanion Function(TripCompanion);
    final stored = onPhone[trip.id]!;
    return onPhone[trip.id] =
        stored.copyWith(companion: change(stored.companion));
  });
}

void main() {
  late _MockPlans plans;
  late _MockTrips trips;

  setUpAll(() {
    registerFallbackValue(sampleRequest);
    registerFallbackValue(samplePlan);
    registerFallbackValue(_draft);
    registerFallbackValue((TripCompanion companion) => companion);
  });

  setUp(() {
    plans = _MockPlans();
    trips = _MockTrips();
    when(() => trips.keepPlan(any(), any())).thenAnswer((_) async => _draft);
    when(() => trips.restore(any())).thenAnswer((_) async {});
    when(() => trips.delete(any())).thenAnswer((_) async {});
    when(() => trips.downloadDays()).thenAnswer((_) async {});
    when(() => trips.changes).thenAnswer((_) => const Stream.empty());
    when(() => trips.storedTrip(any())).thenAnswer((_) async => null);
    when(() => trips.changeCompanion(any(), any())).thenAnswer(
      (call) async => call.positionalArguments[0] as Trip,
    );
  });

  group('TripCreationCubit', () {
    late TripCreationCubit cubit;
    setUp(() => cubit = TripCreationCubit(plans: plans, trips: trips));
    tearDown(() => cubit.close());

    test('keeps the plan on the phone before it shows it', () async {
      when(() => plans.getTripPlan(any()))
          .thenAnswer((_) async => const Right(samplePlan));
      await cubit.create(sampleRequest);
      verify(() => trips.keepPlan(samplePlan, sampleRequest)).called(1);
      expect(cubit.state, TripCreationDone(_draft));
      cubit.acknowledge();
      expect(cubit.state, const TripCreationIdle());
    });

    test('a second press does not ask for a second plan', () async {
      final answer = Completer<Either<Failure, TripPlan>>();
      when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
      final first = cubit.create(sampleRequest);
      await cubit.create(customRequest);
      answer.complete(const Left(_offline));
      await first;
      verify(() => plans.getTripPlan(any())).called(1);
      expect(cubit.state, const TripCreationFailed('offline'));
    });

    test('an answer after a sign-out is not kept', () async {
      final answer = Completer<Either<Failure, TripPlan>>();
      when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
      final creation = cubit.create(sampleRequest);
      cubit.reset();
      answer.complete(const Right(samplePlan));
      await creation;
      verifyNever(() => trips.keepPlan(any(), any()));
      expect(cubit.state, const TripCreationIdle());
    });
  });

  group('TripPlanCubit', () {
    TripPlanCubit open(Trip trip) {
      final cubit = TripPlanCubit(trip: trip, repository: trips);
      addTearDown(cubit.close);
      return cubit;
    }

    test('saves once and then has nothing left to save', () async {
      when(() => trips.saveToAccount(any()))
          .thenAnswer((_) async => Right(_saved));
      final cubit = open(_draft);
      await Future.wait([cubit.save(), cubit.save()]);
      await cubit.save();
      verify(() => trips.saveToAccount(any())).called(1);
      expect(cubit.state.trip.isInAccount, isTrue);
      expect(cubit.state.notice!.kind, TripNoticeKind.saved);
    });

    test('tells about every failed attempt', () async {
      when(() => trips.saveToAccount(any()))
          .thenAnswer((_) async => const Left(_offline));
      final cubit = open(_draft);
      await cubit.save();
      final first = cubit.state.notice;
      await cubit.save();
      expect(cubit.state.notice, isNot(first));
      expect(cubit.state.notice!.message, 'offline');
      expect(cubit.state.isSaving, isFalse);
    });

    final otherPlan =
        TripPlan.fromJson({...samplePlan.toJson(), 'destination': 'Aswan'});

    test('a new version can be taken back, also after leaving', () async {
      final next = _draft.withNewPlan(otherPlan);
      when(() => trips.regenerate(any())).thenAnswer((_) async => Right(next));
      when(() => trips.undoRegenerate(any())).thenAnswer((_) async => _draft);
      for (final isLeft in [false, true]) {
        final cubit = open(_draft);
        expect(cubit.state.canUndo, isFalse);
        await cubit.regenerate();
        expect(cubit.state.trip.plan.destination, 'Aswan');
        expect(cubit.state.canUndo, isTrue);
        if (isLeft) await cubit.close();
        await cubit.undoRegenerate();
        verify(() => trips.undoRegenerate(next)).called(1);
        if (!isLeft) expect(cubit.state.trip, _draft);
      }
    });

    test('a version made earlier can still be taken back', () {
      expect(open(_draft.withNewPlan(otherPlan)).state.canUndo, isTrue);
    });

    test('undo of a version of a saved trip shows the saved trip', () async {
      final next = Trip.created(
        id: 'local-2',
        plan: otherPlan,
        request: sampleRequest,
        createdAt: DateTime(2026, 12, 27),
      );
      when(() => trips.regenerate(any())).thenAnswer((_) async => Right(next));
      final cubit = open(_saved);
      await cubit.regenerate();
      expect(cubit.state.trip, next);
      await cubit.undoRegenerate();
      expect(cubit.state.trip, _saved);
      expect(cubit.state.canUndo, isFalse);
      verify(() => trips.delete(next)).called(1);
    });

    test('what was added to the new version stays after undo', () async {
      final next = Trip.created(
        id: 'local-2',
        plan: otherPlan,
        request: sampleRequest,
        createdAt: DateTime(2026, 12, 27),
        companion: _packed,
      );
      final onPhone = {_saved.id: _saved, next.id: next};
      _keepCompanions(trips, onPhone);
      when(() => trips.regenerate(any())).thenAnswer((_) async => Right(next));
      final cubit = open(_saved);
      await cubit.regenerate();
      await cubit.undoRegenerate();
      expect(cubit.state.trip.serverId, _saved.serverId);
      expect(cubit.state.trip.companion.startDate, _packed.startDate);
      expect(cubit.state.trip.companion.packing, _packed.packing);
      expect(onPhone[_saved.id]!.companion.packing, _packed.packing);
    });

    test('something can be put back in the bag after leaving', () async {
      final onPhone = {_draft.id: _draft};
      _keepCompanions(trips, onPhone);
      final cubit = open(_draft);
      await cubit.close();
      await cubit.changeCompanion((_) => _packed);
      expect(onPhone[_draft.id]!.companion, _packed);
    });

    test('shows what is stored when it changes elsewhere', () async {
      final changes = StreamController<void>();
      addTearDown(changes.close);
      final onPhone = {_draft.id: _draft};
      when(() => trips.changes).thenAnswer((_) => changes.stream);
      when(() => trips.storedTrip(any()))
          .thenAnswer((call) async => onPhone[call.positionalArguments[0]]);
      final cubit = open(_draft);
      onPhone[_draft.id] = _draft.withNewPlan(otherPlan);
      changes.add(null);
      await pumpEventQueue();
      expect(cubit.state.trip.plan.destination, 'Aswan');

      // The page of a trip that was deleted keeps showing it.
      onPhone.clear();
      changes.add(null);
      await pumpEventQueue();
      expect(cubit.state.trip.plan.destination, 'Aswan');
    });

    test('a slow read does not take back a newer tick', () async {
      final changes = StreamController<void>();
      addTearDown(changes.close);
      final read = Completer<Trip?>();
      when(() => trips.changes).thenAnswer((_) => changes.stream);
      when(() => trips.storedTrip(any())).thenAnswer((_) => read.future);
      when(() => trips.changeCompanion(any(), any()))
          .thenAnswer((_) async => _draft);
      final cubit = open(_draft);
      changes.add(null);
      await pumpEventQueue();
      await cubit.changeCompanion((_) => _packed);
      read.complete(_draft);
      await pumpEventQueue();
      expect(cubit.state.trip.companion, _packed);
    });

    test('says how a new version ended also after leaving', () async {
      final answers = <Either<Failure, Trip>>[
        Right(_draft.withNewPlan(otherPlan)),
        const Left(_offline),
      ];
      for (final kind in [TripNoticeKind.regenerated, TripNoticeKind.failed]) {
        final answer = Completer<Either<Failure, Trip>>();
        when(() => trips.regenerate(any())).thenAnswer((_) => answer.future);
        final cubit = open(_draft);
        final result = cubit.regenerate();
        await cubit.close();
        answer.complete(answers.removeAt(0));
        expect((await result)!.notice!.kind, kind);
      }
    });

    test('a version that was saved is not taken back', () async {
      final next = _draft.withNewPlan(otherPlan);
      when(() => trips.regenerate(any())).thenAnswer((_) async => Right(next));
      when(() => trips.saveToAccount(any())).thenAnswer(
        (_) async => Right(next.copyWith(serverId: () => 'server-2')),
      );
      final cubit = open(_draft);
      await cubit.regenerate();
      await cubit.save();
      await cubit.undoRegenerate();
      expect(cubit.state.trip.serverId, 'server-2');
      verifyNever(() => trips.undoRegenerate(any()));
    });

    test('a failed load can be repeated', () async {
      final summary = Trip.fromServer(serverTrip('one'));
      final full = Trip.fromServer(serverTrip('one', withDays: true));
      final answers = <Either<Failure, Trip>>[
        const Left(_offline),
        Right(full),
      ];
      when(() => trips.loadTrip(any()))
          .thenAnswer((_) async => answers.removeAt(0));
      final cubit = open(summary);
      await cubit.load();
      expect(cubit.state.loadError, 'offline');
      await cubit.load();
      expect(cubit.state.loadError, isNull);
      expect(cubit.state.trip, full);
    });

    test('leaving during a request does not throw', () async {
      final answer = Completer<Either<Failure, Trip>>();
      when(() => trips.saveToAccount(any())).thenAnswer((_) => answer.future);
      final cubit = open(_draft);
      final saving = cubit.save();
      await cubit.close();
      answer.complete(Right(_saved));
      await saving;
    });
  });

  group('TripHistoryCubit', () {
    test('shows the phone first and keeps it when offline', () async {
      when(() => trips.getStoredTrips()).thenAnswer((_) async => [_draft]);
      when(() => trips.refreshTrips())
          .thenAnswer((_) async => const Left(_offline));
      final cubit = TripHistoryCubit(repository: trips);
      addTearDown(cubit.close);
      final states = <(int, bool, String?)>[];
      final sub = cubit.stream.listen(
        (state) =>
            states.add((state.trips.length, state.isLoading, state.error)),
      );
      await cubit.loadTrips();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(states, [(1, true, null), (1, false, 'offline')]);
      expect(cubit.state.requiresLogin, isFalse);
      verifyNever(() => trips.downloadDays());
    });

    test('a trip deleted during a failing refresh stays deleted', () async {
      final answer = Completer<Either<Failure, List<Trip>>>();
      final onPhone = [_draft];
      when(() => trips.getStoredTrips()).thenAnswer((_) async => [...onPhone]);
      when(() => trips.refreshTrips()).thenAnswer((_) => answer.future);
      final cubit = TripHistoryCubit(repository: trips);
      addTearDown(cubit.close);
      final loading = cubit.loadTrips();
      await Future<void>.delayed(Duration.zero);
      onPhone.clear();
      await cubit.delete(_draft);
      answer.complete(const Left(_offline));
      await loading;
      expect(cubit.state.trips, isEmpty);
    });

    test('shows a plan that is added while the list is open', () async {
      final changes = StreamController<void>();
      addTearDown(changes.close);
      final onPhone = <Trip>[];
      when(() => trips.changes).thenAnswer((_) => changes.stream);
      when(() => trips.getStoredTrips()).thenAnswer((_) async => [...onPhone]);
      when(() => trips.refreshTrips()).thenAnswer((_) async => const Right([]));
      final cubit = TripHistoryCubit(repository: trips);
      addTearDown(cubit.close);
      await cubit.loadTrips();
      onPhone.add(_draft);
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.trips, [_draft]);
    });

    test('shows changes made while the days are loaded', () async {
      final changes = StreamController<void>();
      addTearDown(changes.close);
      final days = Completer<void>();
      final onPhone = [_saved];
      when(() => trips.changes).thenAnswer((_) => changes.stream);
      when(() => trips.getStoredTrips()).thenAnswer((_) async => [...onPhone]);
      when(() => trips.refreshTrips()).thenAnswer((_) async => Right([_saved]));
      when(() => trips.downloadDays()).thenAnswer((_) => days.future);
      final cubit = TripHistoryCubit(repository: trips);
      addTearDown(cubit.close);
      final loading = cubit.loadTrips();
      await pumpEventQueue();

      final changed = _saved.copyWith(companion: _packed);
      onPhone[0] = changed;
      changes.add(null);
      await pumpEventQueue();
      expect(cubit.state.trips, [changed]);

      // A pull on the list starts no second load.
      await cubit.loadTrips();
      verify(() => trips.refreshTrips()).called(1);
      days.complete();
      await loading;
    });

    test('shows changes made while the account is asked', () async {
      final changes = StreamController<void>();
      addTearDown(changes.close);
      final answer = Completer<Either<Failure, List<Trip>>>();
      final onPhone = [_saved];
      when(() => trips.changes).thenAnswer((_) => changes.stream);
      when(() => trips.getStoredTrips()).thenAnswer((_) async => [...onPhone]);
      when(() => trips.refreshTrips()).thenAnswer((_) => answer.future);
      final cubit = TripHistoryCubit(repository: trips);
      addTearDown(cubit.close);
      final loading = cubit.loadTrips();
      await pumpEventQueue();
      final changed = _saved.copyWith(companion: _packed);
      onPhone[0] = changed;
      changes.add(null);
      await pumpEventQueue();
      expect(cubit.state.trips, [changed]);
      expect(cubit.state.isLoading, isTrue);
      answer.complete(Right([_saved]));
      await loading;
      await pumpEventQueue();
      expect(cubit.state.trips, [changed]);
      expect(cubit.state.isLoading, isFalse);
    });

    test('brings the days of the trips to the phone', () async {
      when(() => trips.getStoredTrips()).thenAnswer((_) async => []);
      when(() => trips.refreshTrips()).thenAnswer((_) async => Right([_saved]));
      final cubit = TripHistoryCubit(repository: trips);
      addTearDown(cubit.close);
      await cubit.loadTrips();
      expect(cubit.state.trips, [_saved]);
      verify(() => trips.downloadDays()).called(1);
    });
  });

  test('the custom trip form keeps its answers and its limits', () {
    final cubit = CustomTripCubit();
    addTearDown(cubit.close);
    expect(cubit.toRequest(), isNull);
    cubit
      ..updateRegion('Luxor')
      ..updateDays(99);
    expect(
      cubit.toRequest(),
      const TripRequest(place: 'Luxor', numberOfDays: 30, isCustom: true),
    );
  });
}
