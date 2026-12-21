# Offline Test Report: Phase 19

Date: 2026-12-21.

## 1. Test environment (actual)

- Windows 11 Pro, Flutter 3.47.7, Dart 3.13.5.
- `flutter test` (flutter_tester, headless) for unit and widget tests.
- Browser pane: web release build at `localhost:8080`, used to log requests (web is not a supported target).
- **No Android emulator** (`flutter emulators`: no AVD images), **no Android device** (no `adb`), **no iOS** (needs macOS), Windows desktop `integration_test` blocked (Developer Mode off).

## 2. Results

| Command | Result |
|---------|--------|
| `flutter test` (whole suite) | **1,071 / 1,071 passed** (1,065 after Phase 18, plus 3 offline-mode and 3 guard tests) |
| `flutter test test/widget/offline_mode_test.dart` | 3 / 3 passed, with **0 network attempts** recorded |
| `flutter test test/unit/offline_guard_test.dart` | 12 / 12 passed |
| `flutter analyze` | No issues found |
| `dart run scripts/validate_l10n.dart --production` | 0 errors, 0 warnings |
| `dart run scripts/validate_content.dart` | 0 errors, 11 known warnings |
| Web build request log | Only `localhost` for app assets; CDN requests from the Flutter web engine (W1) |
| Device / emulator with Wi-Fi and data off | **Not run** (no device) |
| Offline restart test (steps 1–7 of the prompt) | **Not run on a device.** Simulated: see §3 |

## 3. What the offline-mode test does

`test/widget/offline_mode_test.dart` replaces `HttpOverrides` and `IOOverrides`. Any `HttpClient`, socket or connect attempt is recorded and throws. The teardown fails the test if anything was recorded.

A sanity test proves the blockers catch a direct `HttpClient()` and `Socket.connect`.

The journey, with everything blocked:
1. **Startup** from nothing: splash, then the language screen. Choose Somali, then the list.
2. **Search**:
   - number `36`;
   - Somali `Yaa-Siin`, `Ikhlaas`;
   - English `Ya-Sin`, `Ikhlas`;
   - Arabic `يس`, `البقرة`, and with diacritics `الْبَقَرَة`;
   - partial `Baqa`.
   
   Then open result 112.
3. **Details:** no error view; overview, commands and prohibitions sections present; references shown.
4. **System back** (`handlePopRoute`, the Android back button path): details → search → list.
5. **Settings:** dark theme, larger text, Arabic (RTL applied).
6. **Restart:**
   - read what was saved (`ar`, `dark`, text > 100%);
   - tear the app down and start a new app from those values;
   - no language screen; RTL and dark are applied; a Surah opens.
7. Light and System default themes.

A second test lists all 114 Surahs (checkpoints 1, 57, 114) in so, ar and en.

**Limits:**
- The test proves that the Dart code makes no connection in these journeys.
- It does not prove what the OS, the engine or the platform plugins do on a device.
- The restart uses the test's in-memory preference store, not real disk storage.

## 4. Existing tests that cover the rest of the checklist

| Checklist item | Test |
|----------------|------|
| Local JSON loading; all 114 load and match the index | `test/data/local_json_service_test.dart` (real assets) |
| Missing file / invalid JSON / wrong schema | `local_json_service_test.dart`: `ContentNotFoundException`, `ContentFormatException`, `UnsupportedSchemaException` |
| Every Surah opens in every language | `test/widget/data_journeys_test.dart` (114 × 3) |
| Search in three languages | `search_navigation_test.dart`, `surah_search_test.dart`, `offline_guard_test.dart` |
| Preferences load, save, wrong-type values | `preferences_storage_test.dart`, `settings_repository_test.dart` |
| Theme, language, text size | `settings_reading_test.dart`, `localization_test.dart`, `navigation_test.dart` |

## 5. Not verified

- A real Android or iOS device or emulator with Wi-Fi and mobile data off.
- Real persistence across a full app kill and a device reboot.
- Device logs (logcat / Console) for failed connections.
- A rebuilt release APK's merged manifest (last checked build is from 2026-12-01).

Device steps for the owner (OFFLINE_AUDIT_REPORT.md §4 and DEVICE_COMPATIBILITY_REPORT.md):

```
flutter test integration_test -d <device>
```

After that, turn on airplane mode, force-stop the app, reopen it, and repeat after a reboot.
