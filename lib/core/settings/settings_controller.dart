import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the user's theme and language choices and saves them when storage
/// is available. A null [locale] means "follow the device".
class SettingsController extends ChangeNotifier {
  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'locale_code';

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _themeMode = switch (prefs.get(_themeModeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      _locale = switch (prefs.get(_localeKey)) {
        'en' => const Locale('en'),
        'es' => const Locale('es'),
        _ => null,
      };
    } catch (_) {
      // The app can open with system defaults when storage is blocked.
    }
    notifyListeners();
  }

  Future<bool> setThemeMode(ThemeMode mode) {
    if (mode != _themeMode) {
      _themeMode = mode;
      notifyListeners();
    }
    return _write(_themeModeKey, mode.name);
  }

  /// Pass null to follow the device language.
  Future<bool> setLocale(Locale? locale) {
    if (locale != _locale) {
      _locale = locale;
      notifyListeners();
    }
    return _write(_localeKey, locale?.languageCode ?? '');
  }

  Future<bool> _write(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(key, value);
    } catch (_) {
      return false;
    }
  }
}
