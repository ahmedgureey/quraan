# JSON Validation Report

Phase 14, 2026-12-21. Validation of the 114 bundled Surah files, `surah_index.json` and `metadata.json`. All output below comes from commands actually run on this date.

## 1. Commands and results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` (development) | **PASSED**: 0 errors, 11 warnings (7 `EMPTY_SECTION_UNDECLARED`, 4 `SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` (release gate) | **FAILED, as required**: 5,222 errors (`NOT_VERIFIED` 4,869, `TRANSLATION_NOT_APPROVED` 342, `EMPTY_SECTION_UNDECLARED` 7, `SOURCE_EDITION` 4) |
| `dart run scripts/validate_l10n.dart` | PASSED: 0 errors, 0 warnings |
| `dart run scripts/proofreading.dart --check`, `translation_review.dart --check`, `content_audit.dart --check` | Records complete; documents up to date |

The production failure is the approval gate working: every Surah is `draft` and every language `translated` (AI-assisted, not reviewed by a person). Structural validity is **not** religious verification, and translation completion is **not** translation approval.

## 2. What is validated (all 114 Surahs)

Each failure names the file and field, e.g. `ERROR NOT_VERIFIED surahs/001.json.verification: status is draft`.

| Requirement (Phase 14 §11) | Code(s) | State |
|---|---|---|
| Exactly 114 unique Surah IDs, numbers 1–114 | `INCOMPLETE_COLLECTION`, `DUPLICATE_SURAH_ID`, `DUPLICATE_SURAH_NUMBER`, `INVALID_SURAH_NUMBER` | Pass |
| Correct order | `SURAH_ORDER`, `TEACHING_ORDER` | Pass |
| Unique file names; files match the index | `INVALID_PATH`, `MISSING_FILE`, `ORPHAN_FILE`, `ID_MISMATCH`, `INDEX_MISMATCH` | Pass |
| Required metadata (names, revelation, ayah count) | `MISSING_FIELD`, `INVALID_FIELD`, `AYAH_TOTAL` (6,236) | Pass |
| All three languages present | `MISSING_TRANSLATION`, `UNTRANSLATED_TEXT`, `LANGUAGES` | Pass |
| Overview fields; teaching structure | `MISSING_FIELD`, `TOO_MANY_ITEMS`, `MISSING_VERSES`, `MISSING_REFERENCES` | Pass |
| Stable, unique teaching IDs | `INVALID_TEACHING_ID`, `DUPLICATE_TEACHING_ID`, `DUPLICATE_TEACHING` | Pass (872 teachings: 484 commands, 388 prohibitions) |
| Valid classifications | `INVALID_CLASSIFICATION`, `INVALID_NATURE` | Pass |
| Valid Quran references | `INVALID_VERSE_REF` (against the index ayah counts) | Pass |
| Valid Tafsir references | `UNKNOWN_SOURCE`, `MISSING_SOURCE`, `UNTRACEABLE_REFERENCE`, `PLACEHOLDER_SOURCE` | Pass. `SOURCE_EDITION` warns that editions are not yet confirmed (B-03) |
| Content version consistency | `INCONSISTENT_VERSION`, `APPROVAL_OUTDATED`, `APPROVAL_INVALIDATED`, `TRANSLATION_SOURCE_CHANGED` | Pass (0 stale translation links) |
| Approval status consistency | `STATUS_MISMATCH`, `STATUS_HISTORY_MISMATCH`, `TRANSLATION_STATUS`, `SELF_APPROVAL`, `INVALID_REVIEWER_ID` | Pass (no approval is claimed anywhere) |
| Production approval | `NOT_VERIFIED`, `TRANSLATION_NOT_APPROVED`, `UNVERIFIED_ITEM`, `UNVERIFIED_REFERENCE` | **Fails: nothing is approved yet** |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` (heavy diacritics) + `tool/research/verse_overlap.dart 4` | Pass. The overlap tool reports only the fixed term list in 005-p06 (recorded in Phase 13); it cannot see verses that the cached Tafsir does not quote |
| Text integrity | `TEXT_INTEGRITY` (control, zero-width, bidi characters), `TEXT_TYPOGRAPHY`, `PLACEHOLDER_TEXT` | Pass: 0 |
| Invalid JSON | `INVALID_JSON` | Pass |

## 3. Runtime handling of bad data (app side)

The app does not rely on the CLI alone. Parsing is strict, and every problem becomes a typed error with the file and field path. The screen then shows a localized error with Retry, and no made-up content. Covered by tests (`test/data/local_json_service_test.dart`, `models_test.dart`, `repository_test.dart`):
- missing file;
- malformed JSON;
- missing field;
- wrong type;
- unknown enum value;
- unsupported schema version;
- a file whose number or ID does not match its index entry;
- an unverified Surah in a release build;
- an unapproved language (`test/widget/language_approval_gate_test.dart`).

## 4. Open warnings

- `EMPTY_SECTION_UNDECLARED` (7): one section of 094, 097, 104, 106, 109, 110 and 111 is empty and not declared empty by a reviewer, so the app shows "In preparation" for it, not "no items". Only a reviewer may declare a section empty.
- `SOURCE_EDITION` (4): the exact printed editions of the four Tafsir works are not chosen yet (B-03).
