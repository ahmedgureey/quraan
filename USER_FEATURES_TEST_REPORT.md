# User Features Test Report: Phase 24

Run on 2026-12-22, Windows, Flutter 3.47.7.

## Results

| Check | Result |
|-------|--------|
| `flutter analyze` | 0 issues |
| `flutter test` (unit and data; widget in three groups) | 941 + 61 + 88 + 67 = **1,157 passed** |
| `validate_l10n --production` | 0 errors, 0 warnings |
| `validate_content` | 0 errors, 11 known warnings (undeclared empty sections) |
| Screenshot runs | 35 passed; images regenerated and 5 of the 12 new ones looked at |
| Android debug APK | Built; Kotlin compiles |
| Browser (local web build, Somali) | Favorite and reading position kept after a reload, random Surah and library opened, no console errors |

## New tests

`test/unit/user_data_test.dart`, `test/widget/user_features_test.dart` and one new journey in `offline_mode_test.dart`.

| Area | Covered |
|------|---------|
| Favorites, bookmarks | Add, no duplicates, remove, Undo, order, number and name in so/ar/en, open, restart |
| Recently viewed | Order, no duplicates, limit, clear, restart |
| Reading position | Same place after a restart, same teaching at larger text, reset, start again after the end |
| Notes | Somali, Arabic and English text unchanged after a restart; edit, delete, own Surah only, unsaved warning |
| Sharing | All 114 Surahs × 3 languages refused; approved **test fixture** shares only the chosen sections, word for word with sources; an unapproved language is refused; clipboard fallback |
| Navigation | Number and name, language kept, no previous at 1, no next at 114 |
| Random | Range 1–114 and a uniformity test over 228,000 draws |
| Storage | Missing, damaged and wrong-type values; failed writes |
| Layout, accessibility | Library, note editor, menu and dialogs in so/ar/en at 320×640 and 640×320 with 2.0× text, and 393×852 light and dark |
| Offline | Favorite, bookmark, note, share dialog and random with network blocked |

Two existing tests were updated for intended changes: the keyboard order on the Surah list (two new buttons) and the list of stored keys.

One parallel run of the widget tests did not finish: a test file failed to load while four test processes were copying the same tool file. That group was run again by itself and passed; the numbers above use that run.

## Not tested

- Any phone or emulator, and `integration_test/`.
- The real Android and iOS share screens. The tests replace the native side.
- iOS: the Swift code has not been compiled.
- Release build of this phase.
- Sharing a real Surah: none is approved.
- Quality of the new Somali and Arabic interface text (needs a native reader).
