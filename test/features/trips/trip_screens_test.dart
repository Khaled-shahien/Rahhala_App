import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_splash_screen.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';
import 'package:rahhala_app/features/trip_history/presentation/pages/trip_history_screen.dart';
import 'package:rahhala_app/features/trip_history/presentation/widgets/trip_ready_listener.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

import 'trip_fakes.dart';

class _MockPlans extends Mock implements GeminiRepository {}

class _MockTrips extends Mock implements TripHistoryRepository {}

final _draft = Trip.created(
  id: 'local-1',
  plan: samplePlan,
  request: sampleRequest,
  createdAt: DateTime(2026, 12, 26),
);

void main() {
  late _MockPlans plans;
  late _MockTrips trips;
  late TripCreationCubit creation;
  final navigatorKey = GlobalKey<NavigatorState>();

  setUpAll(() async {
    // The test font is much wider than the one the app ships with.
    final font = FontLoader('Cairo')
      ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
    await font.load();
    registerFallbackValue(sampleRequest);
    registerFallbackValue(samplePlan);
    registerFallbackValue(_draft);
  });

  setUp(() async {
    plans = _MockPlans();
    trips = _MockTrips();
    creation = TripCreationCubit(plans: plans, trips: trips);
    when(() => trips.keepPlan(any(), any())).thenAnswer((_) async => _draft);
    when(() => trips.getStoredTrips()).thenAnswer((_) async => [_draft]);
    when(() => trips.delete(any())).thenAnswer((_) async {});
    when(() => trips.restore(any())).thenAnswer((_) async {});
    when(() => trips.changes).thenAnswer((_) => const Stream.empty());
    await sl.reset();
    sl
      ..registerSingleton<TripCreationCubit>(creation)
      ..registerFactory(() => TripHistoryCubit(repository: trips))
      ..registerFactoryParam<TripPlanCubit, Trip, void>(
        (trip, _) => TripPlanCubit(trip: trip, repository: trips),
      );
  });

  tearDown(() async {
    await creation.close();
    await sl.reset();
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          navigatorKey: navigatorKey,
          theme: ThemeData(fontFamily: 'Cairo'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (_, child) => TripReadyListener(
            cubit: creation,
            navigatorKey: navigatorKey,
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pump();
  }

  Widget questions() => Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => startTripCreation(context, sampleRequest),
            child: const Text('create'),
          ),
        ),
      );

  Future<void> settle(WidgetTester tester) async {
    // The waiting screen has an animation that never ends.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('a failed plan returns to the questions and says why',
      (tester) async {
    final answer = Completer<Either<Failure, TripPlan>>();
    when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
    await pump(tester, questions());
    await tester.tap(find.text('create'));
    await settle(tester);
    expect(find.byType(TripSplashScreen), findsOneWidget);

    answer.complete(const Left(ServerFailure(message: 'No plan today')));
    await settle(tester);
    expect(find.byType(TripSplashScreen), findsNothing);
    expect(find.text('No plan today'), findsOneWidget);
    expect(find.text('create'), findsOneWidget);
  });

  testWidgets('the traveler can leave and is told when the plan is ready',
      (tester) async {
    final answer = Completer<Either<Failure, TripPlan>>();
    when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
    await pump(tester, questions());
    await tester.tap(find.text('create'));
    await settle(tester);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('We are still working on your trip'), findsOneWidget);

    answer.complete(const Right(samplePlan));
    await settle(tester);
    verify(() => trips.keepPlan(samplePlan, sampleRequest)).called(1);
    expect(find.text('Your trip is ready'), findsOneWidget);

    await tester.tap(find.text('Open'));
    await settle(tester);
    expect(find.byType(TripDetailsScreen), findsOneWidget);
  });

  testWidgets('an answer that is there at once is not missed', (tester) async {
    when(() => plans.getTripPlan(any())).thenAnswer(
      (_) async => const Left(ServerFailure(message: 'No connection')),
    );
    await pump(tester, questions());
    await tester.tap(find.text('create'));
    await settle(tester);
    expect(find.byType(TripSplashScreen), findsNothing);
    expect(find.text('No connection'), findsOneWidget);
    expect(creation.state, const TripCreationIdle());
  });

  testWidgets('another trip waits for the one that is being made',
      (tester) async {
    final answer = Completer<Either<Failure, TripPlan>>();
    when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
    unawaited(creation.create(customRequest));
    await pump(tester, questions());
    await tester.tap(find.text('create'));
    await settle(tester);
    expect(find.byType(TripSplashScreen), findsNothing);
    expect(find.textContaining('Your answers stay here'), findsOneWidget);
    verify(() => plans.getTripPlan(customRequest)).called(1);

    answer.complete(const Right(samplePlan));
    await settle(tester);
  });

  testWidgets('undo works after the plan was closed', (tester) async {
    final next = _draft.withNewPlan(
      TripPlan.fromJson({...samplePlan.toJson(), 'destination': 'Aswan'}),
    );
    when(() => trips.regenerate(any())).thenAnswer((_) async => Right(next));
    when(() => trips.undoRegenerate(any())).thenAnswer((_) async => _draft);
    await pump(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TripDetailsScreen(trip: _draft),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await settle(tester);
    await tester.tap(find.text('Regenerate').last);
    await settle(tester);
    expect(find.text('Aswan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await settle(tester);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    verify(() => trips.undoRegenerate(next)).called(1);
  });

  testWidgets('a saved trip offers no second save', (tester) async {
    when(() => trips.saveToAccount(any())).thenAnswer(
      (_) async => Right(_draft.copyWith(serverId: () => 'server-1')),
    );
    await pump(tester, TripDetailsScreen(trip: _draft));
    await tester.tap(find.text('Save trip'));
    await settle(tester);

    expect(find.text('Save trip'), findsNothing);
    expect(find.text('Saved to your account'), findsOneWidget);
    await tester.tap(find.text('Saved to your account'));
    verify(() => trips.saveToAccount(any())).called(1);
  });

  testWidgets('without a connection the history shows the phone, not a login',
      (tester) async {
    when(() => trips.refreshTrips()).thenAnswer(
      (_) async =>
          const Left(ServerFailure(message: 'x', type: FailureType.network)),
    );
    await pump(tester, const TripHistoryScreen());
    await tester.pumpAndSettle();
    expect(find.text('Luxor'), findsOneWidget);
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(find.textContaining('could not reach'), findsOneWidget);
    expect(find.text('Login Now'), findsNothing);
  });

  testWidgets('an empty phone without a connection offers to try again',
      (tester) async {
    when(() => trips.getStoredTrips()).thenAnswer((_) async => []);
    when(() => trips.refreshTrips()).thenAnswer(
      (_) async => const Left(
        ServerFailure(message: 'No connection', type: FailureType.network),
      ),
    );
    await pump(tester, const TripHistoryScreen());
    await tester.pumpAndSettle();
    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    verify(() => trips.refreshTrips()).called(2);
  });

  testWidgets('a deleted trip can be brought back', (tester) async {
    when(() => trips.refreshTrips()).thenAnswer((_) async => Right([_draft]));
    when(() => trips.downloadDays()).thenAnswer((_) async {});
    await pump(tester, const TripHistoryScreen());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    verify(() => trips.delete(_draft)).called(1);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    verify(() => trips.restore(_draft)).called(1);
  });
}
