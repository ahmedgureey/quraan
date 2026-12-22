# Performance Test Report: Phase 20

Date: 2026-12-22. Windows 11 Pro, Flutter 3.47.7. Every result below was actually run.

## 1. Results

| Command | Result |
|---------|--------|
| `flutter test` (whole suite) | **1,075 / 1,075 passed** (1,071 after Phase 19, plus 4 new) |
| `flutter test test/widget/performance_test.dart` | 4 / 4 passed |
| `flutter test tool/screenshots/` | 33 / 33 passed: Phase 17 and 18 screenshots unchanged pixel for pixel |
| `flutter analyze` | No issues found |
| `dart run scripts/validate_l10n.dart --production` | 0 errors, 0 warnings |
| `dart run scripts/validate_content.dart` | 0 errors, 11 known warnings |
| `tool/perf/benchmark.dart` (AOT) | See §3 |
| Device, DevTools, profile or release build | **Not run** (no device; Android builds must run in the owner's terminal) |

## 2. New tests (`test/widget/performance_test.dart`)

| Test | Guards |
|------|--------|
| Themes built once per language and brightness | P1. **Fails without the cache** (checked) |
| A text-size step rebuilds fewer than 1,000 widgets (measured 475; 2,207 without the cache) | P1. **Fails without the cache** (checked) |
| Lists build only what is on screen; Al-Baqarah opens with fewer than 20 teachings built and scrolls to the end | P2 |
| Full journey with the leak tracker | Memory. The tracker was checked to fail on a deliberate leak |

## 3. Data layer after the change

These ran as an AOT snapshot, because Windows Smart App Control started blocking newly compiled `.exe` files during this phase. The code measured was not changed (the search index only moved file).

| Measurement | Result (3 runs) |
|-------------|-----------------|
| Index decode + parse | 1.1–1.2 ms |
| One Surah file, median | 0.47–0.50 ms |
| Largest file, `jsonDecode` only | 0.7–1.4 ms |
| Search index build | 0.5–0.9 ms |
| 7 keystrokes, all searches | 0.21–0.29 ms |
| One search | 0.02–0.06 ms |

These are slightly higher than the `.exe` baseline. The runner differs and the machine is noisy, but every value stays far below one frame.

## 4. Regression coverage (all passing)

- All 114 Surahs open in so/ar/en: `data_journeys_test.dart`.
- Search in three languages, including diacritics: `search_navigation_test.dart`, `offline_mode_test.dart`.
- RTL, language, theme and reading size: `localization_test.dart`, `settings_reading_test.dart`.
- Overflow matrix, a11y guidelines and landscape: `screens_matrix_test.dart`, `responsive_a11y_test.dart`.
- Offline with the network blocked: `offline_mode_test.dart`.

Tests changed because Details is now lazy: `content_states`, `language_approval_gate`, `navigation`, `pilot_reading`, `responsive_a11y`, `screens_matrix`, `ui_polish` and `data_journeys`. They now scroll to content below the fold before checking it. No expectation was weakened.

## 5. Not measured

- Cold and warm startup time on a phone.
- Frame times while scrolling in profile mode (jank).
- Memory on a device.
- App size: the last release APK is 18.6 MB (arm64, 2026-12-01). It was not rebuilt in this phase. To check size:

```
flutter build apk --release --analyze-size
```
