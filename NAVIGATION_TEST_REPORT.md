# Navigation Test Report: Phase 15

Date: 2026-12-21. Windows 11, Flutter 3.47.7. Every result below was actually run.

## 1. Navigation flow (SCREEN_FLOW.md, unchanged)

```
Splash ─► Language (first run) ─► Surah List ─┬─► Surah Details ◄─► prev/next (replaces current)
                                              ├─► Search ─► Surah Details
                                              └─► Settings ─► Language (change) / About
```

- List rows and search results open a Surah with `openSurah` (`/surah`, push).
- Prev/next inside Details uses `pushReplacementNamed`, so the stack does not grow while reading.
- Back (app-bar button or Android system back) pops one screen.
- The language is one app-wide setting (`SettingsController`, saved in `shared_preferences`), so every screen uses the same language and keeps it after Back.
- The search screen stays in the stack under Details, so its query and results are kept on return.

No new screen or navigation pattern was added.

## 2. Tests

| Behaviour | Test | Result |
|-----------|------|--------|
| List opens Details (all 114) | `data_journeys_test.dart` (so, ar, en) | passed |
| Search result opens the correct Details | `search_navigation_test.dart` (Surah 3), search journeys (1, 36, 114 in each language) | passed |
| App-bar Back: Details → Search (query kept) → List | `search_navigation_test.dart` | passed |
| Android system back (`handlePopRoute`): Details → Search → List | `search_navigation_test.dart` | passed |
| No duplicate screen on a double tap | `search_navigation_test.dart` | passed. The test also passes without the new `openSurah` check, because Flutter's Navigator cancels pointers on push; the check is an extra guard for non-pointer activation |
| Language kept across navigation | `search_navigation_test.dart` (Somali name on Details), journeys (RTL kept on Details in Arabic) | passed |
| Language switch on an open Surah keeps that Surah | `data_journeys_test.dart` (Surah 36) | passed |
| Prev/next and Back keep the list scroll position | `full_index_navigation_test.dart`, `navigation_test.dart` (existing) | passed |
| Arabic RTL on Search and Details | `search_navigation_test.dart`, journeys | passed |

Whole suite: `flutter test`: **1,011 tests, all passed**. `flutter analyze`: no issues. `validate_content`: 0 errors (11 known warnings). `validate_l10n`: 0 errors.

## 3. Browser check (web release build, `ALLOW_UNVERIFIED=true`, browser pane)

Arabic UI:
1. List → Search.
2. Typed «البَقَرَة» (with diacritics): one result, البقرة (2).
3. Cleared, typed "fatixa": one result, الفاتحة (1).
4. Opened it: Details in RTL with the Arabic overview.
5. App-bar Back: returned to Search with "fatixa" and its result still there.

No console errors.

## 4. Not tested

- `flutter test integration_test` on a device: no Android device or emulator. The Windows desktop runner needs Developer Mode, which is off. The same journeys run in `flutter test` (above).
- A physical Android back gesture, and iOS swipe-back (needs a Mac).
