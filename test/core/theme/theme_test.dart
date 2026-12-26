import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/theme/app_theme.dart';
import 'package:rahhala_app/core/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final light = math.max(a.computeLuminance(), b.computeLuminance());
  final dark = math.min(a.computeLuminance(), b.computeLuminance());
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test('texts are readable in the $name theme', () {
      final c = theme.colorScheme;
      for (final (text, ground) in [
        (c.onSurface, c.surface),
        (c.onSurfaceVariant, c.surface),
        (c.onSurfaceVariant, c.surfaceContainerLow),
        (c.onSurfaceVariant, c.surfaceContainerHigh),
        (c.primary, c.surface),
        (c.primary, c.surfaceContainerLow),
        (c.onPrimary, c.primary),
        (c.onPrimaryContainer, c.primaryContainer),
        (c.error, c.surface),
        (c.onError, c.error),
        (c.onInverseSurface, c.inverseSurface),
      ]) {
        expect(_contrast(text, ground), greaterThanOrEqualTo(4.5),
            reason: '$text on $ground');
      }
    });
  }

  group('the choice of light or dark', () {
    Future<AppThemeController> start() async {
      final controller = AppThemeController();
      await controller.initialize();
      return controller;
    }

    test('follows the phone until somebody chooses', () async {
      SharedPreferences.setMockInitialValues({});
      expect((await start()).themeMode, ThemeMode.system);
    });

    test('of the previous version is kept', () async {
      SharedPreferences.setMockInitialValues({'isDarkMode': true});
      expect((await start()).themeMode, ThemeMode.dark);
      SharedPreferences.setMockInitialValues({'isDarkMode': false});
      expect((await start()).themeMode, ThemeMode.light);
    });

    test('is still there after a restart, also back to the phone', () async {
      SharedPreferences.setMockInitialValues({});
      await (await start()).setThemeMode(ThemeMode.dark);
      final next = await start();
      expect(next.themeMode, ThemeMode.dark);
      await next.setThemeMode(ThemeMode.system);
      expect((await start()).themeMode, ThemeMode.system);
    });
  });
}
