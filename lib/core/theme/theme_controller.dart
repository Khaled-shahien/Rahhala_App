import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether the app is light, dark or as the phone is set.
class AppThemeController extends ChangeNotifier {
  /// Holds true for dark and false for light. Without it the app follows the
  /// phone, as in every earlier version.
  static const String _themeKey = 'isDarkMode';
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = switch (prefs.getBool(_themeKey)) {
      true => ThemeMode.dark,
      false => ThemeMode.light,
      null => ThemeMode.system,
    };
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (mode == ThemeMode.system) {
      await prefs.remove(_themeKey);
    } else {
      await prefs.setBool(_themeKey, mode == ThemeMode.dark);
    }
  }
}
