import 'dart:async';
import 'dart:io';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/theme/app_theme.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

const Size smallPhone = Size(320, 640);
const Size phone = Size(390, 844);
const Size tablet = Size(840, 1180);

/// Loads the font of the app. The one of the test framework is much wider,
/// so texts would break in other places.
Future<void> loadAppFont() async {
  final font = FontLoader(AppTheme.fontFamily);
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    font.addFont(rootBundle.load('assets/fonts/Cairo-$weight.ttf'));
  }
  await font.load();
}

/// The texts of the app in [language].
AppLocalizations texts([String language = 'en']) =>
    lookupAppLocalizations(Locale(language));

/// Leaves every picture and map tile loading, so that pages can be tested
/// without a network.
class _PendingHttp extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _PendingClient();
}

class _PendingClient extends Fake implements HttpClient {
  @override
  set autoUncompress(bool value) {}

  @override
  set userAgent(String? value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) =>
      Completer<HttpClientRequest>().future;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => getUrl(url);

  @override
  void close({bool force = false}) {}
}

/// Shows [home] as the app does: with its theme, font and languages.
Future<void> pumpPage(
  WidgetTester tester,
  Widget home, {
  String language = 'en',
  Size size = phone,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  GlobalKey<NavigatorState>? navigatorKey,
  Widget Function(Widget child)? wrap,
}) async {
  AppMessages.localeResolver = () => Locale(language);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  HttpOverrides.global = _PendingHttp();
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await tester.pumpWidget(
    MaterialApp(
      // Another language rebuilds the whole app.
      key: ValueKey((language, brightness)),
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: appMessengerKey,
      debugShowCheckedModeBanner: false,
      theme: brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        CountryLocalizations.delegate,
        ...AppLocalizations.localizationsDelegates,
      ],
      builder: (_, child) => wrap == null ? child! : wrap(child!),
      home: home,
    ),
  );
  await tester.pump();
}

/// Shows a part of a page.
Future<void> pumpPart(
  WidgetTester tester,
  Widget child, {
  String language = 'en',
  Size size = phone,
  double textScale = 1,
}) =>
    pumpPage(
      tester,
      Scaffold(body: SingleChildScrollView(child: child)),
      language: language,
      size: size,
      textScale: textScale,
    );

/// Lets animations and answers go on for a while. Some pages have a motion
/// that never ends, so `pumpAndSettle` would wait for ever.
Future<void> letTimePass(WidgetTester tester, {int steps = 6}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
