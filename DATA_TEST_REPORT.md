# Data Test Report: Phase 14

Date: 2026-12-21. Every result below is from a command actually run on this date, on Windows 11, Flutter 3.47.7.

## 1. Results

| Command | Result |
|---------|--------|
| `flutter analyze` | No issues found |
| `flutter test` (unit + widget + content) | **992 tests, all passed** (982 before Phase 14, plus 10 new) |
| `dart run scripts/validate_content.dart` | 0 errors, 11 warnings: PASSED |
| `dart run scripts/validate_content.dart --production` | FAILED, as required (nothing approved; JSON_VALIDATION_REPORT.md) |
| `dart run scripts/validate_l10n.dart` | 0 errors, 0 warnings |
| `flutter test integration_test -d windows` | **Not run**: the Windows build stopped with "Building with plugins requires symlink support. Please enable Developer Mode". No Android device or emulator is connected; iOS needs a Mac |
| Same journeys in flutter_tester (`test/widget/data_journeys_test.dart`) | 4 / 4 passed |
| Browser preview (web release build, `ALLOW_UNVERIFIED=true`) | First-run language screen, then Somali; search "112", opened Al-Ikhlaas: header, Arabic name, draft notice and overview shown; no console errors |

## 2. Coverage by Phase 14 requirement

| Requirement | Tests |
|-------------|-------|
| JSON parsing, models | `test/data/models_test.dart`, `surah_index_test.dart` |
| Data source | `test/data/local_json_service_test.dart` (missing file, malformed JSON, mismatched Surah, real assets) |
| Repository, caching, gates | `test/data/repository_test.dart` (LRU, shared loads, Retry after failure, release gate), `test/widget/language_approval_gate_test.dart` (per-language gate) **new** |
| Content validation | `test/data/validator_test.dart`, `translation_validation_test.dart`, `content_hash_test.dart`, `review_record_test.dart`, `proofreading_test.dart`, `content_audit_test.dart`, `translation_review_test.dart` |
| Error handling | `local_json_service_test.dart`, `models_test.dart` (missing field, wrong type, unknown value, unsupported schema), `content_states_test.dart` (error view and Retry) |
| Surah list | `full_index_navigation_test.dart`, `navigation_test.dart`, `screens_matrix_test.dart` |
| Surah details, empty sections, long content | `pilot_reading_test.dart`, `content_states_test.dart`, `screens_matrix_test.dart` (Al-Baqarah at 320 dp, 2.0×) |
| Loading and error states | `content_states_test.dart`, `components_test.dart` |
| Language switching | `localization_test.dart`, `data_journeys_test.dart` (switch on open Surah 36: same Surah, only the new language's text) **new** |
| Arabic RTL | `app_locales_test.dart`, `localization_test.dart`, `screens_matrix_test.dart`, `data_journeys_test.dart` (114 Surahs in RTL) **new** |
| Opening every Surah, correct file, three sections, Back | `data_journeys_test.dart`: 114 Surahs × so/ar/en; each shows its own file's overview and the badge for its number, scrolls to Commands and Prohibitions, no error or overflow, Back returns to the list **new** |
| Offline | `offline_guard_test.dart` (no network APIs, packages or database; assets bundled; release manifest has no INTERNET **new**; no orphan files **new**) |

## 3. New tests in Phase 14 (10)

- `language_approval_gate_test.dart`: 4 tests.
- `data_journeys_test.dart`: 4 tests (so, ar, en, language switch).
- `offline_guard_test.dart`: 2 tests.

`integration_test/app_test.dart` now holds 5 tests (launch, the three language journeys, language switch). They are written, analyze cleanly and share their code with the widget journeys, but have **not been run on a device**.

## 4. Not tested

- Android and iOS devices: none available. On-device rendering of Arabic fonts (R-04) is still unchecked.
- Screen readers.
- A real store build with approved content: no approved content exists.
