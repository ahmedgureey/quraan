# Search Test Report: Phase 15

Date: 2026-12-21. Windows 11, Flutter 3.47.7. Every result below was actually run.

## 1. Results

| Command | Result |
|---------|--------|
| `flutter test test/unit/surah_search_test.dart` | 9 / 9 passed |
| `flutter test test/widget/search_navigation_test.dart` | 7 / 7 passed |
| `flutter test test/widget/data_journeys_test.dart` (includes the search journeys) | 7 / 7 passed |
| `flutter test` (whole suite) | see §4 |
| `flutter analyze` | No issues found |
| `dart run scripts/validate_l10n.dart` | 0 errors, 0 warnings |
| `flutter test integration_test -d windows` | **Not run**: Windows Developer Mode is off (plugin symlinks); no Android device or emulator |

## 2. Coverage

| Requirement | Test | Cases |
|-------------|------|-------|
| Search by number | unit, widget, journeys | `2`, ` 114 `, `١١٢`; 0 and 115 give nothing; every Surah 1–114 by number in all three languages |
| Somali name | unit, widget | `Al-Faatixah`, `faatixa`, `BAQAR`, `Aali-Cimraan`, `cimraan`, `Yaa-Siin`; every Somali name (journey) |
| Arabic name | unit, widget | `البقرة`, `بقره`, `الاخلاص`, `النسا`, `يس`; every Arabic name (journey) |
| English name | unit, widget | `Al-Fatihah`, `"  al   fatihah "`, `Ali 'Imran`, `nisa`, `ikhlas`, `"  KAWTHAR "`; every English name (journey) |
| Partial names | unit, widget | `b`, `baqa`, `nisa`, `imran` |
| Arabic diacritics | unit, widget | `البَقَرَة`, `الْكَوْثَر`, tatweel `ـالفاتحـة`; `سبأ`/`سبا`, `المؤمنون`/`المومنون` |
| Somali/English spelling variants | unit | `fatixa`, `imraan`, `Maaidah` |
| Ranking | unit | `nas` → 110, 114 first; `baqarah` → 2 first |
| Empty results | unit, widget | `qqqzz`, empty and punctuation-only queries; the "No results" state shows the query |
| Clear button | widget | Clears the query, restores the hint state, button disappears |
| Results in the app language | widget | English UI shows "Ali 'Imran"; Arabic UI shows الإخلاص |
| RTL | widget, journeys | Search screen and details are RTL in Arabic |
| Offline | all | The index is built from the bundled `surah_index.json`; `offline_guard_test.dart` confirms no network code or packages |

## 3. Browser check

See NAVIGATION_TEST_REPORT.md §3.

## 4. Whole suite

`flutter test`: **1,011 tests, all passed** (992 after Phase 14, plus 19 new).
