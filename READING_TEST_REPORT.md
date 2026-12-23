# Reading Test Report (Phase 25)

Date: 2026-12-23, Windows, Flutter 3.47.7. Everything below was run on the final code unless noted.

## Results

| Check | Result |
|-------|--------|
| `flutter analyze` | 0 issues |
| Unit and data tests | 959 passed |
| Widget tests (without data journeys) | 244 passed |
| `data_journeys_test.dart`: all 114 Surahs opened in so, ar, en | 7 passed |
| **Total** | **1,210 passed, 0 failed** |
| `validate_content.dart` | 0 errors, 11 known warnings |
| `validate_l10n.dart --production` | 0 errors, 0 warnings |
| Android debug APK | Built, including the new Kotlin code; the last Dart fix (BUG-05) and test/doc edits came after it |
| Screenshots | 32 new in `docs/screenshots/phase25/`; phases 17, 18 and 24 regenerated |

No file in `assets/data/` or `content/` changed.

## New tests

- `test/unit/arabic_fonts_test.dart` (16): character coverage, joining, marks, embedding permission.
- `test/widget/reading_experience_test.dart` (35): see below.
- Extended: `preferences_storage_test.dart`, `security_guard_test.dart`, `font_assets_test.dart`.

| Requirement | Covered by |
|-------------|-----------|
| Focus mode | Enter, hide and show the bar, exit by button and Escape, place kept, notice kept, screen-reader behaviour |
| Line height, width, font | Applied at once, limits, only reading text affected, place kept |
| Keep screen on | On and off with the option, page, covering page, app background and return; unsupported device |
| Back to top | Appears only when useful; jumps with reduced motion |
| Persistence | Restart, damaged values, reset |
| Light/dark, text scaling, screen sizes | 320×640, 640×320, 1280×800 with OS text 2.0× and in-app 1.6× |
| Accessibility | Target size, labels, contrast, semantics |

## Problems found and fixed

- The focus-mode bar stayed after the first downward scroll.
- The Close button of the options sheet scrolled away, and the sheet was too low in landscape.
- "Narrow" ignored the in-app text size.
- BUG-05: a rebuild requested during layout on some Surahs (BUG_TRACKING_REPORT.md).

## Not tested

- Any phone, tablet or emulator, so also not the real effect of "Keep screen on".
- iOS: the Swift code was not compiled (no Mac).
- TalkBack, VoiceOver.
- A manual run of this phase in a browser.
- Review of the new Somali and Arabic interface texts by native speakers.
