# Data Integration Report: Phase 14 (Offline JSON Data Integration)

Date: 2026-12-21.

> **Approval gate result: 0 of 114 Surahs are approved.** Every Surah is `draft` and every language `translated` (AI-assisted). No human reviewer exists yet (B-01). The integration is complete and tested, but in a release (store) build the app shows **no religious text**: every Surah is listed as "In preparation". Drafts are visible only in development builds, with a "not yet reviewed" notice. No content was changed, approved or exposed as production-ready in this phase.

Architecture: [OFFLINE_DATA_ARCHITECTURE.md](OFFLINE_DATA_ARCHITECTURE.md). Validation: [JSON_VALIDATION_REPORT.md](JSON_VALIDATION_REPORT.md). Tests: [DATA_TEST_REPORT.md](DATA_TEST_REPORT.md).

## 1. Audit of the existing project

| Area | Found | Decision |
|------|-------|----------|
| Asset structure | `assets/data/{metadata.json, surah_index.json, surahs/001–114.json}`, registered in `pubspec.yaml` | Kept. The index already serves as the content manifest (OFFLINE_DATA_ARCHITECTURE.md §2) |
| Models | Typed, immutable, strict `fromJson` with field paths (Surah, Teaching, TafsirReference, VerseRange, LocalizedText, Verification, TranslationRecord) | Kept |
| Data source | `LocalJsonService` (asset bundle, `jsonDecode`, typed errors, number/ID check) | Kept |
| Repository | `JsonSurahRepository`: cached index, LRU of 8 Surahs, Surah-level verification gate | Extended (gate 2, §2) |
| Validation | 70+ validator codes, development and `--production` modes | Kept. It already covers every Phase 14 §11 item (JSON_VALIDATION_REPORT.md §2) |
| Surah list, details, search, RTL, language persistence | Working since Phases 4–7, connected to the real JSON since Phase 9 | Kept, re-tested over all 114 Surahs |
| Gap found | A verified Surah would have been shown in **all** languages in a release build, even if only some translations were approved | **Fixed** (§2) |
| Gap found | The integration test only checked that the app launches | **Extended** (§3) |

Nothing that worked was rebuilt.

## 2. Code changes

- **Per-language approval gate.**
  - Added `SurahRepository.languageApproved(surah, language)`. It is true in development builds, for pending Surahs, or when that language's translation record is `approved`.
  - The details screen uses it for the overview and both teaching sections. A language that is not approved shows "Not yet available in this language" (localized) and is never replaced by another language.
  - Surah names remain visible: they are index metadata from Tanzil and Quran.com, not religious text.
- **Tracker.** CONTENT_PRODUCTION_TRACKER.md has a new summary row: how many Surahs a release build shows, per language (now so 0 · ar 0 · en 0).

## 3. Test changes

| File | What |
|------|------|
| `test/widget/language_approval_gate_test.dart` (new) | Repository gate per language; an unapproved language shows the unavailable notice in all three sections; an approved language of the same Surah is shown; development builds show all |
| `test/helpers/data_journeys.dart` (new) | Shared journeys over the real JSON: open all 114 Surahs in a language, and switch language on an open Surah |
| `test/widget/data_journeys_test.dart` (new) | Runs those journeys in `flutter test`: so, ar, en and the language switch |
| `integration_test/app_test.dart` | Now runs the same journeys on a device, plus the launch test |
| `test/unit/offline_guard_test.dart` | The release Android manifest has no INTERNET permission; every bundled Surah file is in the index |

## 4. Integration status

| Item | Status |
|------|--------|
| Surahs integrated (bundled, parsed, opened in tests) | 114 / 114 |
| Surahs approved for production | **0 / 114** |
| JSON files | 116 (114 Surah files, `surah_index.json`, `metadata.json`) |
| Somali | Connected: names, overview, 872 teachings. Not approved |
| Arabic | Connected, RTL. Not approved |
| English | Connected. Not approved |
| Surah list | 114 rows in Quran order, localized name, Arabic name, revelation and ayah count; in a release build "In preparation" rows |
| Surah details | Overview, Commands and guidance, Prohibitions and warnings, with verse numbers and Tafsir references; no verse text; empty sections say "In preparation" (7 sections in 094, 097, 104, 106, 109, 110, 111) |
| Language switch | UI, names and all teaching text switch; the open Surah and route stay (tested on Surah 36) |
| Offline | No network code, no network dependency; release manifest has no INTERNET permission; all content bundled |

## 5. Arabic RTL

- Tested in `data_journeys_test.dart`: all 114 Surahs open in Arabic with `Directionality` RTL on the list and the details screen.
- Tested in earlier suites: the screen matrix (320 dp, 2.0×, light and dark) and the pending-Surah RTL test.
- Checked by eye in the browser preview in Phase 13 (alignment, Arabic punctuation, digits in Arabic, diacritics, ﷺ, Noto Naskh Arabic, mirrored back arrow; dark, 320 dp, 160%). Phase 14 did not change any layout.
- No string is ever reversed by hand; direction comes from the locale.

## 6. Outstanding

1. **Content approval (B-01):** qualified language reviewers and a scholar must review all 114 Surahs. Until then a release build shows no religious text, by design.
2. **On-device integration run:** no Android device or emulator here. The Windows desktop runner failed to build because Developer Mode is off (plugin symlinks), so `flutter test integration_test -d windows` did not run. The same journeys passed in `flutter test`.
3. Tafsir editions (B-03), package ID and app name (B-02), and iOS (needs a Mac, R-06).
4. Seven sections are empty and not declared empty by a reviewer, and four Tafsir editions are not recorded (validator warnings).

## 7. Completion

Phase 14's engineering is complete: data layer, gates, validation, tests and documentation. Of the acceptance criteria, "All 114 Surah JSON files are integrated **where approved**" means 0 integrated for production, because none is approved. The integration test was run in flutter_tester, not on a device. Phase 15 has not been started.
