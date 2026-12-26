import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/auth/session_manager.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/ai_recommendation_flow_screen.dart';
import 'package:rahhala_app/features/auth/presentation/pages/home_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/signup_page.dart';
import 'package:rahhala_app/features/custom_trip/presentation/pages/custom_trip_flow_screen.dart';
import 'package:rahhala_app/features/home/presentation/pages/place_details_screen.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_store.dart';

import 'features/trips/trip_fakes.dart';
import 'helpers/test_app.dart';
import 'helpers/whole_app.dart';

/// The main tasks from the first tap to the last, on the real app with a
/// sample backend.
void main() {
  final en = texts();
  final ar = texts('ar');

  setUpAll(loadAppFont);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await letTimePass(tester);
    await tester.tap(finder);
    await letTimePass(tester, steps: 8);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  bool isEnabled(WidgetTester tester, String label) =>
      tester
          .widget<FilledButton>(find.ancestor(
            of: find.text(label),
            matching: find.bySubtype<FilledButton>(),
          ))
          .onPressed !=
      null;

  testWidgets('three pages of questions lead to a plan kept on the phone',
      (tester) async {
    final (:api, location: _) = await setUpWholeApp();
    Object? asked;
    api.onCall = (method, path, data) {
      if (path == EndPoints.askGemini) {
        asked = data;
        return {'success': true, 'tripData': samplePlan.toJson()};
      }
      return sampleAnswer(method, path, data);
    };
    await pumpPage(tester, const AIRecommendationFlowScreen());
    await letTimePass(tester, steps: 8);

    expect(isEnabled(tester, en.commonNext), isFalse);
    await tap(tester, find.text(en.tripInfoSelectCountry));
    await tester.enterText(find.byType(TextField), 'croat');
    await letTimePass(tester);
    await tester.tap(find.text('Croatia'));
    await letTimePass(tester, steps: 8);
    await tap(tester, find.byTooltip(en.tripMoreDays));
    await tap(tester, find.text(en.seasonWinter));
    expect(isEnabled(tester, en.commonNext), isTrue);
    await tester.tap(find.text(en.commonNext));
    await letTimePass(tester, steps: 8);

    await tap(tester, find.text(en.tripBudgetFrom10kTo15k));
    await tester.tap(find.text(en.commonNext));
    await letTimePass(tester, steps: 8);

    // Back goes to the question before, with its answer.
    await tester.binding.handlePopRoute();
    await letTimePass(tester, steps: 8);
    expect(isEnabled(tester, en.commonNext), isTrue);
    await tester.tap(find.text(en.commonNext));
    await letTimePass(tester, steps: 8);

    expect(isEnabled(tester, en.tripPlanIt), isFalse);
    await tap(tester, find.text(en.tripInterestNature));
    await tester.tap(find.text(en.tripPlanIt));
    await letTimePass(tester, steps: 12);

    expect(find.text('Karnak'), findsOneWidget);
    final request = (asked! as Map).cast<String, Object?>();
    expect(request['country'], 'Croatia');
    expect(request['Season'], 'winter');
    expect(request['InterestTypes'], ['Nature']);
    final kept = await sl<TripStore>().loadAll();
    expect(kept.single.plan.destination, 'Luxor');
    await leave(tester);
  });

  testWidgets('a trip inside Egypt is asked for by its English name',
      (tester) async {
    final (:api, location: _) = await setUpWholeApp();
    Object? asked;
    api.onCall = (method, path, data) {
      asked = data;
      return {'success': true, 'tripData': samplePlan.toJson()};
    };
    await pumpPage(tester, const CustomTripFlowScreen(), language: 'ar');
    await tap(tester, find.text(ar.customTripSelectGovernorate));
    await tester.scrollUntilVisible(
      find.text('الأقصر'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('الأقصر'));
    await letTimePass(tester, steps: 8);
    await tester.tap(find.text(ar.tripPlanIt));
    await letTimePass(tester, steps: 12);
    expect((asked! as Map)['region'], 'Luxor');
    expect(find.text('Karnak'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('places are found in Arabic letters, by country and by name',
      (tester) async {
    await setUpWholeApp();
    await pumpPage(tester, const HomePage(), language: 'ar');
    await letTimePass(tester, steps: 8);
    expect(find.text('Luxor'), findsOneWidget);
    expect(find.text('Madrid'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'اسبانيا');
    await letTimePass(tester);
    expect(find.text('Madrid'), findsOneWidget);
    expect(find.text('Luxor'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await letTimePass(tester);
    expect(find.text('Madrid'), findsNothing);
    await tester.tap(find.byTooltip(ar.homeClearSearch));
    await letTimePass(tester);
    expect(find.text('Luxor'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('a heart taken away on one tab is gone on the other',
      (tester) async {
    final (:api, location: _) = await setUpWholeApp();
    var isBroken = false;
    api.onCall = (method, path, data) {
      if (path == EndPoints.favouriteByPlaceId('luxor')) {
        if (isBroken) throw StateError('no connection');
        return {'success': true};
      }
      return sampleAnswer(method, path, data);
    };
    AppMessages.localeResolver = () => const Locale('en');
    await pumpPage(tester, const HomePage());
    await letTimePass(tester, steps: 8);
    expect(find.byTooltip(en.placeRemoveFavourite('Luxor')), findsOneWidget);

    await tester.tap(find.text(en.navFavourites));
    await letTimePass(tester, steps: 8);
    await tester.tap(find.byTooltip(en.placeRemoveFavourite('Luxor')));
    await letTimePass(tester, steps: 8);
    expect(find.text(en.favouritesRemoved), findsOneWidget);
    expect(find.text(en.favouritesEmpty), findsOneWidget);

    await tester.tap(find.text(en.commonUndo));
    await letTimePass(tester, steps: 8);
    expect(find.byTooltip(en.placeRemoveFavourite('Luxor')), findsOneWidget);
    expect(
      api.calls
          .where((c) => c.$2 == EndPoints.favouriteByPlaceId('luxor'))
          .map((c) => c.$1),
      ['DELETE', 'POST'],
    );

    // What the server does not accept comes back.
    isBroken = true;
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.byTooltip(en.placeRemoveFavourite('Luxor')));
    await letTimePass(tester, steps: 8);
    expect(find.byTooltip(en.placeRemoveFavourite('Luxor')), findsOneWidget);
    expect(find.text(en.favouritesRemoveFailed), findsOneWidget);
    await leave(tester);
  });

  testWidgets('the heart on the page of a place changes the list behind it',
      (tester) async {
    final (:api, location: _) = await setUpWholeApp();
    var isBroken = false;
    api.onCall = (method, path, data) {
      if (path == EndPoints.favouriteByPlaceId('luxor')) {
        if (isBroken) throw StateError('no connection');
        return {'success': true};
      }
      return sampleAnswer(method, path, data);
    };
    await pumpPage(tester, const HomePage());
    await letTimePass(tester, steps: 8);
    await tester.tap(find.text('Luxor'), warnIfMissed: false);
    await letTimePass(tester, steps: 8);

    // It opens with the heart of the list.
    final page = find.byType(PlaceDetailsScreen);
    Finder heart(String label) =>
        find.descendant(of: page, matching: find.byTooltip(label));
    await tester.tap(heart(en.placeRemoveFavourite('Luxor')));
    await letTimePass(tester, steps: 8);
    expect(heart(en.placeAddFavourite('Luxor')), findsOneWidget);

    isBroken = true;
    await tester.tap(heart(en.placeAddFavourite('Luxor')));
    await letTimePass(tester, steps: 8);
    expect(heart(en.placeAddFavourite('Luxor')), findsOneWidget);
    expect(find.text(en.homeFavouriteError), findsOneWidget);

    await tester.binding.handlePopRoute();
    await letTimePass(tester, steps: 8);
    expect(page, findsNothing);
    expect(find.byTooltip(en.placeAddFavourite('Luxor')), findsOneWidget);
    await leave(tester);
  });

  testWidgets('a deleted trip cannot come back for the next person',
      (tester) async {
    await setUpWholeApp();
    final store = sl<TripStore>() as MemoryTripStore;
    await store.save(Trip.created(
      id: 'local-1',
      plan: samplePlan,
      request: sampleRequest,
      createdAt: DateTime(2026, 12, 26),
    ));
    await pumpPage(tester, const HomePage(initialTab: HomeTab.trips));
    await letTimePass(tester, steps: 8);
    await tap(tester, find.byIcon(Icons.delete_outline_rounded).first);
    expect(find.text(en.commonUndo), findsOneWidget);

    unawaited(sl<SessionManager>().endSession(SessionEndReason.logout));
    await letTimePass(tester, steps: 8);
    expect(find.text(en.commonUndo), findsNothing);
    await leave(tester);
  });

  testWidgets('the keyboard stays closed after a review was sent',
      (tester) async {
    final (:api, location: _) = await setUpWholeApp();
    await pumpPage(
      tester,
      const PlaceDetailsScreen(placeId: 'luxor', isFavourite: false),
    );
    await letTimePass(tester, steps: 8);
    await tap(tester, find.byTooltip(en.ratingGive(4)));
    await tester.enterText(find.byType(TextField), 'Go early');
    await tap(tester, find.text(en.reviewSubmit));
    expect(api.calls.where((call) => call.$1 == 'POST'), isNotEmpty);

    // A page gives the focus back after a dialog, which opened the keyboard.
    await tap(tester, find.byTooltip(en.reviewDeleteTooltip).first);
    await tester.tap(find.text(en.commonCancel));
    await letTimePass(tester, steps: 8);
    expect(tester.testTextInput.isVisible, isFalse);
    await leave(tester);
  });

  testWidgets('a form leads to what is missing and takes a right answer',
      (tester) async {
    await setUpWholeApp(isSignedIn: false);
    await pumpPage(tester, const SignUpPage(), size: smallPhone);
    await letTimePass(tester);
    await tap(
      tester,
      find.widgetWithText(FilledButton, en.authCreateAccount),
    );
    // The first field was above the screen.
    final name = find.widgetWithText(TextFormField, en.authFullNameLabel);
    expect(name.hitTestable(), findsOneWidget);
    expect(find.text(en.validationNameRequired), findsOneWidget);
    expect(find.text(en.validationEmailRequired), findsOneWidget);

    await tester.enterText(name, 'Mo');
    await letTimePass(tester);
    expect(find.text(en.validationNameTooShort), findsOneWidget);
    await tester.enterText(name, 'Mona');
    await letTimePass(tester);
    expect(find.text(en.validationNameTooShort), findsNothing);
    // The others wait for their turn.
    expect(find.text(en.validationEmailRequired), findsOneWidget);
    await leave(tester);
  });

  testWidgets('places nearby need one tap less once the location is allowed',
      (tester) async {
    final (api: _, :location) = await setUpWholeApp();
    await pumpPage(tester, const HomePage(initialTab: HomeTab.nearby));
    await letTimePass(tester, steps: 8);
    expect(find.text(en.nearbyAllowAccess), findsOneWidget);
    expect(find.text('Old Market'), findsNothing);
    await leave(tester);

    location.wasAllowedBefore = true;
    await pumpPage(tester, const HomePage(initialTab: HomeTab.nearby));
    await letTimePass(tester, steps: 8);
    expect(find.text('Old Market'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('a position refused for good leads to the settings',
      (tester) async {
    final (api: _, :location) = await setUpWholeApp();
    location.failure = LocationFailureReason.permissionDeniedForever;
    await pumpPage(tester, const HomePage(initialTab: HomeTab.nearby));
    await letTimePass(tester, steps: 8);
    if (find.text(en.nearbyAllowAccess).evaluate().isNotEmpty) {
      await tester.tap(find.text(en.nearbyAllowAccess));
      await letTimePass(tester, steps: 8);
    }
    await tester.tap(find.text(en.openSettings));
    expect(location.settingsOpened, 1);

    // The traveler allowed it and is back.
    location.failure = null;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await letTimePass(tester, steps: 8);
    expect(find.text('Riverside Café'), findsOneWidget);
    await leave(tester);
  });
}
