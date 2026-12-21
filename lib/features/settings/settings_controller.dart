import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/settings_repository.dart';

/// App-wide settings state. Changes apply immediately in memory, then persist.
///
/// If persisting fails, the in-memory value is kept and [lastSaveFailed] is set
/// so the UI can warn the user (SCREEN_FLOW.md §2.2, §2.6).
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository) : _settings = _repository.load();

  final SettingsRepository _repository;
  AppSettings _settings;
  bool _lastSaveFailed = false;

  AppSettings get settings => _settings;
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

  /// Restores the default theme and text size; keeps the language (D-09).
  Future<void> resetToDefaults() => _update(
    AppSettings(language: _settings.language),
    _repository.resetDisplaySettings,
  );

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
