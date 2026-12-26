import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/route_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';
import 'package:rahhala_app/features/trip_history/presentation/widgets/trip_ready_listener.dart';

import '../features/trips/trip_fakes.dart';
import 'test_app.dart';

class MockPlans extends Mock implements GeminiRepository {}

class MockTrips extends Mock implements TripHistoryRepository {}

class MockAuthSession extends Mock implements AuthSessionService {}

/// Answers with straight lines.
class FakeRoutes implements RouteRepository {
  @override
  Future<TripRoute?> routeAlong(List<LatLng> stops) async => TripRoute(
        points: stops,
        distance: '4.8 km',
        duration: '16 mins',
      );
}

final Trip draftTrip = Trip.created(
  id: 'local-1',
  plan: samplePlan,
  request: sampleRequest,
  createdAt: DateTime(2026, 12, 26),
);

/// Everything that the trip pages take from the service locator.
class TripHarness {
  final MockPlans plans = MockPlans();
  final MockTrips trips = MockTrips();
  final MockAuthSession session = MockAuthSession();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();
  late final TripCreationCubit creation =
      TripCreationCubit(plans: plans, trips: trips);

  static Future<void> setUpAll() async {
    await loadAppFont();
    registerFallbackValue(sampleRequest);
    registerFallbackValue(samplePlan);
    registerFallbackValue(draftTrip);
    registerFallbackValue((TripCompanion companion) => companion);
  }

  Future<void> setUp() async {
    when(() => session.hasToken).thenReturn(true);
    when(() => trips.keepPlan(any(), any())).thenAnswer((_) async => draftTrip);
    when(() => trips.getStoredTrips()).thenAnswer((_) async => [draftTrip]);
    when(() => trips.refreshTrips())
        .thenAnswer((_) async => throw UnimplementedError());
    when(() => trips.downloadDays()).thenAnswer((_) async {});
    when(() => trips.delete(any())).thenAnswer((_) async {});
    when(() => trips.restore(any())).thenAnswer((_) async {});
    when(() => trips.changes).thenAnswer((_) => const Stream.empty());
    when(() => trips.storedTrip(any())).thenAnswer((_) async => null);
    when(() => trips.changeCompanion(any(), any())).thenAnswer((call) async {
      final trip = call.positionalArguments[0] as Trip;
      final change =
          call.positionalArguments[1] as TripCompanion Function(TripCompanion);
      return trip.copyWith(companion: change(trip.companion));
    });
    await sl.reset();
    sl
      ..registerSingleton<AuthSessionService>(session)
      ..registerSingleton<RouteRepository>(FakeRoutes())
      ..registerSingleton<TripCreationCubit>(creation)
      ..registerFactory(() => TripHistoryCubit(repository: trips))
      ..registerFactoryParam<TripPlanCubit, Trip, void>(
        (trip, _) => TripPlanCubit(trip: trip, repository: trips),
      );
  }

  Future<void> tearDown() async {
    await creation.close();
    await sl.reset();
  }

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    String language = 'en',
    Size size = phone,
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) =>
      pumpPage(
        tester,
        home,
        language: language,
        size: size,
        textScale: textScale,
        brightness: brightness,
        navigatorKey: navigatorKey,
        wrap: (child) => TripReadyListener(
          cubit: creation,
          navigatorKey: navigatorKey,
          child: child,
        ),
      );
}
