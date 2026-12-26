import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_splash_screen.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
import 'package:rahhala_app/features/trip_history/presentation/pages/trips_screen.dart';
import 'package:rahhala_app/features/trip_history/presentation/trip_texts.dart';

import '../../helpers/test_app.dart';
import '../../helpers/trip_harness.dart';
import 'trip_fakes.dart';

void main() {
  final en = texts();
  late TripHarness app;
  late MockPlans plans;
  late MockTrips trips;

  setUpAll(TripHarness.setUpAll);

  setUp(() async {
    app = TripHarness();
    plans = app.plans;
    trips = app.trips;
    await app.setUp();
  });

  tearDown(() => app.tearDown());

  Widget questions() => Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => startTripCreation(context, sampleRequest),
            child: const Text('create'),
          ),
        ),
      );

  /// A page with a button that opens another one.
  Widget page(WidgetBuilder other) => Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: other),
            ),
            child: const Text('open'),
          ),
        ),
      );

  testWidgets('a failed plan returns to the questions and says why',
      (tester) async {
    final answer = Completer<Either<Failure, TripPlan>>();
    when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
    await app.pump(tester, questions());
    await tester.tap(find.text('create'));
    await letTimePass(tester);
    expect(find.byType(TripSplashScreen), findsOneWidget);

    answer.complete(const Left(ServerFailure(message: 'No plan today')));
    await letTimePass(tester);
    expect(find.byType(TripSplashScreen), findsNothing);
    expect(find.text('No plan today'), findsOneWidget);
    expect(find.text('create'), findsOneWidget);
  });

  testWidgets('the traveler can leave and is told when the plan is ready',
      (tester) async {
    final answer = Completer<Either<Failure, TripPlan>>();
    when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
    await app.pump(tester, questions());
    await tester.tap(find.text('create'));
    await letTimePass(tester);

    await tester.binding.handlePopRoute();
    await letTimePass(tester);
    expect(find.text('We are still working on your trip'), findsOneWidget);

    answer.complete(const Right(samplePlan));
    await letTimePass(tester);
    verify(() => trips.keepPlan(samplePlan, sampleRequest)).called(1);
    expect(find.text('Your trip is ready'), findsOneWidget);

    await tester.tap(find.text('Open'));
    await letTimePass(tester);
    expect(find.byType(TripDetailsScreen), findsOneWidget);
  });

  testWidgets('an answer that is there at once is not missed', (tester) async {
    when(() => plans.getTripPlan(any())).thenAnswer(
      (_) async => const Left(ServerFailure(message: 'No connection')),
    );
    await app.pump(tester, questions());
    await tester.tap(find.text('create'));
    await letTimePass(tester);
    expect(find.byType(TripSplashScreen), findsNothing);
    expect(find.text('No connection'), findsOneWidget);
    expect(app.creation.state, const TripCreationIdle());
  });

  testWidgets('another trip waits for the one that is being made',
      (tester) async {
    final answer = Completer<Either<Failure, TripPlan>>();
    when(() => plans.getTripPlan(any())).thenAnswer((_) => answer.future);
    unawaited(app.creation.create(customRequest));
    await app.pump(tester, questions());
    await tester.tap(find.text('create'));
    await letTimePass(tester);
    expect(find.byType(TripSplashScreen), findsNothing);
    expect(find.textContaining('Your answers stay here'), findsOneWidget);
    verify(() => plans.getTripPlan(customRequest)).called(1);

    answer.complete(const Right(samplePlan));
    await letTimePass(tester);
  });

  testWidgets('undo works after the plan was closed', (tester) async {
    final next = draftTrip.withNewPlan(
      TripPlan.fromJson({...samplePlan.toJson(), 'destination': 'Aswan'}),
    );
    when(() => trips.regenerate(any())).thenAnswer((_) async => Right(next));
    when(() => trips.undoRegenerate(any())).thenAnswer((_) async => draftTrip);
    await app.pump(tester, page((_) => TripDetailsScreen(trip: draftTrip)));
    await tester.tap(find.text('open'));
    await letTimePass(tester);
    await tester.tap(find.byTooltip(en.tripMore));
    await letTimePass(tester);
    await tester.tap(find.text(en.tripDetailsRegenerateTitle));
    await letTimePass(tester);
    await tester.tap(find.text(en.tripDetailsRegenerate));
    await letTimePass(tester);
    expect(find.text('Aswan'), findsOneWidget);

    await tester.tap(find.byType(BackButtonIcon));
    await letTimePass(tester);
    await tester.tap(find.text('Undo'));
    await letTimePass(tester);
    expect(tester.takeException(), isNull);
    verify(() => trips.undoRegenerate(next)).called(1);
  });

  testWidgets('a new version is announced after the plan was closed',
      (tester) async {
    final answer = Completer<Either<Failure, Trip>>();
    when(() => trips.regenerate(any())).thenAnswer((_) => answer.future);
    await app.pump(tester, page((_) => TripDetailsScreen(trip: draftTrip)));
    await tester.tap(find.text('open'));
    await letTimePass(tester);
    await tester.tap(find.byTooltip(en.tripMore));
    await letTimePass(tester);
    await tester.tap(find.text(en.tripDetailsRegenerateTitle));
    await letTimePass(tester);
    await tester.tap(find.text(en.tripDetailsRegenerate));
    await letTimePass(tester);
    await tester.tap(find.byType(BackButtonIcon));
    await letTimePass(tester);

    answer.complete(Right(draftTrip.withNewPlan(
      TripPlan.fromJson({...samplePlan.toJson(), 'destination': 'Aswan'}),
    )));
    await letTimePass(tester);
    expect(find.text(en.tripDetailsRegenerated), findsOneWidget);
    await tester.tap(find.text(en.tripOpen));
    await letTimePass(tester);
    expect(find.byType(TripDetailsScreen), findsOneWidget);
    expect(find.text('Aswan'), findsWidgets);
  });

  testWidgets('back from a new plan leads past the questions', (tester) async {
    when(() => plans.getTripPlan(any()))
        .thenAnswer((_) async => const Right(samplePlan));
    await app.pump(tester, page((_) => questions()));
    await tester.tap(find.text('open'));
    await letTimePass(tester);
    await tester.tap(find.text('create'));
    await letTimePass(tester);
    expect(find.byType(TripDetailsScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await letTimePass(tester);
    expect(find.text('open'), findsOneWidget);
    expect(find.text('create'), findsNothing);
  });

  testWidgets('a saved trip offers no second save', (tester) async {
    when(() => trips.saveToAccount(any())).thenAnswer(
      (_) async => Right(draftTrip.copyWith(serverId: () => 'server-1')),
    );
    await app.pump(tester, TripDetailsScreen(trip: draftTrip));
    await tester.tap(find.text(en.tripDetailsSave));
    await letTimePass(tester);

    expect(find.text(en.tripDetailsSave), findsNothing);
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
    await app.pump(tester, const Scaffold(body: TripsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Luxor'), findsOneWidget);
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(find.textContaining('could not reach'), findsOneWidget);
    expect(find.text(en.commonLogin), findsNothing);
  });

  testWidgets('an empty phone without a connection offers to try again',
      (tester) async {
    when(() => trips.getStoredTrips()).thenAnswer((_) async => []);
    when(() => trips.refreshTrips()).thenAnswer(
      (_) async => const Left(
        ServerFailure(message: 'No connection', type: FailureType.network),
      ),
    );
    await app.pump(tester, const Scaffold(body: TripsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text(en.commonTryAgain));
    await tester.pumpAndSettle();
    verify(() => trips.refreshTrips()).called(2);
  });

  testWidgets('a deleted trip can be brought back', (tester) async {
    when(() => trips.refreshTrips())
        .thenAnswer((_) async => Right([draftTrip]));
    when(() => trips.downloadDays()).thenAnswer((_) async {});
    await app.pump(tester, const Scaffold(body: TripsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    verify(() => trips.delete(draftTrip)).called(1);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    verify(() => trips.restore(draftTrip)).called(1);
  });

  testWidgets('a guest sees the trips of this phone and a way to log in',
      (tester) async {
    when(() => app.session.hasToken).thenReturn(false);
    when(() => trips.refreshTrips()).thenAnswer(
      (_) async => const Left(
        ServerFailure(message: 'log in', type: FailureType.unauthorized),
      ),
    );
    await app.pump(
      tester,
      const Scaffold(body: TripsScreen(isGuest: true)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Luxor'), findsOneWidget);
    expect(find.text(en.tripsGuestNote), findsOneWidget);
    expect(find.text(en.commonLogin), findsOneWidget);
    expect(find.text('log in'), findsNothing);

    await tester.tap(find.text('Luxor'));
    await tester.pumpAndSettle();
    expect(find.text(en.tripLoginToSave), findsOneWidget);
    expect(find.text(en.tripDetailsSave), findsNothing);
  });

  testWidgets('the next trip comes first and says when it starts',
      (tester) async {
    final today = DateTime.now();
    final next = Trip.created(
      id: 'local-2',
      plan: TripPlan.fromJson({...samplePlan.toJson(), 'destination': 'Siwa'}),
      request: sampleRequest,
      createdAt: DateTime(2026, 12, 20),
      companion: const TripCompanion()
          .startingOn(DateTime(today.year, today.month, today.day + 1)),
    );
    when(() => trips.getStoredTrips())
        .thenAnswer((_) async => [draftTrip, next]);
    when(() => trips.refreshTrips())
        .thenAnswer((_) async => Right([draftTrip, next]));
    await app.pump(tester, const Scaffold(body: TripsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Starts tomorrow'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Siwa')).dy,
      lessThan(tester.getTopLeft(find.text('Luxor')).dy),
    );
  });

  group('a plan', () {
    testWidgets('can be ticked off stop by stop', (tester) async {
      await app.pump(tester, TripDetailsScreen(trip: draftTrip));
      await letTimePass(tester);
      expect(find.textContaining('1 stop'), findsOneWidget);

      final visited = find.text(en.tripStopVisited);
      for (final label in [en.tripStopVisited, en.tripStopDirections]) {
        expect(find.bySemanticsLabel('$label: Karnak'), findsOneWidget);
      }
      // In the middle, away from the bar at the bottom.
      await Scrollable.ensureVisible(tester.element(visited), alignment: 0.5);
      await letTimePass(tester);
      await tester.tap(visited);
      await letTimePass(tester);
      expect(find.textContaining(en.tripStopsVisited(1, 1)), findsOneWidget);

      final change = verify(() => trips.changeCompanion(any(), captureAny()))
          .captured
          .single as TripCompanion Function(TripCompanion companion);
      expect(change(const TripCompanion()).isVisited(0, 0), isTrue);
    });

    testWidgets('can start on a date, which can be removed', (tester) async {
      await app.pump(tester, TripDetailsScreen(trip: draftTrip));
      await letTimePass(tester);
      await tester.tap(find.text(en.tripChooseStart));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(en.tripChooseStart), findsNothing);
      expect(find.text(en.tripTodayIsDay(1)), findsOneWidget);

      await tester.tap(find.text(en.tripTodayIsDay(1)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.tripRemoveDate));
      await tester.pumpAndSettle();
      expect(find.text(en.tripChooseStart), findsOneWidget);
    });

    testWidgets('has a list for the bag', (tester) async {
      await app.pump(tester, TripDetailsScreen(trip: draftTrip));
      await letTimePass(tester);
      await tester.tap(find.text(en.packingTitle));
      await tester.pumpAndSettle();
      expect(find.text(en.packingIdeas), findsOneWidget);

      await tester.tap(find.text(en.packingDocuments));
      await tester.pumpAndSettle();
      expect(find.text(en.packingProgress(0, 1)), findsOneWidget);

      await tester.enterText(find.byType(TextField), ' Camera ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(CheckboxListTile, 'Camera'), findsOneWidget);

      // The same thing is not added twice.
      await tester.enterText(find.byType(TextField), 'camera');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(CheckboxListTile, 'Camera'));
      await tester.pumpAndSettle();
      expect(find.text(en.packingProgress(1, 2)), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(find.text(en.packingDone), findsOneWidget);
      await tester.tap(find.text(en.commonUndo));
      await tester.pumpAndSettle();
      final names = tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .map((tile) => (tile.title! as Text).data);
      expect(names, [en.packingDocuments, 'Camera']);
    });

    testWidgets('speaks the language that is chosen later', (tester) async {
      final packed = draftTrip.copyWith(
        companion: const TripCompanion().withPacking([
          PackingItem(en.packingDocuments),
          const PackingItem('Camera'),
        ]),
      );
      final ar = texts('ar');
      await app.pump(tester, TripDetailsScreen(trip: packed), language: 'ar');
      await letTimePass(tester);
      await tester.tap(find.text(ar.packingTitle));
      await tester.pumpAndSettle();
      // Once in the list, and not among the ideas again.
      expect(find.text(ar.packingDocuments), findsOneWidget);
      expect(find.text(en.packingDocuments), findsNothing);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text(ar.packingClothes), findsOneWidget);
    });

    testWidgets('is written as a message to share', (tester) async {
      late BuildContext context;
      await app.pump(
        tester,
        Builder(builder: (c) {
          context = c;
          return const SizedBox();
        }),
      );
      final trip = draftTrip.copyWith(
        companion: const TripCompanion().startingOn(DateTime(2027, 1, 5)),
      );
      expect(
        tripAsText(context, trip),
        'Luxor: 1 day\n'
        'Tue, Jan 5\n'
        'About 900 EGP\n'
        '\n'
        'Day 1 · Tue, Jan 5 · East bank\n'
        '1. Karnak · Morning · 450 EGP',
      );
    });
  });
}
