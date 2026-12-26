import 'package:country_picker/country_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rahhala_app/core/crash/app_error_reporter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_locale_controller.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/routing/app_router.dart';
import 'package:rahhala_app/core/theme/app_theme.dart';
import 'package:rahhala_app/core/theme/status_bar.dart';
import 'package:rahhala_app/core/theme/theme_controller.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/western_digits.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/presentation/widgets/trip_ready_listener.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// Entry point of the Rahhala travel application
void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Route every uncaught error to the logger and crash reporter. These are
  // installed first so failures during startup are captured too.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppErrorReporter.record(
      'Uncaught Flutter framework error',
      error: details.exception,
      stackTrace: details.stack,
      fatal: true,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppErrorReporter.record(
      'Uncaught asynchronous error',
      error: error,
      stackTrace: stackTrace,
      fatal: true,
    );
    return true;
  };

  useWesternDigitsInDates();
  // Initialize dependency injection
  await setupServiceLocator();
  await sl<AppLocaleController>().initialize();
  await sl<AppThemeController>().initialize();
  // Run the application
  runApp(const RahhalaApp());
}

/// Main application widget that bootstraps the entire app
class RahhalaApp extends StatelessWidget {
  /// Creates a RahhalaApp widget
  const RahhalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = sl<AppLocaleController>();
    final themeController = sl<AppThemeController>();
    return ListenableBuilder(
      listenable: Listenable.merge([localeController, themeController]),
      builder: (context, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: appMessengerKey,
          onGenerateTitle: (context) => context.l10n.appTitle,
          routerConfig: AppRouter.router,
          locale: localeController.locale,
          supportedLocales: AppLocaleController.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            CountryLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supportedLocales) {
            if (locale == null) {
              return AppLocaleController.fallbackLocale;
            }

            for (final supportedLocale in supportedLocales) {
              if (supportedLocale.languageCode == locale.languageCode) {
                return supportedLocale;
              }
            }

            return AppLocaleController.fallbackLocale;
          },
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeController.themeMode,
          builder: (context, child) => TripReadyListener(
            cubit: sl<TripCreationCubit>(),
            navigatorKey: AppRouter.router.routerDelegate.navigatorKey,
            // For the pages without an app bar, which would otherwise keep
            // the clock of the page before them.
            child: AnnotatedRegion(
              value: statusBarOn(Theme.of(context).brightness),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
