# UI/UX Test Report: Phase 17

Date: 2026-12-21. Windows 11, Flutter 3.47.7. Every result below was actually run.

## 1. Results

| Command | Result |
|---------|--------|
| `flutter test` (whole suite) | **1,035 / 1,035 passed** (1,029 after Phase 16, plus 6 new in `ui_polish_test.dart`) |
| `flutter test test/widget/ui_polish_test.dart` | 6 / 6 passed |
| `flutter test tool/screenshots/capture_screens_test.dart` | 24 / 24 passed; the 36 PNGs match the committed files |
| `flutter analyze` | No issues found |
| `dart run scripts/validate_l10n.dart` | 0 errors, 0 warnings |
| `dart run scripts/validate_content.dart` | 0 errors, 11 known warnings (unchanged) |
| On-device run | **Not run**: no Android device or emulator; Windows desktop needs Developer Mode |

## 2. New tests (`test/widget/ui_polish_test.dart`)

| Test | Checks |
|------|--------|
| Teaching number on the title baseline (so, ar, en) | The index "1." and the title's first line share the alphabetic baseline (±1 px). **Verified to fail** with the old fixed offset |
| Details title on scroll | No Surah name in the app bar at the top; it appears after scrolling down and goes away again at the top |
| Next button (en, ar dark) | Next is the shared `AppSecondaryButton`; the arrow is after the label in LTR and before it in RTL; no rendering errors |

One test was written and then **removed**: "Search hint fits on one line". Widget tests render text with the Ahem test font, whose wide square glyphs do not match real line breaks. The hint was checked with real fonts in the screenshots instead (`so_light_4_search_empty.png`).

## 3. Existing coverage that still passes

- **All screens in so/ar/en, light and dark, OS text 1.0 and 2.0, 320 dp:** `screens_matrix_test.dart` and the component overflow matrix (`expectNoOverflowEverywhere`). No overflow or rendering errors.
- **Arabic RTL:** localization, settings, search and details tests.
- **Text-size setting:** `settings_reading_test.dart` (reading size on Surah content only, persistence, clamp).
- **Navigation and search:** `search_navigation_test.dart`, `navigation_test.dart`, `full_index_navigation_test.dart`, data journeys over all 114 Surahs × 3 languages.
- **Colour contrast:** `color_contrast_test.dart`. Colours were not changed.

## 4. Visual review

- **Browser** (web release build, 375×812): every screen in English light, Arabic dark and Somali light. This is where the problems in UI_UX_AUDIT_REPORT.md were found.
- **Screenshots** with the real fonts (393×852, 1.5×), in `docs/screenshots/phase17/`:
  - `so_{light,dark}_{1_list, 2_details_top, 3_details_teachings, 4_search_empty, 4_search_results, 5_settings, 6_about}.png`
  - `ar_*` and `en_*`: list, details (top and teachings) and search, light and dark
  - `{light,dark}_0_language_first_run.png`
- **Checked in the screenshots:**
  - Arabic numbers on the baseline;
  - the app bar shows the name only after scrolling;
  - the Somali hint on one line;
  - the same selected style for language and theme in dark mode.

## 5. Not tested / remaining

- Real Android and iOS rendering (fonts, Arabic line height on each platform, R-04).
- Small (320 dp) and large (412 dp+) phones were covered by the automated overflow tests only, not by screenshots. Detailed responsive and accessibility validation is Phase 18.
- Shadows are off in Flutter's test renderer. The design is flat and dialogs are the only elevated surface, so the screenshots do not show dialog shadows.
