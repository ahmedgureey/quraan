# Settings Test Report: Phase 16

Date: 2026-12-21. Windows 11, Flutter 3.47.7. Every result below was actually run.

## 1. Results

| Command | Result |
|---------|--------|
| `flutter test test/unit/preferences_storage_test.dart test/widget/settings_reading_test.dart` | 18 / 18 passed |
| `flutter test` (whole suite) | **1,029 / 1,029 passed** (1,011 after Phase 15, plus 18 new) |
| `flutter analyze` | No issues found |
| `dart run scripts/validate_l10n.dart` | 0 errors, 0 warnings |
| `dart run scripts/validate_content.dart` | 0 errors, 11 known warnings (unchanged) |
| `flutter test integration_test -d windows` | **Not run**: Windows Developer Mode is off; no Android device or emulator |

## 2. Coverage

| Requirement | Test | What is checked |
|-------------|------|-----------------|
| Change language | `settings_reading_test` | en → ar → so from Settings: screen title and section labels change at once |
| Language persists | `settings_reading_test` (restart) | After a restart, Arabic is still selected and the list is RTL |
| Light and Dark | `settings_reading_test` | Theme brightness changes on tap |
| System default | `settings_reading_test` | Follows the device: dark, then light, without a restart |
| Theme persists | `settings_reading_test` (restart) | Dark after a restart, and the Somali language unchanged |
| Increase and decrease size | `settings_reading_test` | + + → 130 %, − → 115 %; the preview scale follows; Settings labels keep 1.0 |
| Size persists | `settings_reading_test` (restart) | 115 % after a restart |
| Size applies to Surah content, not navigation | `settings_reading_test` | At 160 %: Details content 1.6, app bar and list 1.0 |
| OS scale × reading size, clamped | `settings_reading_test` | OS 1.5 × 1.6: UI 1.5, content 2.0 (clamp), Arabic RTL, no overflow |
| Reset | `settings_reading_test`, `preferences_storage_test` | Cancel keeps; Reset → System default and 100 %, language kept, persisted |
| Invalid or missing values | `preferences_storage_test`, `settings_repository_test` | Missing, unknown, between steps, **wrong type**, integer size |
| Language change keeps other settings | `preferences_storage_test` | Theme and size unchanged after a language change |
| Arabic RTL | `settings_reading_test`, existing localization tests | Settings, list and details are RTL |
| Responsive Settings | `settings_reading_test` | so/ar/en × 320 dp and 393 dp × OS text 2.0 × dark: scrolled to the end, no overflow |
| Existing features | whole suite | Search, navigation, data journeys and gates all pass |

`settings_reading_test` simulates a restart by reading back what `shared_preferences` saved and starting the app again with only those values.

## 3. Browser check (web release build, `ALLOW_UNVERIFIED=true`, 375×812)

1. Reload: Arabic was kept from earlier use.
2. Settings in Arabic: layout RTL, A− on the start side.
3. Dark theme selected; size raised to 130 %. Only the preview sentence grew.
4. Reload: dark theme and Arabic still set.
5. Al-Fatihah: content at 130 %, app bar title at normal size.
6. Reset → confirmation dialog in Arabic → System default and 100 %, Arabic kept.

No console errors.

## 4. Not tested

- On a real Android or iOS device, including the device's own dark-mode switch and font-size setting.
- With TalkBack or VoiceOver. Semantics are covered by widget tests only.
