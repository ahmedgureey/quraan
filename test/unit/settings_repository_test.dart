import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/data/models/app_settings.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SettingsRepository> _repo([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(values);
  return SettingsRepository(await SharedPreferences.getInstance());
}

void main() {
  test('defaults when nothing is stored', () async {
    final settings = (await _repo()).load();
    expect(settings, const AppSettings());
    expect(settings.hasChosenLanguage, isFalse);
  });

  test('invalid stored values fall back to defaults', () async {
    final settings = (await _repo({
      PrefKeys.languageCode: 'fr',
      PrefKeys.themeMode: 'neon',
      PrefKeys.textScale: 9.0,
    })).load();
    expect(settings, const AppSettings());
  });

  test('saved values round-trip', () async {
    final repo = await _repo();
    await repo.saveLanguage(AppLanguage.ar);
    await repo.saveThemeMode(ThemeMode.dark);
    await repo.saveTextScale(1.3);
    expect(
      repo.load(),
      const AppSettings(
        language: AppLanguage.ar,
        themeMode: ThemeMode.dark,
        textScale: 1.3,
      ),
    );
  });

  test('controller updates state, notifies and persists', () async {
    final repo = await _repo();
    final controller = SettingsController(repo);
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.setLanguage(AppLanguage.so);

    expect(controller.settings.language, AppLanguage.so);
    expect(notified, greaterThan(0));
    expect(controller.lastSaveFailed, isFalse);
    expect(repo.load().language, AppLanguage.so);
  });
}
