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
      language: AppLanguage.fromCode(_read<String>(PrefKeys.languageCode)),
      themeMode: _parseThemeMode(_read<String>(PrefKeys.themeMode)),
      textScale: _parseTextScale(_read<num>(PrefKeys.textScale)?.toDouble()),
    );
  }

  /// The stored value, or `null` if it is missing or of another type.
  /// (`getString`/`getDouble` throw on a wrong type, which would stop the
  /// app from starting.)
  T? _read<T>(String key) {
    final value = _prefs.get(key);
    return value is T ? value : null;
  }

  /// The Surah last opened (1–114), or null if none or invalid.
  int? loadLastReadSurah() {
    final number = _read<int>(PrefKeys.lastReadSurah);
    return number != null && number >= 1 && number <= kSurahCount
        ? number
        : null;
  }

  Future<bool> saveLastReadSurah(int number) =>
      _prefs.setInt(PrefKeys.lastReadSurah, number);

  Future<bool> clearLastReadSurah() => _prefs.remove(PrefKeys.lastReadSurah);

  /// Returns `false` if the platform failed to persist the value.
  Future<bool> saveLanguage(AppLanguage language) =>
      _prefs.setString(PrefKeys.languageCode, language.code);

  Future<bool> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(PrefKeys.themeMode, mode.name);

  Future<bool> saveTextScale(double scale) =>
      _prefs.setDouble(PrefKeys.textScale, scale);

  /// Removes the saved theme and text size so they fall back to defaults.
  /// The language is kept (resetting it would reopen first-run selection).
  Future<bool> resetDisplaySettings() async {
    final theme = await _prefs.remove(PrefKeys.themeMode);
    final scale = await _prefs.remove(PrefKeys.textScale);
    return theme && scale;
  }

  static ThemeMode _parseThemeMode(String? value) {
    for (final mode in ThemeMode.values) {
      if (mode.name == value) return mode;
    }
    return ThemeMode.system;
  }

  static double _parseTextScale(double? value) =>
      value != null && kTextScaleSteps.contains(value) ? value : 1.0;
}
