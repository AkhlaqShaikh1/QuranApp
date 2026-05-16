import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';

class SettingsProvider extends ChangeNotifier {
  final SharedPreferences _prefs;

  SettingsProvider(this._prefs);

  ThemeMode get themeMode {
    final value = _prefs.getString(AppConstants.themeKey) ?? 'system';
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    String value;
    switch (mode) {
      case ThemeMode.light:
        value = 'light';
      case ThemeMode.dark:
        value = 'dark';
      case ThemeMode.system:
        value = 'system';
    }
    await _prefs.setString(AppConstants.themeKey, value);
    notifyListeners();
  }

  double get brightnessLevel {
    return _prefs.getDouble(AppConstants.brightnessKey) ?? 0.5;
  }

  Future<void> setBrightnessLevel(double level) async {
    await _prefs.setDouble(AppConstants.brightnessKey, level);
    notifyListeners();
  }
}
