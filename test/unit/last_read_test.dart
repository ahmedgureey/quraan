import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// "Continue reading": the last opened Surah, stored on the device.
void main() {
  Future<SettingsRepository> repo(Map<String, Object> prefs) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(prefs);
    return SettingsRepository(await SharedPreferences.getInstance());
  }

  test('nothing saved: no last-read Surah', () async {
    expect((await repo({})).loadLastReadSurah(), isNull);
  });

  test('invalid saved values are ignored, never thrown', () async {
    for (final Object bad in [0, 115, -3, 'x', 2.5, true]) {
      final r = await repo({PrefKeys.lastReadSurah: bad});
      expect(r.loadLastReadSurah(), isNull, reason: '$bad');
    }
  });

  test(
    'saved and read back; the controller notifies once per change',
    () async {
      final r = await repo({PrefKeys.lastReadSurah: 18});
      final c = SettingsController(r);
      addTearDown(c.dispose);
      expect(c.lastReadSurah.value, 18);

      var notified = 0;
      c.lastReadSurah.addListener(() => notified++);
      await c.rememberLastRead(36);
      await c.rememberLastRead(36);
      expect(notified, 1);
      expect(r.loadLastReadSurah(), 36);
      // Opening a Surah is not a settings change: no app-wide rebuild.
      var settingsNotified = 0;
      c.addListener(() => settingsNotified++);
      await c.rememberLastRead(2);
      expect(settingsNotified, 0);
    },
  );

  test('reset settings keeps the last-read Surah', () async {
    final r = await repo({PrefKeys.lastReadSurah: 36});
    final c = SettingsController(r);
    addTearDown(c.dispose);
    await c.resetToDefaults();
    expect(r.loadLastReadSurah(), 36);
  });
}
