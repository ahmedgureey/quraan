# Unit Test Report: Phase 22

Date: 2026-12-22. Environment: Windows 11, Flutter 3.47.7 / Dart 3.13.5, `flutter test` (flutter_tester, no device).

| Suite | Tests | Result |
|-------|-------|--------|
| `test/unit/` | 144 | **144 passed** |
| `test/data/` | 771 | **771 passed** |

## Checklist coverage

| Area | Where | Status |
|------|-------|--------|
| Surah model parsing, missing fields, invalid JSON, wrong types | `models_test.dart` (18), `validator_test.dart` (35), `local_json_service_test.dart` | Pass |
| JSON loading, missing file, malformed JSON, unsupported schema, number mismatch | `local_json_service_test.dart` | Pass |
| IDs, numbers, ar/so/en names, 114 unique in order | `surah_index_test.dart` (18) | Pass |
| Duplicate IDs | `validator_test.dart` (`DUPLICATE_SURAH_ID/NUMBER`); runtime: **new** BUG-03 test | Pass |
| Search: number, so, ar, en, partial, diacritics, empty, case and spaces | `surah_search_test.dart` (9 + **2 new**) | Pass |
| Settings: language, theme, text size, save/load, invalid values, defaults | `settings_repository_test.dart`, `preferences_storage_test.dart`, `text_scale_test.dart` | Pass |
| Repository: caching (LRU), approval gates, errors | `repository_test.dart` (11), `pilot_content_test.dart` | Pass |
| Data validation | `validator_test.dart`, `translation_validation_test.dart`, `review_record_test.dart` and others | Pass |

## New in Phase 22

- `surah_search_test.dart`: "a leading Surah word is ignored" (BUG-01); "only digits are a Surah number" (BUG-02, BUG-04).
- `local_json_service_test.dart`: "duplicate or out-of-order index entries are rejected" (BUG-03).

The first run of the new search tests failed twice: `Surah 36` (the first version of the BUG-01 fix still checked digits on the original query; corrected) and `۳۶` (which revealed BUG-04). Both pass now.
