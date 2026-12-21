# Phase 18 Test Report

Date: 2026-12-21. Windows 11, Flutter 3.47.7. Every result below was actually run.

## 1. Results

| Command | Result |
|---------|--------|
| `flutter test` (whole suite) | **1,065 / 1,065 passed** (1,035 after Phase 17, plus 30 new) |
| `flutter test test/widget/responsive_a11y_test.dart` | 30 / 30 passed |
| `flutter test tool/screenshots/` | 33 / 33 passed (Phase 17 goldens unchanged; Phase 18 goldens generated) |
| `flutter analyze` | No issues found |
| `dart run scripts/validate_l10n.dart --production` | 0 errors, 0 warnings |
| `dart run scripts/validate_content.dart` | 0 errors, 11 known warnings (unchanged) |
| Device or emulator run | **Not run** (DEVICE_COMPATIBILITY_REPORT.md) |

## 2. New tests (`test/widget/responsive_a11y_test.dart`)

| Group | Tests | Checks |
|-------|-------|--------|
| Accessibility guidelines | 7 | 48 dp / 44 pt targets, labelled targets, text contrast, on list, details (top and teachings), search (empty and results), settings (top and bottom): so/ar/en × light/dark, plus the first-run screen |
| Sizes and orientation | 13 | 640×320 at 2.0×, 915×412, 800×1280, 1280×800 at 2.0× × so/ar/en: every screen, details to the end, and the reset dialog; first-run in landscape at 2.0× |
| Wide screens | 1 | Rows and teachings at most 640 dp wide on 1280 dp |
| Safe areas | 2 | Notch and home indicator; landscape cutouts (RTL) |
| Keyboard | 2 | so and ar: the field stays above a 300 dp keyboard; results and the empty state fit |
| Screen reader | 3 | Details order and nodes (header, heading, overview, teaching, references button); Settings radio options, labelled slider, one title header, reset button; list rows are buttons with both names |
| Focus | 1 | Tab order (Search, Settings, first row), then Enter opens the Surah |
| Mixed direction | 1 | An Arabic name inside an LTR row renders RTL; Arabic UI accepts a Latin query; an Arabic query with diacritics finds Al-Baqarah |

The regression for R1 was seen first: the dialog overflowed by 3 px at 640×320, 2.0×, Somali, before the fix.

## 3. Updated test

`components_test.dart`: "LanguageOptionTile exposes selected state" is now "is a radio option (checked state)" (A6).

## 4. Existing coverage still passing

- Overflow matrix (320 dp × 2.0× × all languages and themes).
- Text-size tests (`settings_reading_test.dart`, `text_scale_test.dart`): reading size together with OS scale, clamp 0.85–2.0.
- Arabic RTL in the localization, search and details tests.
- Contrast (`color_contrast_test.dart`).
- Data journeys over all 114 Surahs × 3 languages.

## 5. Acceptance criteria

| # | Criterion | Status |
|---|-----------|--------|
| 1 | Small, standard and large phones | ✅ in widget tests; ❌ not on a device |
| 2 | No overflow | ✅ every tested size (R1 fixed) |
| 3 | Arabic RTL | ✅ tests and screenshots |
| 4 | Somali and English LTR | ✅ |
| 5 | System font scaling | ✅ 2.0× everywhere, with the reading size |
| 6 | Screen-reader semantics | ✅ tree fixed and tested; ❌ not with real TalkBack/VoiceOver |
| 7 | Touch targets | ✅ guidelines pass on every screen |
| 8 | Safe areas and keyboard | ✅ simulated insets |
| 9 | Automated tests pass | ✅ 1,065 |
| 10 | Limitations documented | ✅ DEVICE_COMPATIBILITY_REPORT.md |
