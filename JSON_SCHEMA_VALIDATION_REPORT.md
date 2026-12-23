# JSON Schema Validation Report: Phase 27

Date: 2026-12-23

## 1. Schemas

JSON Schema draft 2020-12, in `schemas/` (development files, not bundled in the app). They describe the existing format; no content file and no `schemaVersion` changed.

| File | Describes |
|------|-----------|
| `common.schema.json` | Shared parts: texts in three languages, references, verification and translation records, review events |
| `surah.schema.json` | `surahs/NNN.json` |
| `education.schema.json` | `education/NNN.json` |
| `surah_index.schema.json`, `metadata.schema.json` | The two single files |

- Every object is closed: an unknown field is an error.
- Conditions are included: a `pending` Surah has no text; an approval needs a reviewer, a date and the approved version; a draft may not carry them.
- Classifications are closed lists: command and prohibition types, `nature`, report grades, statuses, the four Tafsir sources.

## 2. Validator

`lib/data/validators/json_schema.dart` is our own small validator, because a package would need approval. It supports the keywords the schemas use and **throws on any other keyword or unknown reference**, so a rule can never be skipped silently. It is used by `scripts/check_data_integrity.dart` and the tests, not at run time: the app keeps its strict parsers.

## 3. Results

| Check | Result |
|-------|--------|
| Our validator on all 230 files (114 Surahs, 114 educational, index, metadata) | 0 errors |
| Independent validator (ajv 8.20.0, run locally, not a project dependency) on the same files | 0 invalid |
| Allowed values equal the Dart enums | Pass (test) |
| 19 ways of breaking a Surah record, 4 for educational records | All rejected, at the right field |

Tests: `test/data/json_schema_test.dart`.

## 4. Limits

A schema looks at one file at a time. Rules across files (verse numbers against verse counts, index against files, content fingerprints) stay in `surah_validator.dart` and the integrity checker.
