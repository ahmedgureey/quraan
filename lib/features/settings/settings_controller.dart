import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/reminder.dart';
import '../../data/repositories/settings_repository.dart';

/// App-wide settings state. Changes apply immediately in memory, then persist.
///
/// If persisting fails, the in-memory value is kept and [lastSaveFailed] is set
/// so the UI can warn the user (SCREEN_FLOW.md §2.2, §2.6).
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository)
    : _settings = _repository.load(),
      lastReadSurah = ValueNotifier(_repository.loadLastReadSurah()),
      reminderTime = ValueNotifier(_repository.loadReminderTime());

  final SettingsRepository _repository;
  final _random = Random();
  AppSettings _settings;
  bool _lastSaveFailed = false;

  AppSettings get settings => _settings;

  /// The Surah last opened, for "Continue reading". Kept apart from
  /// [settings] so opening a Surah does not rebuild the whole app.
  final ValueNotifier<int?> lastReadSurah;

  /// Time of the daily reminder in minutes after midnight, or null when it
  /// is off. Not part of [settings]: it belongs to this device's own schedule,
  /// so neither a reset nor a backup changes it.
  final ValueNotifier<int?> reminderTime;

  late List<String> _remindersShown = _repository.loadRemindersShown();

  /// One of [reminders] that has not been shown yet. When all have been
  /// shown a new round begins, not with the one shown last. A failed save is
  /// ignored: it only means one may come back early after a restart.
  Future<Reminder> nextReminder(List<Reminder> reminders) async {
    List<Reminder> without(Iterable<String> ids) => [
      for (final r in reminders)
        if (!ids.contains(r.teaching)) r,
    ];
    var left = without(_remindersShown.toSet());
    if (left.isEmpty) {
      left = without(_remindersShown.reversed.take(1));
      if (left.isEmpty) left = reminders;
      _remindersShown = const [];
    }
    final next = left[_random.nextInt(left.length)];
    _remindersShown = [..._remindersShown, next.teaching];
    try {
      await _repository.saveRemindersShown(_remindersShown);
    } on Exception {
      // See above.
    }
    return next;
  }

  Future<bool> setReminderTime(int? minutes) async {
    reminderTime.value = minutes;
    try {
      return await _repository.saveReminderTime(minutes);
    } on Exception {
      return false;
    }
  }

  /// Called when a Surah has loaded. A failed save is ignored: it only
  /// means "Continue reading" points to an older Surah next time.
  Future<void> rememberLastRead(int number) async {
    if (lastReadSurah.value == number) return;
    lastReadSurah.value = number;
    try {
      await _repository.saveLastReadSurah(number);
    } on Exception {
      // Not a setting the user chose; nothing to report.
    }
  }

  /// Forgets the last opened Surah ("Reset reading progress").
  Future<bool> clearLastRead() async {
    lastReadSurah.value = null;
    try {
      return await _repository.clearLastReadSurah();
    } on Exception {
      return false;
    }
  }

  @override
  void dispose() {
    lastReadSurah.dispose();
    reminderTime.dispose();
    super.dispose();
  }

  bool get lastSaveFailed => _lastSaveFailed;

  Future<void> setLanguage(AppLanguage language) => _update(
    _settings.copyWith(language: language),
    () => _repository.saveLanguage(language),
  );

  Future<void> setThemeMode(ThemeMode mode) => _update(
    _settings.copyWith(themeMode: mode),
    () => _repository.saveThemeMode(mode),
  );

  Future<void> setTextScale(double scale) => _update(
    _settings.copyWith(textScale: scale),
    () => _repository.saveTextScale(scale),
  );

  Future<void> setReading(ReadingPreferences reading) => _update(
    _settings.copyWith(reading: reading),
    () => _repository.saveReading(reading),
  );

  /// Restores the default theme, text size and reading options; keeps the
  /// language (D-09).
  Future<void> resetToDefaults() => _update(
    AppSettings(language: _settings.language),
    _repository.resetDisplaySettings,
  );

  /// Takes over the preferences of a backup, or keeps the present ones and
  /// returns false when they cannot be stored. A backup without a language
  /// keeps the present one.
  Future<bool> restore(AppSettings next, int? lastRead) async {
    final before = _settings;
    final beforeRead = lastReadSurah.value;
    final merged = next.copyWith(language: next.language ?? before.language);
    try {
      if (await _repository.saveAll(merged, lastRead)) {
        lastReadSurah.value = lastRead;
        _settings = merged;
        _lastSaveFailed = false;
        notifyListeners();
        return true;
      }
      await _repository.saveAll(before, beforeRead);
    } on Exception {
      try {
        await _repository.saveAll(before, beforeRead);
      } on Exception {
        // The values on screen stay the old ones; the caller reports it.
      }
    }
    return false;
  }

  Future<void> _update(AppSettings next, Future<bool> Function() save) async {
    _settings = next;
    notifyListeners();
    bool saved;
    try {
      saved = await save();
    } on Exception {
      saved = false;
    }
    if (_lastSaveFailed != !saved) {
      _lastSaveFailed = !saved;
      notifyListeners();
    }
  }
}
