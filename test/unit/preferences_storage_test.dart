import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/data/models/app_settings.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phase 16: preference storage edge cases (see also settings_repository_test).
Future<SettingsRepository> _repo([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(values);
  return SettingsRepository(await SharedPreferences.getInstance());
}

void main() {
  test(
    'values of the wrong type fall back to defaults without throwing',
    () async {
      final settings = (await _repo({
        PrefKeys.languageCode: 7,
        PrefKeys.themeMode: true,
        PrefKeys.textScale: 'large',
      })).load();
      expect(settings, const AppSettings());
    },
  );

  test('a whole-number text size is read as a double', () async {
    expect((await _repo({PrefKeys.textScale: 1})).load().textScale, 1.0);
  });

  test('a text size between steps falls back to the default', () async {
    expect((await _repo({PrefKeys.textScale: 1.2})).load().textScale, 1.0);
  });

  test('reading preferences: round-trip, and each bad value alone falls '
      'back', () async {
    final repo = await _repo();
    const chosen = ReadingPreferences(
      arabicFont: ArabicFont.amiri,
      lineHeight: 1.3,
      width: ReadingWidth.wide,
      focusMode: true,
      keepAwake: true,
    );
    expect(await repo.saveReading(chosen), isTrue);
    expect(repo.load().reading, chosen);

    final damaged = await _repo({
      PrefKeys.arabicFont: 'comic',
      PrefKeys.lineHeight: 7.5,
      PrefKeys.readingWidth: 3,
      PrefKeys.focusMode: 'yes',
      PrefKeys.keepAwake: true,
    });
    expect(damaged.load().reading, const ReadingPreferences(keepAwake: true));
  });

  test('changing the language keeps theme and text size', () async {
    final repo = await _repo({
      PrefKeys.languageCode: 'so',
      PrefKeys.themeMode: 'dark',
      PrefKeys.textScale: 1.3,
    });
    await SettingsController(repo).setLanguage(AppLanguage.ar);
    expect(
      repo.load(),
      const AppSettings(
        language: AppLanguage.ar,
        themeMode: ThemeMode.dark,
        textScale: 1.3,
      ),
    );
  });

  test('reset restores theme and text size and keeps the language', () async {
    final repo = await _repo({
      PrefKeys.languageCode: 'en',
      PrefKeys.themeMode: 'light',
      PrefKeys.textScale: 1.6,
      PrefKeys.lineHeight: 1.5,
      PrefKeys.arabicFont: 'sans',
      PrefKeys.readingWidth: 'wide',
      PrefKeys.focusMode: true,
      PrefKeys.keepAwake: true,
    });
    final controller = SettingsController(repo);
    await controller.resetToDefaults();
    const expected = AppSettings(language: AppLanguage.en);
    expect(controller.settings, expected);
    expect(repo.load(), expected); // persisted, survives a restart
    expect(controller.lastSaveFailed, isFalse);
  });
}
