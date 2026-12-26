import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_cubit.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_service.dart';
import 'package:rahhala_app/core/update/app_update_service.dart';
import 'package:rahhala_app/features/splash/presentation/pages/splash_screen.dart';

import '../helpers/test_app.dart';

class _Service extends Mock implements AppBootstrapService {}

class _Updates extends Mock implements AppUpdateService {}

void main() {
  final en = texts();
  late _Updates updates;

  setUpAll(loadAppFont);

  Future<void> start(WidgetTester tester, AppUpdateStatus status) async {
    final service = _Service();
    updates = _Updates();
    when(service.initialize).thenAnswer(
      (_) async => const BootstrapResult(
        destination: BootstrapDestination.home,
        hasCompletedOnboarding: true,
        isAuthenticated: true,
      ),
    );
    when(updates.check).thenAnswer((_) async => status);
    await pumpPage(
      tester,
      BlocProvider(
        create: (_) => AppBootstrapCubit(
          service: service,
          updates: updates,
          minimumSplashDuration: Duration.zero,
        )..initialize(),
        child: const SplashScreen(),
      ),
      size: smallPhone,
      textScale: 2,
    );
    await letTimePass(tester);
    expect(tester.takeException(), isNull);
  }

  testWidgets('maintenance can be asked about again', (tester) async {
    await start(
      tester,
      const AppUpdateStatus(
        requirement: AppUpdateRequirement.maintenance,
        message: 'Back at 6 pm',
      ),
    );
    expect(find.text(en.maintenanceTitle), findsOneWidget);
    expect(find.text('Back at 6 pm'), findsOneWidget);
    await tester.ensureVisible(find.text(en.commonTryAgain));
    await tester.tap(find.text(en.commonTryAgain));
    await letTimePass(tester);
    verify(updates.check).called(2);
  });

  testWidgets('an old version leads to the store, only when it is known',
      (tester) async {
    for (final (url, buttons) in [
      ('https://play.google.com/store/apps/details?id=com.rahhala.app', 1),
      ('javascript:alert(1)', 0),
      (null, 0),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await start(
        tester,
        AppUpdateStatus(
          requirement: AppUpdateRequirement.updateRequired,
          storeUrl: url,
        ),
      );
      expect(find.text(en.updateRequiredTitle), findsOneWidget);
      expect(find.text(en.updateNow), findsNWidgets(buttons));
    }
  });
}
