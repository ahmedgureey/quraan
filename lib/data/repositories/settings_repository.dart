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
      reading: _loadReading(),
    );
  }

  ReadingPreferences _loadReading() {
    const defaults = ReadingPreferences();
    final lineHeight = _read<num>(PrefKeys.lineHeight)?.toDouble();
    return ReadingPreferences(
      arabicFont:
          ArabicFont.values.asNameMap()[_read<String>(PrefKeys.arabicFont)] ??
          defaults.arabicFont,
      lineHeight: kLineHeightSteps.contains(lineHeight)
          ? lineHeight!
          : defaults.lineHeight,
      focusMode: _read<bool>(PrefKeys.focusMode) ?? defaults.focusMode,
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

  /// Minutes after midnight (0–1439), or null when the reminder is off.
  int? loadReminderTime() {
    final minutes = _read<int>(PrefKeys.reminderTime);
    return minutes != null && minutes >= 0 && minutes < 24 * 60
        ? minutes
        : null;
  }

  /// IDs of the reminders already shown; empty when missing or unreadable.
  List<String> loadRemindersShown() => [
    ...?_read<List<Object?>>(PrefKeys.remindersShown)?.whereType<String>(),
  ];

  Future<bool> saveRemindersShown(List<String> ids) =>
      _prefs.setStringList(PrefKeys.remindersShown, ids);

  Future<bool> saveReminderTime(int? minutes) => minutes == null
      ? _prefs.remove(PrefKeys.reminderTime)
      : _prefs.setInt(PrefKeys.reminderTime, minutes);

  /// Returns `false` if the platform failed to persist the value.
  Future<bool> saveLanguage(AppLanguage language) =>
      _prefs.setString(PrefKeys.languageCode, language.code);

  Future<bool> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(PrefKeys.themeMode, mode.name);

  Future<bool> saveTextScale(double scale) =>
      _prefs.setDouble(PrefKeys.textScale, scale);

  Future<bool> saveReading(ReadingPreferences reading) async {
    final saved = await Future.wait([
      _prefs.setString(PrefKeys.arabicFont, reading.arabicFont.name),
      _prefs.setDouble(PrefKeys.lineHeight, reading.lineHeight),
      _prefs.setBool(PrefKeys.focusMode, reading.focusMode),
    ]);
    return saved.every((s) => s);
  }

  /// Stores every setting and the last read Surah (restoring a backup).
  /// Stops at the first value that cannot be stored.
  Future<bool> saveAll(AppSettings settings, int? lastRead) async =>
      (settings.language == null || await saveLanguage(settings.language!)) &&
      await saveThemeMode(settings.themeMode) &&
      await saveTextScale(settings.textScale) &&
      await saveReading(settings.reading) &&
      (lastRead == null
          ? await clearLastReadSurah()
          : await saveLastReadSurah(lastRead));

  /// Removes the saved theme, text size and reading options so they fall
  /// back to defaults.
  /// The language is kept (resetting it would show the first-run welcome again).
  Future<bool> resetDisplaySettings() async {
    final removed = await Future.wait([
      for (final key in const [
        PrefKeys.themeMode,
        PrefKeys.textScale,
        PrefKeys.arabicFont,
        PrefKeys.lineHeight,
        PrefKeys.focusMode,
      ])
        _prefs.remove(key),
    ]);
    return removed.every((r) => r);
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
