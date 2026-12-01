import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/app_settings.dart';

/// Reads and writes [AppSettings] in local key-value storage.
///
/// Invalid or unknown stored values fall back to defaults (DATA_MODEL.md §10).
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  AppSettings load() {
    return AppSettings(
      language: AppLanguage.fromCode(_prefs.getString(PrefKeys.languageCode)),
      themeMode: _parseThemeMode(_prefs.getString(PrefKeys.themeMode)),
      textScale: _parseTextScale(_prefs.getDouble(PrefKeys.textScale)),
    );
  }

  /// Returns `false` if the platform failed to persist the value.
  Future<bool> saveLanguage(AppLanguage language) =>
      _prefs.setString(PrefKeys.languageCode, language.code);

  Future<bool> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(PrefKeys.themeMode, mode.name);

  Future<bool> saveTextScale(double scale) =>
      _prefs.setDouble(PrefKeys.textScale, scale);

  static ThemeMode _parseThemeMode(String? value) {
    for (final mode in ThemeMode.values) {
      if (mode.name == value) return mode;
    }
    return ThemeMode.system;
  }

  static double _parseTextScale(double? value) =>
      value != null && kTextScaleSteps.contains(value) ? value : 1.0;
}
