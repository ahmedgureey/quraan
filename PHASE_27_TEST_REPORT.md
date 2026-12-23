# Phase 27 Test Report

Date: 2026-12-23. Flutter 3.47.7, Dart 3.13.5, Windows 11.

## 1. Results

| Check | Result |
|-------|--------|
| `flutter analyze` | 0 issues |
| `flutter test` (whole suite, run in five groups) | 1,332 passed, 0 failed |
| `check_data_integrity.dart` | PASSED: 230 files, 0 problems |
| `check_completeness.dart` | PASSED: 0 missing, 7 undecided, 114 not approved |
| ajv 8.20.0 on the 230 files | 0 invalid |
| `validate_content.dart` | 0 errors, 11 warnings |
| `validate_content.dart --production` | **Fails as intended:** 6,982 errors, because nothing is approved by a person |
| `validate_l10n.dart --production` | 0 errors, 0 warnings |
| `content_audit`, `translation_review`, `proofreading` with `--check` | Pass |
| Android debug and release builds | Built |

## 2. New tests

| File | Covers |
|------|--------|
| `test/data/json_schema_test.dart` | Schemas, all files, broken records, the validator |
| `test/data/data_integrity_test.dart` | Each integrity check, completeness |
| `test/unit/user_backup_test.dart` | Backup file, merge, replace, putting data back, opening the storage |
| `test/unit/user_data_test.dart` (added) | Damaged saved data is copied, offered and deleted only by the reader |
| `test/widget/crash_recovery_test.dart` | Damaged index, Surah, metadata and educational files; storage that does not open; a part that cannot be built |
| `test/widget/backup_screen_test.dart` | The backup screen |
| `reading_experience_test.dart`, `responsive_a11y_test.dart`, `offline_mode_test.dart`, `security_guard_test.dart` (added) | Idle limit, guidelines, offline journey, stored keys, policy and file screen |

Search, navigation, reading, languages and offline use are covered by the existing suite, which was run in full.

## 3. Existing tests that changed

| Test | Why |
|------|-----|
| Index with duplicate or misplaced Surahs (BUG-03) | Was: the whole index is refused. Now: each Surah once, in order, and the problem is reported |
| Teaching search with a missing file | Was: search fails. Now: the others are searched and the missing one is named. Total failure and Retry are still tested |
| Error text for a damaged Surah | New wording |
| `user_data_test.dart` | New loading method |
| Design showcase opens from Settings | Its tap missed the row, which has the same text as the page, so it passed without opening anything. It now scrolls to the row and checks |

Bugs found and fixed: BUG-06 to BUG-10 in BUG_TRACKING_REPORT.md.

## 4. Not tested

- Any phone, emulator or simulator; any Android or iOS version.
- iOS build and code (no Mac).
- The real file screens, TalkBack, VoiceOver, physical keyboards, battery use.
- `integration_test/` has still never run on a device.
- The new Somali and Arabic interface texts need a native reader.
