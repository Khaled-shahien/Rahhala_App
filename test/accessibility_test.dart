import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/ai_recommendation_flow_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/route_map_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_splash_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';
import 'package:rahhala_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/home_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/login_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/otp_verification_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/reset_password_logged_in_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/signup_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_message.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_cubit.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_state.dart';
import 'package:rahhala_app/features/chatbot/presentation/pages/chat_bot_screen.dart';
import 'package:rahhala_app/features/custom_trip/presentation/pages/custom_trip_flow_screen.dart';
import 'package:rahhala_app/features/home/presentation/pages/place_details_screen.dart';
import 'package:rahhala_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:rahhala_app/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:rahhala_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
import 'package:rahhala_app/features/trip_history/presentation/pages/packing_list_screen.dart';

import 'features/trips/trip_fakes.dart';
import 'helpers/test_app.dart';
import 'helpers/trip_harness.dart';
import 'helpers/whole_app.dart';

final Trip _trip = draftTrip.copyWith(
  companion: const TripCompanion()
      .startingOn(DateTime(2027, 1, 5))
      .withStop(0, 0, isVisited: true)
      .withPacking(const [
    PackingItem('Passport', isPacked: true),
    PackingItem('A very long name of a thing that has to come along'),
  ]),
);

/// Every page of the app, with what it needs around it.
final Map<String, Widget Function()> _pages = {
  'onboarding': () => BlocProvider(
        create: (_) => sl<OnboardingCubit>(),
        child: const OnboardingScreen(),
      ),
  'welcome': () => const WelcomePage(),
  'login': () => const LoginPage(),
  'sign-up': () => const SignUpPage(),
  'forgotten password': () => const ForgotPasswordPage(),
  'code': () => const OtpVerificationPage(email: 'mona@example.com'),
  'new password': () =>
      const ResetPasswordPage(email: 'mona@example.com', otp: '123456'),
  'other password': () => const ResetPasswordLoggedInPage(),
  'places': () => const HomePage(),
  'favourites': () => const HomePage(initialTab: HomeTab.favourites),
  'nearby': () => const HomePage(initialTab: HomeTab.nearby),
  'trips': () => const HomePage(initialTab: HomeTab.trips),
  'profile': () => const HomePage(initialTab: HomeTab.profile),
  'edit profile': () => const EditProfilePage(),
  'place': () => const PlaceDetailsScreen(placeId: 'luxor', isFavourite: false),
  'trip questions': () => const AIRecommendationFlowScreen(),
  'trip inside Egypt': () => const CustomTripFlowScreen(),
  'waiting': () => BlocProvider.value(
        value: sl<TripCreationCubit>()
          ..emit(const TripCreationInProgress(sampleRequest)),
        child: const TripSplashScreen(),
      ),
  'plan': () => TripDetailsScreen(trip: _trip),
  'packing list': () => BlocProvider<TripPlanCubit>(
        create: (_) => sl<TripPlanCubit>(param1: _trip),
        child: const PackingListScreen(),
      ),
  'map of the day': () {
    final stops = _trip.plan.days.first.stops;
    return RouteMapScreen(
      stops: stops,
      route: TripRoute(points: [for (final stop in stops) stop.point]),
    );
  },
  'chat': () => const ChatBotScreen(),
  'conversation': () {
    sl<ChatBotCubit>().emit(ChatBotState(
      messages: [
        ChatMessage(
          role: 'user',
          message: 'أفضل وقت لزيارة سيوة؟',
          timestamp: DateTime(2026, 12, 26, 9),
        ),
        ChatMessage(
          role: 'assistant',
          message: '# Siwa\nGo in **winter**.\n- Salt lakes\n1. Take a coat',
          timestamp: DateTime(2026, 12, 26, 9, 1),
        ),
      ],
      error: 'No connection',
    ));
    return const ChatBotScreen();
  },
};

const Map<String, Widget> _guestPages = {
  'places': HomePage(isGuest: true),
  'favourites': HomePage(isGuest: true, initialTab: HomeTab.favourites),
  'nearby': HomePage(isGuest: true, initialTab: HomeTab.nearby),
  'trips': HomePage(isGuest: true, initialTab: HomeTab.trips),
  'profile': HomePage(isGuest: true, initialTab: HomeTab.profile),
};

void main() {
  setUpAll(loadAppFont);

  /// Checks [page] at its usual size, and its colours with large letters: the
  /// contrast check looks at whole pixels, and thin small letters have none in
  /// their full colour.
  Future<void> check(
    WidgetTester tester,
    Widget Function() page, {
    required String language,
    Brightness brightness = Brightness.light,
  }) async {
    final semantics = tester.ensureSemantics();
    await pumpPage(tester, page(), language: language, brightness: brightness);
    await letTimePass(tester, steps: 8);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await pumpPage(
      tester,
      page(),
      language: language,
      brightness: brightness,
      size: phone * 2,
      textScale: 2,
    );
    await letTimePass(tester, steps: 8);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (name, page) in [
    for (final entry in _pages.entries) (entry.key, entry.value),
  ]) {
    for (final (language, brightness) in [
      ('ar', Brightness.light),
      ('en', Brightness.dark),
    ]) {
      testWidgets('$name can be used by everyone ($language)', (tester) async {
        await setUpWholeApp();
        await check(tester, page, language: language, brightness: brightness);
        await leave(tester);
      });
    }

    testWidgets('$name fits a small phone with large text', (tester) async {
      await setUpWholeApp();
      for (final language in ['ar', 'en']) {
        await pumpPage(
          tester,
          page(),
          language: language,
          size: smallPhone,
          textScale: 2,
        );
        await letTimePass(tester, steps: 8);
        expect(tester.takeException(), isNull, reason: language);
      }
      await leave(tester);
    });
  }

  testWidgets('the names of the tabs stay in one piece', (tester) async {
    await setUpWholeApp();
    for (final (language, label) in [
      for (final (language, l10n) in [('ar', texts('ar')), ('en', texts())])
        for (final label in [
          l10n.navHome,
          l10n.navFavourites,
          l10n.navNearby,
          l10n.navTrips,
          l10n.navProfile,
        ])
          (language, label),
    ]) {
      for (final width in [320.0, 360.0, 411.0]) {
        await pumpPage(
          tester,
          const HomePage(),
          language: language,
          size: Size(width, 640),
          textScale: 2,
        );
        await letTimePass(tester, steps: 8);
        final name = find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: name, matching: find.byType(RichText)),
        );
        expect(
          paragraph.size.height,
          lessThan(paragraph.getMaxIntrinsicHeight(1000) * 1.5),
          reason: '$label $width',
        );
      }
    }
    await leave(tester);
  });

  for (final MapEntry(key: name, value: page) in _guestPages.entries) {
    testWidgets('$name of a guest can be used by everyone', (tester) async {
      await setUpWholeApp(isSignedIn: false);
      await check(tester, () => page, language: 'ar');
      await pumpPage(tester, page, size: smallPhone, textScale: 2);
      await letTimePass(tester, steps: 8);
      expect(tester.takeException(), isNull);
      await leave(tester);
    });
  }
}
