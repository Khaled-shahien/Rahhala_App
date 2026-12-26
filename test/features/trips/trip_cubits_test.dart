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

void main() {
  late _MockPlans plans;
  late _MockTrips trips;

  setUpAll(() {
    registerFallbackValue(sampleRequest);
    registerFallbackValue(samplePlan);
    registerFallbackValue(_draft);
  });

  setUp(() {
    plans = _MockPlans();
    trips = _MockTrips();
    when(() => trips.keepPlan(any(), any())).thenAnswer((_) async => _draft);
    when(() => trips.restore(any())).thenAnswer((_) async {});
    when(() => trips.delete(any())).thenAnswer((_) async {});
    when(() => trips.downloadDays()).thenAnswer((_) async {});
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

    test('a new version can be taken back', () async {
      final next = _draft.copyWith(
        plan: TripPlan.fromJson(
          {...samplePlan.toJson(), 'destination': 'Aswan'},
        ),
      );
      when(() => trips.regenerate(any())).thenAnswer((_) async => Right(next));
      final cubit = open(_draft);
      await cubit.regenerate();
      expect(cubit.state.trip.plan.destination, 'Aswan');
      await cubit.undoRegenerate();
      expect(cubit.state.trip, _draft);
      verify(() => trips.restore(_draft)).called(1);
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
