# DATA_MODEL — Hanuunka Quraanka

> Status: **Phase 1 draft — awaiting owner approval.** Schema version proposed: **1**.
> All examples below use **placeholder text**. They are illustrative structure only and contain **no religious content**.

## 1. Storage overview

| Data | Format | Location | Mutable at runtime? |
|------|--------|----------|---------------------|
| Surah metadata (names, ayah counts, revelation type) | JSON | `assets/data/surah_meta.json` | No |
| Content index (list + status + content version) | JSON | `assets/data/index.json` | No |
| Per-Surah teachings | JSON, one file per Surah | `assets/data/surahs/001.json` … `114.json` | No |
| Tafsir source register | JSON | `assets/data/sources.json` | No |
| UI strings | ARB (gen-l10n) | `lib/core/localization/arb/app_{so,ar,en}.arb` | No |
| User settings | key-value | `shared_preferences` | Yes |

**Why one file per Surah:** reviewers work on Surahs independently, git diffs stay small, the app loads Surahs lazily, and one corrupt file can't break the others.

No database is used (constraint C-05). The total content size is expected to be well under 5 MB, so in-memory loading is fine.

## 2. Common conventions

- Encoding: UTF-8, no BOM, LF line endings, 2-space indent. Keys are `camelCase`.
- **Localized text** is always an object with exactly these keys: `{ "so": "...", "ar": "...", "en": "..." }`. An empty string is invalid. Dev builds may contain `null` for a translation that doesn't exist yet. Release validation rejects `null`.
- **IDs** are stable, lowercase, and never reused:
  - Surah ID: `"s001"` … `"s114"`
  - Item ID: `"s002-c01"` (command), `"s002-p03"` (prohibition). Order numbers are 2 digits.
  - Source ID: `"saadi"`, `"ibn-kathir"`, `"muyassar"`, `"mukhtasar"`.
- Dates: ISO 8601 `YYYY-MM-DD`.
- **No Quranic verse text anywhere** in content files. Verse references are numbers only.

## 3. `surah_meta.json`

The canonical metadata. It must be compiled from a recognised standard (for example the Tanzil Quran metadata, Hafs numbering) and checked by a reviewer. **It must not be typed from memory.** The total ayah count must equal **6,236**.

```json
{
  "schemaVersion": 1,
  "numberingStandard": "hafs",
  "metaSource": "Name and version of the reference this file was compiled from",
  "surahs": [
    {
      "id": "s001",
      "number": 1,
      "ayahCount": 0,
      "revelationType": "makki",
      "names": {
        "ar": "<Arabic name>",
        "so": "<Somali name/transliteration>",
        "en": "<English transliteration>"
      },
      "nameMeaning": { "so": "...", "ar": "...", "en": "..." }
    }
  ]
}
```

| Field | Type | Rules |
|-------|------|-------|
| `id` | string | `^s\d{3}$`, unique, matches `number` |
| `number` | int | 1–114, unique, array strictly ascending with no gaps |
| `ayahCount` | int | ≥ 3; sum over all = 6236 |
| `revelationType` | enum | `makki` \| `madani` (follows the chosen mushaf convention; note that classifications differ for some Surahs) |
| `names` | LocalizedText | all three required |
| `nameMeaning` | LocalizedText? | optional |

## 4. `sources.json` — Tafsir source register

```json
{
  "schemaVersion": 1,
  "sources": [
    {
      "id": "saadi",
      "title": { "ar": "تيسير الكريم الرحمن في تفسير كلام المنان", "so": "Tafsiirka Al-Sacdi", "en": "Tafsir al-Sa'di" },
      "author": { "ar": "...", "so": "...", "en": "..." },
      "edition": "Publisher, city, year, edition no. (filled in from the physical/digital copy actually used)",
      "volumes": 1
    }
  ]
}
```

Allowed source IDs (closed list, extended only with owner approval): `saadi`, `ibn-kathir`, `muyassar`, `mukhtasar`.
Edition fields are **mandatory before release** and must describe the copy the reviewers actually used.

## 5. Per-Surah file `surahs/NNN.json`

```json
{
  "schemaVersion": 1,
  "id": "s002",
  "number": 2,
  "contentVersion": 3,
  "overview": {
    "text": {
      "so": "PLACEHOLDER overview text.",
      "ar": "نص تجريبي.",
      "en": "PLACEHOLDER overview text."
    },
    "sourceRefs": [
      { "sourceId": "saadi", "ayahRange": null, "volume": 1, "page": 0, "note": null }
    ]
  },
  "commands": [
    {
      "id": "s002-c01",
      "order": 1,
      "teachingType": "explicit",
      "text": { "so": "PLACEHOLDER", "ar": "تجريبي", "en": "PLACEHOLDER" },
      "verseRefs": [ { "from": 1, "to": 1 } ],
      "sourceRefs": [ { "sourceId": "muyassar", "ayahRange": { "from": 1, "to": 1 }, "volume": null, "page": null, "note": null } ]
    }
  ],
  "prohibitions": [
    {
      "id": "s002-p01",
      "order": 1,
      "teachingType": "derived",
      "text": { "so": "PLACEHOLDER", "ar": "تجريبي", "en": "PLACEHOLDER" },
      "verseRefs": [ { "from": 1, "to": 2 } ],
      "sourceRefs": [ { "sourceId": "saadi", "ayahRange": { "from": 1, "to": 2 }, "volume": null, "page": null, "note": null } ]
    }
  ],
  "emptyNotes": {
    "commands": null,
    "prohibitions": null
  },
  "verification": {
    "status": "draft",
    "aiAssisted": false,
    "masterLanguage": "ar",
    "translations": {
      "so": "pending",
      "en": "pending"
    },
    "history": [
      {
        "date": "2026-12-01",
        "fromStatus": null,
        "toStatus": "draft",
        "reviewerId": "R-01",
        "role": "author",
        "note": "Initial draft"
      }
    ]
  }
}
```

### 5.1 Field reference

| Path | Type | Required | Rules |
|------|------|----------|-------|
| `schemaVersion` | int | yes | equals the app's supported schema version |
| `id` / `number` | string / int | yes | consistent with the filename and `surah_meta.json` |
| `contentVersion` | int | yes | ≥ 1, incremented on every content change |
| `overview.text` | LocalizedText | yes | non-empty; length 150–1500 chars per language (soft limits, warn only) |
| `overview.sourceRefs` | SourceRef[] | yes | ≥ 1 |
| `commands` / `prohibitions` | Teaching[] | yes (may be `[]`) | **0–10 items**; `order` is 1..n contiguous; no artificial padding |
| `Teaching.id` | string | yes | `^s\d{3}-[cp]\d{2}$`; prefix matches the Surah; `c` in commands, `p` in prohibitions; unique globally |
| `Teaching.teachingType` | enum | yes | `explicit` (stated directly by the wording of the cited verse(s)) \| `derived` (a lesson drawn by the cited Tafsir) |
| `Teaching.text` | LocalizedText | yes | 1–3 sentences; soft max 300 chars |
| `Teaching.verseRefs` | VerseRef[] | yes | ≥ 1 |
| `Teaching.sourceRefs` | SourceRef[] | explicit: recommended ≥ 1; **derived: required ≥ 1** | |
| `VerseRef.from` / `to` | int | yes | 1 ≤ from ≤ to ≤ `ayahCount` of **this** Surah |
| `SourceRef.sourceId` | string | yes | must exist in `sources.json` |
| `SourceRef.ayahRange` | VerseRef? | no | within the Surah's ayah count when present |
| `SourceRef.volume` / `page` | int? | no | page reference to the edition in `sources.json`. Only filled in after the reviewer has physically confirmed it. Never guessed. |
| `SourceRef.note` | LocalizedText? or string? | no | short paraphrase note for reviewers; **no verbatim quotations** from Tafsir works |
| `emptyNotes.commands/prohibitions` | LocalizedText? | no | reviewer-approved explanation shown when the list is empty; falls back to a generic l10n string |
| `verification` | object | yes | see §6 |

### 5.2 Explicit vs derived

| Type | Meaning | Minimum evidence |
|------|---------|------------------|
| `explicit` | The verse's own wording contains the command or prohibition (e.g. an imperative or a direct "do not"), as the cited Tafsir confirms. | verse ref ≥ 1 (source ref strongly recommended) |
| `derived` | Not stated as a direct command or prohibition. It is a lesson, implication or warning that the cited Tafsir draws from the verse(s). | verse ref ≥ 1 **and** source ref ≥ 1 that discusses that lesson |

Warnings (e.g. descriptions of punishment for a behaviour) count as **prohibitions/warnings**. If they aren't phrased as a direct prohibition, they are `derived`.

## 6. Content verification lifecycle

```
 draft ──┐
         ├──► source_checked ──► scholar_reviewed ──► translation_reviewed ──► approved
 ai_draft┘          ▲                    ▲                     ▲                  │
                    └────────────────────┴─────────────────────┴──── any edit ────┘
                                                                  (returns to draft/ai_draft)
```

| Status | Meaning | Who sets it | Exit criteria |
|--------|---------|-------------|---------------|
| `draft` | Written by a human author from the sources | Author | Every item has refs; validator passes structurally |
| `ai_draft` | Any part was generated or suggested by AI. `aiAssisted: true` is permanent, even after approval (for audit). | Author | Same as draft. **Treated as unverified, with no exceptions.** |
| `source_checked` | Every item and overview statement checked against the cited Tafsir at the cited ayāt; refs confirmed; fabricated or unsupported items removed | Source checker (not the author) | Checker signs the history entry |
| `scholar_reviewed` | A qualified person with Tafsir knowledge confirms correctness, selection ("most important"), explicit/derived classification and wording in the master language | Qualified reviewer | Reviewer signs |
| `translation_reviewed` | Somali and English translations reviewed against the master for **meaning equivalence** by bilingual reviewers with religious literacy | Translation reviewer(s) | `translations.so` and `translations.en` = `reviewed` |
| `approved` | Final sign-off; eligible for production | Content lead / owner | All of the above in `history` |

Rules:
- Any change to text or refs after `source_checked` resets the status to `draft` (or `ai_draft` if AI was involved in the change) and increments `contentVersion`. Changes to typo-level punctuation **also** reset the status, because there are no exceptions to keep the process simple and auditable.
- `reviewerId` is a pseudonymous ID (`R-01`…). The ID-to-person mapping is kept **outside the repo/app** for privacy, unless consent is given (D-10).
- Production builds load only `approved` files (FR-V2).

## 7. Validation rules (`tool/validate_content.dart`)

A plain Dart CLI script with no extra dependencies (`dart:io`, `dart:convert`). It is run locally, in CI and by a unit test wrapper.

```
dart run tool/validate_content.dart            # dev mode: errors + warnings
dart run tool/validate_content.dart --release  # release gate: stricter
```

### 7.1 Errors (always fail)
| Code | Rule |
|------|------|
| E01 | File not valid JSON / not UTF-8 |
| E02 | Missing required field or wrong type |
| E03 | `schemaVersion` not supported |
| E04 | Duplicate Surah ID or number; duplicate item ID (global) |
| E05 | `surah_meta.json` not exactly 114 entries, numbers not 1..114 ascending, or ayah sum ≠ 6236 |
| E06 | Filename ≠ `number` (e.g. `002.json` must be number 2); `id` ≠ `s` + zero-padded number |
| E07 | More than 10 commands or 10 prohibitions; `order` not contiguous 1..n |
| E08 | Item ID prefix/section mismatch |
| E09 | Verse ref out of range (`from < 1`, `to < from`, `to > ayahCount`) |
| E10 | `sourceId` not in `sources.json` |
| E11 | `derived` item without a source ref |
| E12 | Unknown `teachingType` or `verification.status` |
| E13 | Localized text has missing or extra language keys, or an empty string |
| E14 | Status/history inconsistency (latest history `toStatus` ≠ `status`; `approved` without the full chain) |
| E15 | Index (`index.json`) disagrees with the Surah files (missing file, status mismatch, version mismatch) |

### 7.2 Release-only errors (`--release`)
| Code | Rule |
|------|------|
| R01 | Any of the 114 Surah files missing (unless D-11 allows partial release) |
| R02 | Any Surah `status` ≠ `approved` |
| R03 | Any `null` translation; any `translations.*` ≠ `reviewed` |
| R04 | Any source in `sources.json` lacks `edition` |
| R05 | Text contains placeholder markers (`PLACEHOLDER`, `TODO`, `TBD`, `lorem`) |

### 7.3 Warnings
| Code | Rule |
|------|------|
| W01 | Overview or item text outside the soft length limits |
| W02 | `explicit` item with no source ref |
| W03 | Possible verse text: Arabic segment in content with Quranic-style diacritics longer than a threshold (heuristic; human review decides) |
| W04 | Same verse ref used by more than 3 items in one Surah (possible duplication) |
| W05 | Large length disparity between languages for the same item (possible incomplete translation) |

The validator prints `file:path → code: message` and exits non-zero on any error. A test (`test/content/validator_test.dart`) runs it against good and bad **fixtures** in `test/fixtures/content/`, which hold placeholder text only.

## 8. `index.json`

Generated from the Surah files (by a `tool/build_index.dart` script, or validated by the validator). It is never hand-edited.

```json
{
  "schemaVersion": 1,
  "contentVersion": "2026.12.01-1",
  "generatedAt": "2026-12-01",
  "surahs": [
    { "number": 1, "file": "surahs/001.json", "status": "approved", "contentVersion": 2, "commandCount": 3, "prohibitionCount": 1 }
  ]
}
```

## 9. Localization structure (UI strings)

- Flutter `gen-l10n` (SDK feature, configured via `l10n.yaml`), with ARB files `lib/core/localization/arb/app_en.arb` (template), `app_ar.arb` and `app_so.arb`.
- Requires the `flutter_localizations` (SDK) and `intl` packages. `intl` is pinned to the version Flutter requires.
- **Somali fallback:** `GlobalMaterialLocalizations` / `GlobalCupertinoLocalizations` have no `so` entry. Plan: a custom `LocalizationsDelegate<MaterialLocalizations>` and `<CupertinoLocalizations>` for `so` that supplies Somali strings for the few Material/Cupertino widget strings the app actually uses, falling back to English for the rest. This has to be verified in Phase 2 against the installed Flutter version (risk R-03).
- Numerals: Western digits (0-9) in all languages by default. Eastern Arabic digits for `ar` are decision D-14 (recommend Western for consistency with mushaf references in Somali/English, but owner to confirm).
- A test ensures every key in `app_en.arb` exists and is non-empty in `ar` and `so`, and that placeholders match.

## 10. User preferences (`shared_preferences`)

| Key | Type | Default | Notes |
|-----|------|---------|-------|
| `pref.v1.languageCode` | String? | `null` → triggers first-run | `so` \| `ar` \| `en` |
| `pref.v1.themeMode` | String | `system` | `system` \| `light` \| `dark` |
| `pref.v1.textScale` | double | `1.0` | one of the discrete steps |

Keys are versioned (`v1`) so later migrations are possible. Unknown or invalid values fall back to the defaults. No other data is stored.

## 11. Dart model sketch (Phase 3 implementation guide)

```dart
enum AppLanguage { so, ar, en }
enum TeachingType { explicit, derived }
enum VerificationStatus { draft, aiDraft, sourceChecked, scholarReviewed, translationReviewed, approved }

final class LocalizedText { final String? so, ar, en; String resolve(AppLanguage l); }
final class VerseRef { final int from, to; }
final class SourceRef { final String sourceId; final VerseRef? ayahRange; final int? volume, page; }
final class Teaching { final String id; final int order; final TeachingType type;
                       final LocalizedText text; final List<VerseRef> verseRefs; final List<SourceRef> sourceRefs; }
final class SurahContent { final int number; final int contentVersion; final LocalizedText overview;
                           final List<SourceRef> overviewRefs; final List<Teaching> commands, prohibitions;
                           final Verification verification; }
```

Models are immutable, hand-written `fromJson` (no codegen dependency), and parsing is strict: an unknown enum value throws a `ContentFormatException` that the UI renders as the error state.
