# DATA_MODEL — Hanuunka Quraanka

> Status: **Implemented in Phase 5, extended in Phase 6** (schema version **1**, full 114-Surah index). Last updated: 2026-12-02.
> Code: `lib/data/` (models, service, repository, validator) · Content: `assets/data/` · Validator CLI: `scripts/validate_content.dart`.
> Examples below are **structure only, not religious content**.

## 1. Storage overview

| Data | Format | Location | Loaded |
|------|--------|----------|--------|
| Dataset metadata and Tafsir source register | JSON | `assets/data/metadata.json` | lazily, when a reference is first shown |
| Surah index (list, search, availability) | JSON | `assets/data/surah_index.json` | at start-up (small) |
| Per-Surah content | JSON, one file per Surah | `assets/data/surahs/001.json` … `114.json` | on demand, LRU-cached |
| UI strings | ARB (gen-l10n) | `lib/core/localization/arb/app_{so,ar,en}.arb` | compiled in |
| User settings | key-value | `shared_preferences` | at start-up |

- **No database of any kind** (no SQLite, Hive, Isar, ObjectBox), no backend, no remote fetching (CLAUDE.md §1). A static test (`test/unit/offline_guard_test.dart`) fails if network APIs or database/backend packages appear.
- **One file per Surah**: reviewers work independently, diffs stay small, files load lazily, and a broken file only affects one Surah.
- Phase 6: the index holds **all 114 Surahs** (metadata verified against Tanzil and Quran.com, see SURAH_INDEX_REPORT.md). Surahs 1, 2, 103 and 112 hold labelled sample text; the other 110 are `pending` (no religious text).

## 2. Conventions

- UTF-8 without BOM, LF, 2-space indent, `camelCase` keys. Arabic is stored as real characters (not `\u` escapes).
- **Surah ID** = zero-padded number: `"001"` … `"114"`.
- **Teaching ID** = `NNN-cNN` (commands) or `NNN-pNN` (prohibitions), e.g. `002-c03`. IDs are stable and never reused.
- **LocalizedText** = `{"so": …, "ar": …, "en": …}`. All three keys are **required** (structure stays aligned); a value may be `null` or `""` = *not translated yet*. The app never falls back to another language for content; it shows "not yet available in this language". Surah names fall back to the canonical Arabic name.
- **Verse references are numbers only.** No Quranic verse text is stored for display. The validator warns on heavily vocalised Arabic (`POSSIBLE_VERSE_TEXT`).
- Every file carries `"schemaVersion": 1`. Any other value is rejected (`UnsupportedSchemaException` in the app, `UNSUPPORTED_SCHEMA` in the validator).

## 3. `metadata.json`

```json
{
  "schemaVersion": 1,
  "contentVersion": "2026.12.02-sample",
  "languages": ["so", "ar", "en"],
  "numberingStandard": "hafs",
  "expectedSurahCount": 114,
  "sources": [
    {
      "id": "saadi",
      "title":  {"so": "…", "ar": "…", "en": "Tafsir al-Sa'di"},
      "author": {"so": "…", "ar": "…", "en": "…"},
      "edition": null
    },
    { "id": "sample", "placeholder": true, "title": {"so": "…", "ar": "…", "en": "Sample source (placeholder)"}, "author": null, "edition": null }
  ]
}
```

| Field | Rules |
|-------|-------|
| `languages` | exactly `so`, `ar`, `en` |
| `expectedSurahCount` | 114 |
| `sources[].id` | one of `saadi`, `ibn-kathir`, `muyassar`, `mukhtasar`, plus the development-only `sample` |
| `sources[].placeholder` | `true` only for `sample`, which may be cited only by **unverified** content in development |
| `sources[].edition` | publisher, place and year of the copy reviewers actually used. **Required for production** (blocker B-03) |

## 4. `surah_index.json`

Lightweight list used by the Surah list, search and availability checks, **without loading any Surah file**.

```json
{
  "schemaVersion": 1,
  "surahs": [
    {
      "id": "001", "number": 1,
      "names": {"so": "Al-Faatixah", "ar": "الفاتحة", "en": "Al-Fatihah"},
      "revelation": "makki", "ayahCount": 7,
      "path": "surahs/001.json",
      "status": "placeholder",
      "contentStatus": "available"
    }
  ]
}
```

| Field | Rules |
|-------|-------|
| `number` | 1–114, unique, **strictly ascending** (canonical order) |
| `id` | `pad3(number)`, unique |
| `path` | exactly `surahs/<id>.json`, and the file must exist |
| `names` | all three required |
| `ayahCount` | 3–286; production: the 114 counts must sum to **6,236** (Hafs). Must come from a cited reference, never from memory |
| `revelation` | `makki` \| `madani` |
| `status` | must equal the Surah file's `verification.status` |
| `contentStatus` | optional, default `available`; must equal the file's `contentStatus` |

## 5. Surah file `surahs/NNN.json`

```json
{
  "schemaVersion": 1,
  "id": "002",
  "number": 2,
  "names": {"so": "Al-Baqarah", "ar": "البقرة", "en": "Al-Baqarah"},
  "revelation": "madani",
  "ayahCount": 286,
  "overview": {
    "text": {"so": "[PLACEHOLDER]", "ar": "[PLACEHOLDER]", "en": "[PLACEHOLDER]"},
    "references": [ /* TafsirReference */ ]
  },
  "commands": [ /* Teaching, 0–10 */ ],
  "prohibitions": [ /* Teaching, 0–10 */ ],
  "verification": {
    "status": "placeholder",
    "aiAssisted": false,
    "reviewedBy": null,
    "reviewedAt": null,
    "translations": {"so": "placeholder", "ar": "placeholder", "en": "placeholder"}
  }
}
```

`overview.text` holds paragraphs separated by a blank line (`\n\n`). `id`, `number`, `names`, `revelation`, `ayahCount`, status and `contentStatus` must match the index entry.

**`contentStatus`** (optional, default `"available"`): `"pending"` means the teachings are not written yet. A pending file must have overview text `null` in all three languages, no references, empty `commands` and `prohibitions`, and can never be verified. The UI then shows "In preparation" (never "no items", which would wrongly suggest the Surah has no commands or prohibitions). Pending files contain no religious text, so they may be opened in every build. Phase 6 ships 110 pending files.

### 5.1 Teaching

```json
{
  "id": "002-c01",
  "order": 1,
  "type": "explicit_command",
  "title":       {"so": "…", "ar": "…", "en": "…"},
  "explanation": {"so": "…", "ar": "…", "en": "…"},
  "verses": [{"from": 20, "to": 20}],
  "references": [ /* TafsirReference, ≥ 1 before verification */ ],
  "verification": {"status": "placeholder"}
}
```

| `type` | Section | Meaning |
|--------|---------|---------|
| `explicit_command` | commands | The cited verses' own wording commands it |
| `derived_guidance` | commands | Guidance the cited Tafsir draws from the verses |
| `explicit_prohibition` | prohibitions | The cited verses' own wording prohibits it |
| `derived_warning` | prohibitions | A warning the cited Tafsir draws from the verses |

- **An inferred lesson must never be classified as explicit.** A command type in the prohibitions array (or vice versa) is rejected.
- 0–10 items per section. Short Surahs are never padded. `order` is contiguous 1..n.
- `verses` is required (≥ 1, within `1..ayahCount`). `references` is required (≥ 1) before an item can be verified; derived items without a reference produce a warning even in drafts.

### 5.2 TafsirReference

```json
{
  "sourceId": "saadi",
  "surah": 2,
  "verses": {"from": 4, "to": 6},
  "location": {"volume": 1, "page": 34, "section": null},
  "edition": null,
  "status": "placeholder"
}
```

| Field | Rules |
|-------|-------|
| `sourceId` | must exist in `metadata.json` |
| `surah` | 1–114 (normally the same Surah) |
| `verses` | optional. Range is checked against that Surah's ayah count when it is in the index |
| `location` | optional `volume`/`page`/`section`, **filled in only after a reviewer checked the actual book; never guessed** |
| `edition` | optional override of the source's default edition |
| `status` | verification state of this reference |

Several references may support one item. No verbatim Tafsir quotations are stored.

## 6. Verification lifecycle

```
placeholder ─(real draft written)─► draft ──► under_review ──► verified
                                       ▲            │              │
                                       └──── any content edit ─────┘
```

| Status | Meaning | Allowed in |
|--------|---------|-----------|
| `placeholder` | Clearly labelled sample text (`PLACEHOLDER` / `KU-MEEL-GAAR` / `نص مؤقت`), not religious content | development only |
| `draft` | Real content written by a person, or AI-assisted (`aiAssisted: true`, permanent), not yet checked | development only |
| `under_review` | Being checked against the cited Tafsir and by a qualified reviewer | development only |
| `verified` | Checked against sources and approved by a qualified reviewer (`reviewedBy` pseudonymous ID + `reviewedAt` date) | development and production |

Rules (enforced by the validator):
- A `verified` Surah needs `reviewedBy` and `reviewedAt`, all three translations `verified`, an overview reference, and **every** teaching and reference `verified`. No placeholder text and no `sample` source anywhere.
- AI involvement never verifies anything. `aiAssisted` is an audit flag; verification always needs a human reviewer.
- Any change to verified text or references returns the Surah to `draft`.

**Runtime gate (FR-V2):** `kAllowUnverifiedContent` (`lib/core/constants/build_flags.dart`) is `true` in debug/profile and `false` in release. When false, the repository refuses to open non-verified Surahs (`ContentUnverifiedException`), the list marks them "In preparation", and no placeholder text is ever shown. `--dart-define=ALLOW_UNVERIFIED=true` exists only for local release-mode previews; store builds must never set it (Phase 7 release script guard).

## 7. Validation (`scripts/validate_content.dart`)

```
dart run scripts/validate_content.dart                # development mode
dart run scripts/validate_content.dart --production   # release gate (exit code 1 on any error)
```

The validator (`lib/data/validators/surah_validator.dart`) is pure Dart: the CLI, the unit tests and any CI share it. Type and shape errors come from the same strict parsers the app uses (first error per file), then the rules below apply.

| Code | Severity | Rule |
|------|----------|------|
| `MISSING_FILE` | error | metadata, index or an indexed Surah file is missing |
| `INVALID_JSON` | error | JSON syntax error |
| `MISSING_FIELD` / `INVALID_FIELD` | error | required field missing / wrong type or value |
| `UNSUPPORTED_SCHEMA` | error | `schemaVersion` ≠ 1 |
| `LANGUAGES` | error | metadata languages ≠ so, ar, en |
| `UNKNOWN_SOURCE` / `MISSING_SOURCE` / `DUPLICATE_SOURCE_ID` | error | source register problems; reference to an unknown source |
| `DUPLICATE_SURAH_ID` / `DUPLICATE_SURAH_NUMBER` | error | repeated in the index |
| `INVALID_SURAH_NUMBER` | error | outside 1–114 (index or reference) |
| `ID_MISMATCH` / `INDEX_MISMATCH` / `STATUS_MISMATCH` | error | ID ≠ pad3(number); file ≠ index entry |
| `SURAH_ORDER` | error | index not in canonical ascending order |
| `INVALID_PATH` | error | path ≠ `surahs/<id>.json` |
| `INVALID_CLASSIFICATION` | error | unknown teaching type, or wrong section |
| `INVALID_TEACHING_ID` / `DUPLICATE_TEACHING_ID` | error | bad format/prefix; ID used twice (across all files) |
| `TOO_MANY_ITEMS` | error | more than 10 commands or prohibitions |
| `TEACHING_ORDER` | error | `order` not contiguous 1..n |
| `MISSING_VERSES` / `INVALID_VERSE_REF` | error | no verse reference; range outside the Surah |
| `INVALID_VERIFICATION_STATE` | error | status not one of the four states |
| `REVIEW_RECORD` / `TRANSLATION_NOT_VERIFIED` / `UNVERIFIED_ITEM` / `UNVERIFIED_REFERENCE` | error | incomplete verification of `verified` content |
| `MISSING_REFERENCES` | error (verified/production) · warning (unverified derived item) | no Tafsir reference |
| `MISSING_TRANSLATION` | error (verified/production, names, source titles) · warning (unverified dev content) | `null`/empty translation |
| `PLACEHOLDER_TEXT` | error (verified/production) | text contains a placeholder marker |
| `PLACEHOLDER_SOURCE` | error (verified/production) · warning (sample source present in dev metadata) | `sample` source |
| `UNLABELLED_PLACEHOLDER` | warning | `placeholder` content without a marker |
| `ORPHAN_FILE` | warning (dev) · error (production) | Surah file not listed in the index |
| `UNCHECKED_VERSE_REF` | warning | reference to a Surah not yet in the index |
| `POSSIBLE_VERSE_TEXT` | warning | heavily vocalised Arabic; a human must confirm no verse text |
| `SOURCE_EDITION` | warning (dev) · error (production) | source edition not recorded |
| `CONTENT_STATUS_MISMATCH` | error | index `contentStatus` ≠ file |
| `PENDING_HAS_CONTENT` | error | a pending Surah holds text, references or teachings (a pending Surah marked verified → `INVALID_VERIFICATION_STATE`) |
| `CONTENT_PENDING` | error (production) | a Surah's teachings are not written yet |
| `INCOMPLETE_COLLECTION` / `AYAH_TOTAL` | error (production) | not exactly Surahs 1–114; ayah total ≠ 6,236 |
| `NOT_VERIFIED` | error (production) | any Surah, teaching or reference not `verified` |

> Automated validation checks structural integrity only. It **does not replace** human verification against the Tafsir sources by a qualified reviewer.

## 8. Dart models (`lib/data/models/`, pure Dart)

| File | Types |
|------|-------|
| `localized_text.dart` | `LocalizedText` (`of(language)` → `String?`, `missing`, `isComplete`) |
| `verification.dart` | `VerificationStatus` (placeholder, draft, underReview, verified), `Verification` |
| `reference.dart` | `VerseRange`, `SourceLocation`, `TafsirReference` |
| `teaching.dart` | `TeachingType` (4 classifications with `isCommand`/`isExplicit`), `Teaching` |
| `surah_summary.dart` | `ContentStatus`, `RevelationType`, `SurahSummary`, `SurahIndex` |
| `surah.dart` | `Overview`, `Surah` |
| `content_metadata.dart` | `ContentMetadata`, `TafsirSource`, `kContentSchemaVersion`, `checkSchemaVersion` |
| `json_reader.dart` | internal typed, path-aware JSON accessor |
| `../content_exception.dart` | `ContentNotFoundException`, `ContentFormatException`, `UnsupportedSchemaException`, `ContentUnverifiedException` |

Hand-written `fromJson` (no code generation). Parsing is strict and reports the exact field path, e.g. `surahs/002.json.commands[3].type`.

## 9. Localization structure (UI strings)

- Flutter `gen-l10n` with `lib/core/localization/arb/app_en.arb` as the template, plus `app_ar.arb` and `app_so.arb`. Uses `flutter_localizations` (SDK) and `intl` (pinned by the SDK).
- **Somali fallback:** Flutter has no `so` Material/Cupertino/Widgets localizations (verified in Flutter 3.47.7). Custom delegates in `core/localization/somali_fallback_localizations.dart` supply English framework strings and LTR direction.
- Numerals: Western digits in all languages (D-14, owner to confirm).
- `scripts/validate_l10n.dart` (pure-Dart `lib/core/localization/arb_validator.dart`) checks keys, empty values, placeholders, ICU syntax, locale identifiers, untranslated values and hard-coded strings; production mode is strict. Locale rules: `lib/core/localization/app_locales.dart`. Details and glossary: LOCALIZATION_REPORT.md.

## 10. User preferences (`shared_preferences`)

| Key | Type | Default | Notes |
|-----|------|---------|-------|
| `pref.v1.languageCode` | String? | `null` → first run | `so` \| `ar` \| `en` |
| `pref.v1.themeMode` | String | `system` | `system` \| `light` \| `dark` |
| `pref.v1.textScale` | double | `1.0` | one of the discrete steps |

Religious content is never stored in preferences.
