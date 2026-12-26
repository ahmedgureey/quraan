# DATA_MODEL — Hanuun Quraan

> Status: **Implemented in Phase 5, extended in Phases 6 and 8** (schema version **1**, full 114-Surah index; Phase 8 added review history, content versions and approval fingerprints as additive fields). Last updated: 2026-12-02.
> Code: `lib/data/` (models, service, repository, validator) · Content: `assets/data/` · Validator CLI: `scripts/validate_content.dart`.
> Examples below are **structure only, not religious content**.

## 1. Storage overview

| Data | Format | Location | Loaded |
|------|--------|----------|--------|
| Dataset metadata and Tafsir source register | JSON | `assets/data/metadata.json` | lazily, when a reference is first shown |
| Surah index (list, search, availability) | JSON | `assets/data/surah_index.json` | at start-up (small) |
| Per-Surah content | JSON, one file per Surah | `assets/data/surahs/001.json` … `114.json` | on demand, LRU-cached |
| Topics (§13) | JSON | `assets/data/topics.json` | when Search opens |
| UI strings | ARB (gen-l10n) | `lib/core/localization/arb/app_{so,ar,en}.arb` | compiled in |
| User settings | key-value | `shared_preferences` | at start-up |

- **No database of any kind** (no SQLite, Hive, Isar, ObjectBox), no backend, no remote fetching (CLAUDE.md §1). A static test (`test/unit/offline_guard_test.dart`) fails if network APIs or database/backend packages appear.
- **One file per Surah**: reviewers work independently, diffs stay small, files load lazily, and a broken file only affects one Surah.
- Phase 6: the index holds **all 114 Surahs** (metadata verified against Tanzil and Quran.com, see SURAH_INDEX_REPORT.md). Surahs 1, 2, 103 and 112 hold labelled sample text; the other 110 are `pending` (no religious text).

## 2. Conventions

- UTF-8 without BOM, LF, 2-space indent, `camelCase` keys. Arabic is stored as real characters (not `\u` escapes).
- **Surah ID** = zero-padded number: `"001"` … `"114"`.
- **Teaching ID** = `NNN-cNN` (commands) or `NNN-pNN` (prohibitions), e.g. `002-c03`. IDs are stable and never reused.
- **LocalizedText** = `{"so": …, "ar": …, "en": …}`. All three keys are **required** and no other key is allowed (`INVALID_LOCALIZATION_KEY`). Arabic is the canonical (master) language; Somali and English are translations of it (structure stays aligned); a value may be `null` or `""` = *not translated yet*. The app never falls back to another language for content; it shows "not yet available in this language". Surah names fall back to the canonical Arabic name.
- **Verse references are numbers only.** No Quranic verse text is stored for display. The validator warns on heavily vocalised Arabic (`POSSIBLE_VERSE_TEXT`).
- Every file carries `"schemaVersion": 2` (v1 → v2 in Phase 12: `verification.translations` became per-language records, §5.3). Any other value is rejected (`UnsupportedSchemaException` in the app, `UNSUPPORTED_SCHEMA` in the validator).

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
  "contentVersion": 1,
  "emptySections": [],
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
    "approvedContentVersion": null,
    "approvedContentHash": null,
    "translations": { /* TranslationRecord per language (§5.3) */
      "so": {"status": "translated", "aiAssisted": true,
             "sourceContentVersion": 2, "sourceHash": "fnv1a64:…"},
      "ar": { … }, "en": { … }
    },
    "history": [ /* ReviewEvent, append-only (§6.1) */ ]
  }
}
```

`overview.text` holds paragraphs separated by a blank line (`\n\n`). `id`, `number`, `names`, `revelation`, `ayahCount`, status and `contentStatus` must match the index entry.

**`contentVersion`** (required integer ≥ 1, added in Phase 8 as an additive field within schema v1; all 114 files carry `1`). It is incremented on every change to reviewable content after review has started. An approval is valid only for the version it names (§6).

**`emptySections`** (optional list of `"commands"` / `"prohibitions"`). Sections a reviewer examined and found to contain no teachings of that kind. The UI shows "No teachings of this type were identified for this Surah." only for declared sections. An empty, undeclared section is unfinished and shows "In preparation". Short Surahs have no minimum number of items.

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
  "nature": null,
  "verification": {"status": "placeholder", "flags": [], "notes": null}
}
```

- `nature` (optional): `obligation`, `recommendation`, `belief` (commands only); `prohibition`, `disliked`, `warning` (prohibitions only); `moral_lesson` (either). It is set only when the cited sources settle it (CONTENT_GUIDELINES.md §7), and is not shown to users yet.
- `verification.flags` (optional): `disputed`, `legal_ruling`, `context_sensitive` (CONTENT_GUIDELINES.md §9). `disputed` and `legal_ruling` require references from ≥ 2 different sources.
- `verification.notes` (optional): reviewer notes, never shown to users.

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
| `digitalReference` | optional title + URL/identifier of an authentic digital copy of the same edition, entered by the person who opened it; never guessed |
| `status` | verification state of this reference |

Several references may support one item. No verbatim Tafsir quotations are stored.

### 5.3 Translation records (`verification.translations`, schema v2)

Each language has its own record, separate from the Surah's religious status (§6):

| Field | Meaning |
|-------|---------|
| `status` | `not_translated` (some text missing) · `translated` (complete; written by a translator or AI-assisted, not reviewed by a person) · `language_reviewed` (a qualified language reviewer checked grammar, spelling, terminology) · `meaning_reviewed` (a qualified reviewer confirmed the religious meaning matches the Arabic) · `approved` (released for this content version) |
| `aiAssisted` | the text was produced or edited with AI help (permanent audit flag) |
| `sourceContentVersion` | the `contentVersion` when the text was last translated or checked against the Arabic |
| `sourceHash` | the **canonical hash** of the Arabic at that time (`canonicalHash` in `content_hash.dart`: the content fingerprint computed with every LocalizedText reduced to its `ar` value, without `schemaVersion`) |

- Arabic is the master text; its record tracks the language and meaning review of the Arabic itself.
- `translated` and `not_translated` may be set by a translator's tool (`scripts/translation_link.dart`). That tool links the language to the current Arabic, and the translator runs it only after actually translating or re-checking.
- Everything above `translated` needs a history entry by a person, for that language (§6.1). AI never sets it.
- **Version protection:**
  - When the Arabic, verses, references, classification or item list change, `canonicalHash` changes and the language's `sourceHash` no longer matches: `TRANSLATION_SOURCE_CHANGED`. This is a warning for `translated` (retranslate or re-check), and an error once a person has reviewed the translation, and in production.
  - A Somali or English edit does not touch the canonical hash, but it changes the content fingerprint and `contentVersion`, so an approval of that language for the old version becomes `APPROVAL_OUTDATED`.
  - `dart run scripts/translation_link.dart --list` lists stale links.
- The cross-language review of Phase 12 is recorded outside the app data (§7.2).
- **App gate (Phase 14):** in a build that shows only verified content (release, without `ALLOW_UNVERIFIED`), the app opens a Surah only when its `status` is `verified`, and then shows each language only when that language's record is `approved` (`SurahRepository.languageApproved`). An unapproved language shows "Not yet available in this language" in every section; it is never replaced by another language. Surah names are index metadata and stay visible.

## 6. Verification lifecycle

Full procedure, roles and approval rules: **CONTENT_VERIFICATION_WORKFLOW.md**.

```
placeholder ─► draft ──► under_review ──► verified
                 ▲            │               │
                 └─ revision_required ◄───────┤
                 └──────── any content edit ──┘  (contentVersion + 1)
```

| Status | Meaning | Allowed in |
|--------|---------|-----------|
| `placeholder` | Clearly labelled sample text (`PLACEHOLDER` / `KU-MEEL-GAAR` / `نص مؤقت`), not religious content | development only |
| `draft` | Real content written by a person, or AI-assisted (`aiAssisted: true`, permanent), not yet checked | development only |
| `under_review` | Being checked against the cited Tafsir and by a qualified reviewer | development only |
| `revision_required` | A reviewer requested corrections (listed in the history) | development only |
| `verified` | Source-checked and approved by a qualified scholar for the exact `contentVersion` and content fingerprint recorded | development and production |

Rules (enforced by the validator):
- A `verified` Surah needs `reviewedBy` and `reviewedAt`, `approvedContentVersion` = `contentVersion`, `approvedContentHash` = the current content fingerprint, a matching scholar entry and a source-check entry in the history, all three translation records `approved` (with language-review, meaning-review and approval entries for the current version, and `sourceHash` = the current canonical hash), an overview reference, every teaching and reference `verified`, and every empty section declared. No placeholder text and no `sample` source anywhere.
- AI involvement never verifies anything. `aiAssisted` is an audit flag; verification always needs a human reviewer.
- Any change to approved content increments `contentVersion`, returns the Surah to `draft`/`under_review` and clears the approval fields. Edits that skip this are caught by the fingerprint (`APPROVAL_INVALIDATED`).

### 6.1 Review history (`verification.history`)

```json
{"date": "YYYY-MM-DD", "status": "revision_required", "reviewerId": "R-NN",
 "role": "scholar", "contentVersion": 2, "language": null,
 "notes": "…", "corrections": ["…"]}
```

`role`: `author`, `source_checker`, `scholar`, `translator`, `language_reviewer`. A step with `language` is a translation step: its `status` is a translation status (§5.3), and its role must fit it. Only a translator records `translated`, and only a language reviewer records `language_reviewed`. A language reviewer or a scholar records `meaning_reviewed` and `approved` (`TRANSLATION_ROLE`). Translator and language-reviewer steps must name a language. `corrections` is required for `revision_required`. Entries are appended in date order and describe real reviews only. Reviewer IDs are pseudonymous (`R-` + digits). The ID→person register is kept outside the repository.

### 6.2 Content fingerprint

`lib/data/validators/content_hash.dart` (CLI: `dart run scripts/content_hash.dart <file>`): `fnv1a64:` + 16 hex digits, the 64-bit FNV-1a of canonical JSON (sorted keys) of the file **without** `verification`, `contentVersion`, `contentStatus`, teaching `verification` objects and reference `status` fields. Recording review states therefore never changes it; any edit to text, verses, references, items, classification, nature or `emptySections` does. It detects unrecorded changes. It is not a cryptographic signature.

**Runtime gate (FR-V2):** `kAllowUnverifiedContent` (`lib/core/constants/build_flags.dart`) is `true` in debug/profile and `false` in release. When false, the repository refuses to open non-verified Surahs (`ContentUnverifiedException`), the list marks them "In preparation", and no placeholder text is ever shown. `--dart-define=ALLOW_UNVERIFIED=true` exists only for local release-mode previews; store builds must never set it (Phase 7 release script guard).

## 7. Validation (`scripts/validate_content.dart`)

The shape of every file is also described by the JSON Schemas in `schemas/` (Phase 27, JSON_SCHEMA_VALIDATION_REPORT.md), checked by `scripts/check_data_integrity.dart`.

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
| `UNSUPPORTED_SCHEMA` | error | `schemaVersion` ≠ 2 |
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
| `INVALID_VERIFICATION_STATE` | error | status not one of the five states (translation records: one of the five translation states, §5.3); a history step resulting in `placeholder`; review records on a pending file |
| `INCONSISTENT_VERSION` | error | `contentVersion` < 1; a history entry for a version that does not exist yet, or versions going backwards |
| `APPROVAL_OUTDATED` | error | approval (Surah or translation) names an older `contentVersion` |
| `APPROVAL_INVALIDATED` | error | content changed after approval (fingerprint ≠ `approvedContentHash`) |
| `MISSING_APPROVAL_RECORD` | error | verified without approved version/hash or without a matching scholar `verified` entry; a reviewed translation status without a history entry for that language; an approved translation without language-review and meaning-review entries for the current version |
| `MISSING_SOURCE_CHECK` | error | verified without a source-check entry for the current version |
| `SELF_APPROVAL` | error | the approving scholar authored that version |
| `STALE_APPROVAL` | error | approval fields set while the status is not `verified` |
| `STATUS_HISTORY_MISMATCH` | error | Surah or translation status ≠ its latest history step |
| `MISSING_CORRECTIONS` | error | `revision_required` without listed corrections |
| `INVALID_REVIEWER_ID` / `INVALID_DATE` / `HISTORY_ORDER` | error | reviewer ID not `R-NN`; not a real `YYYY-MM-DD`; history out of date order |
| `EMPTY_SECTION_UNDECLARED` | error (verified/production) · warning (dev) | empty section not listed in `emptySections` |
| `EMPTY_SECTION_CONFLICT` | error | section declared empty but has items |
| `INVALID_NATURE` | error | `nature` belongs to the other section |
| `CROSS_CHECK_REQUIRED` | error (verified/production) · warning (dev) | `disputed`/`legal_ruling` item with references from fewer than 2 sources |
| `REVIEW_RECORD` / `UNVERIFIED_ITEM` / `UNVERIFIED_REFERENCE` | error | incomplete verification of `verified` content |
| `MISSING_REFERENCES` | error (verified/production) · warning (any drafted item or overview; placeholder derived items) | no Tafsir reference |
| `UNTRACEABLE_REFERENCE` | error (verified/production) · warning (drafts) | a real reference with neither a printed `location` nor a `digitalReference` (Phase 9) |
| `MISSING_TRANSLATION` | error (verified/production, names, source titles) · warning (unverified dev content) | `null`/empty translation |
| `PLACEHOLDER_TEXT` | error (verified/production) | text contains a placeholder marker |
| `PLACEHOLDER_SOURCE` | error (verified/production) · warning (sample source present in dev metadata) | `sample` source (removed from metadata.json in Phase 9; still supported for test fixtures) |
| `UNLABELLED_PLACEHOLDER` | warning | `placeholder` content without a marker |
| `ORPHAN_FILE` | warning (dev) · error (production) | Surah file not listed in the index |
| `UNCHECKED_VERSE_REF` | warning | reference to a Surah not yet in the index |
| `POSSIBLE_VERSE_TEXT` | warning | heavily vocalised Arabic; a human must confirm no verse text |
| `SOURCE_EDITION` | warning (dev) · error (production) | source edition not recorded |
| `CONTENT_STATUS_MISMATCH` | error | index `contentStatus` ≠ file |
| `PENDING_HAS_CONTENT` | error | a pending Surah holds text, references, teachings or `emptySections` (a pending Surah marked verified → `INVALID_VERIFICATION_STATE`) |
| `CONTENT_PENDING` | error (production) | a Surah's teachings are not written yet |
| `INCOMPLETE_COLLECTION` / `AYAH_TOTAL` | error (production) | not exactly Surahs 1–114; ayah total ≠ 6,236 |
| `NOT_VERIFIED` | error (production) | any Surah, teaching or reference not `verified` |
| `TRANSLATION_NOT_APPROVED` | error (verified Surah, production) | a language record is not `approved` (Phase 12) |
| `TRANSLATION_STATUS` | error · warning | status above `not_translated` while text is missing in that language (error); `not_translated` although every text is present (warning) |
| `TRANSLATION_SOURCE_CHANGED` | warning (`translated`, dev) · error (reviewed, production) | the language's `sourceHash` ≠ the current canonical hash: the Arabic changed after translation or review |
| `TRANSLATION_ROLE` | error | a language history step recorded by a role that may not set that status, or resulting in `not_translated` |
| `TEXT_INTEGRITY` | error | Arabic text without Arabic letters or with Latin words; Arabic-script words (other than ﷺ) in Somali or English; replacement, bidi control, other control (C0/C1) or zero-width characters (direction comes from the locale, never from hand-reversed text; control and zero-width characters added in Phase 13) |
| `UNTRANSLATED_TEXT` | error (copied from the Arabic) · warning (Somali identical to English) | a value copied from another language |
| `TEXT_TYPOGRAPHY` | warning | Phase 13: leading/trailing or double spaces, a space before punctuation, unbalanced parentheses, Latin `,` `;` `?` in Arabic (use ، ؛ ؟), Arabic-Indic digits in Arabic text (references use 0–9), Somali or English text starting with a lower-case letter |
| `INVALID_LOCALIZATION_KEY` | error | a LocalizedText key other than `so`, `ar`, `en` |
| `DUPLICATE_CONTENT` | warning | identical explanation (per language, normalised) used twice anywhere, or the same title twice in one Surah (Phase 11). Differently worded repetition is a reviewer judgement |

### 7.1 Audit records (Phase 11, not app data)

`content/audit/claims/NNN.json`, one per Surah, outside `assets/` (never bundled): `surah`, `auditDate`, `auditor` (must state AI and "not a human" review), `contentVersionAudited`, `contentVersionAfter`, `canonicalHashAfter` (the file's `contentVersion` must equal `contentVersionAfter`, or be higher with the Arabic unchanged, i.e. the same canonical hash: only translations changed since the audit; or with Arabic edits recorded in a Phase 13 proofreading record, §7.3, whose reversal gives the audited hash), `claims[]` and `surahFindings`. Each claim: `claimId` (`NNN-overview` or a teaching ID), `section`, `original` (the pre-audit wording), `references[]` (one per original reference: `sourceId`, `cited`, `location` read, `result` ∈ verified / partially_verified / unsupported / source_unavailable / incorrect_reference, `evidence` paraphrase), `additionalSourcesChecked`, `classification`, `context`, `repetition`, `result` (verified / partially_verified / unsupported / incorrect_reference, before correction), `correction` (`action`, `problem`, `evidence`, `changedFields`, `after`), `scholarQuestion`, `notes`. `scripts/content_audit.dart` (`lib/data/validators/content_audit.dart`) checks them against the Surah files and generates CONTENT_VERIFICATION_MATRIX.md, CONTENT_CLAIM_AUDIT.md, CONTENT_CORRECTIONS_LOG.md and `reports/audit/`. These records never change a verification status.

### 7.2 Translation review records (Phase 12, not app data)

`content/translation/review/NNN.json`, one per Surah, outside `assets/`.

**Top-level fields:**
- `surah`, `reviewDate`;
- `reviewer`: must state AI and "not a human" review;
- `sourceLanguage`: `ar`;
- `items[]`: one per claim;
- `surahNotes`.

**Each item:**
- `claimId`;
- `unresolvedReligious`: the claim has an open scholar question or the `disputed` flag;
- `result`: so / en: `equivalent` · `corrected` · `open`; ar: `ok` · `corrected` · `open`;
- `issues[]`.

**Each issue:**
- `language`, `field` (`text` / `title` / `explanation`);
- `types`:
  - meaning-related: `omitted_qualification`, `added_interpretation`, `intensity_change`, `classification_mismatch`, `mistranslation`, `misleading`, `verse_wording`, `unresolved_religious`;
  - language: `terminology`, `grammar`, `spelling`, `punctuation`, `style`, `untranslated`, `diacritics`;
- `severity`: `major` for any meaning-related type;
- `status`: `fixed` with the exact `before`/`after`, or `open`;
- `note`.

Arabic meaning problems may only be `open`: the Arabic is canonical and changes only through the content workflow.

`scripts/translation_review.dart` (`lib/data/validators/translation_review.dart`):
- checks that every claim has an item;
- checks that each `result` agrees with its issues;
- checks that the last `after` of each field is still the text in the file, or the text before Phase 13 proofreading edited that field (§7.3);
- generates TRANSLATION_VERIFICATION_MATRIX.md, TRANSLATION_ISSUES_LOG.md and `reports/translation/`;
- lists glossary forms to avoid (`content/translation/glossary.json`).

These records never change a translation status.

### 7.3 Proofreading records (Phase 13, not app data)

`content/proofreading/NNN.json`, one per Surah, outside `assets/`.

**Top-level fields:**
- `surah`, `reviewDate`;
- `reviewer`: must state AI and "not a human" review;
- `status`: one value per track, from `pending`, `in_progress`, `corrected`, `language_reviewed`, `meaning_reviewed`, `approved`:
  - `so`, `ar`, `en`: proofreading of each language;
  - `crossLanguage`: the semantic comparison of the three languages;
  - `languageReview`: qualified (human) language review;
  - `meaningReview`: religious meaning review (human).
  An AI pass may set the first four tracks to at most `corrected` (pass finished, its corrections applied) and must leave the two human tracks `pending`. Any higher value needs a `humanReview.<track>` entry with a real reviewer ID (`R-NN`) and date; Phase 13 never writes one. This status is separate from, and never changes, `verification.status` or `verification.translations`;
- `items[]`: one per claim.

**Each item:**
- `claimId`;
- `result`: `so` / `ar` / `en`: `ok` or `corrected`; `crossLanguage`: `consistent` or `open`;
- `edits[]`: `language`, `field` (`text` / `title` / `explanation`), `types` (grammar, spelling, punctuation, capitalization, word_choice, sentence_structure, readability, repetition, terminology, consistency, diacritics, hamza, digits, verse_wording), `severity` (`major` / `minor`), the complete field text `before` and `after`, and a `note`. Several edits of one field must form a chain; the first `before` is the text before Phase 13 and the last `after` is the text in the file;
- `findings[]`: problems left for a person: `kind` (`linguistic`, `semantic`, `religious`), `language` (so / ar / en / all), optional `field`, `note`.

`scripts/proofreading.dart` (`lib/data/validators/proofreading.dart`) checks the records against the Surah files and generates LANGUAGE_CORRECTIONS_LOG.md and `reports/proofreading/`. The first `before` of each edited field is the baseline that the Phase 11 audit check (Arabic hash) and the Phase 12 translation check use, so edits made in Phase 13 do not break those earlier records.

> Automated validation checks structural integrity only. It **does not replace** human verification against the Tafsir sources by a qualified reviewer.

## 8. Dart models (`lib/data/models/`, pure Dart)

| File | Types |
|------|-------|
| `localized_text.dart` | `LocalizedText` (`of(language)` → `String?`, `missing`, `isComplete`) |
| `verification.dart` | `VerificationStatus` (placeholder, draft, underReview, revisionRequired, verified), `TranslationStatus` (notTranslated, translated, languageReviewed, meaningReviewed, approved), `TranslationRecord`, `ReviewerRole`, `ReviewEvent` (`status` for Surah steps, `translationStatus` for language steps), `Verification` |
| `reference.dart` | `VerseRange`, `SourceLocation`, `TafsirReference` (incl. `digitalReference`) |
| `teaching.dart` | `TeachingType` (4 classifications with `isCommand`/`isExplicit`), `TeachingNature`, `ReviewFlag`, `Teaching` |
| `surah_summary.dart` | `ContentStatus`, `RevelationType`, `SurahSummary`, `SurahIndex` |
| `surah.dart` | `Overview`, `Surah` |
| `content_metadata.dart` | `ContentMetadata`, `TafsirSource`, `kContentSchemaVersion`, `checkSchemaVersion` |
| `json_reader.dart` | internal typed, path-aware JSON accessor |
| `../content_exception.dart` | `ContentNotFoundException`, `ContentFormatException`, `UnsupportedSchemaException`, `ContentUnverifiedException` |

Data access (Phase 14, see OFFLINE_DATA_ARCHITECTURE.md): `LocalJsonService` (asset bundle → `jsonDecode` → models) → `JsonSurahRepository` (index and metadata cached once, up to 8 parsed Surahs in an LRU cache, approval gates) → screens. `surah_index.json` is the content manifest (path, status, contentStatus per Surah); no separate `content_manifest.json` is needed.

Hand-written `fromJson` (no code generation). Parsing is strict and reports the exact field path, e.g. `surahs/002.json.commands[3].type`.

## 9. Localization structure (UI strings)

- Flutter `gen-l10n` with `lib/core/localization/arb/app_en.arb` as the template, plus `app_ar.arb` and `app_so.arb`. Uses `flutter_localizations` (SDK) and `intl` (pinned by the SDK).
- **Somali fallback:** Flutter has no `so` Material/Cupertino/Widgets localizations (verified in Flutter 3.47.7). Custom delegates in `core/localization/somali_fallback_localizations.dart` supply English framework strings and LTR direction.
- Numerals: Western digits in all languages (D-14, owner to confirm).
- `scripts/validate_l10n.dart` (pure-Dart `lib/core/localization/arb_validator.dart`) checks keys, empty values, placeholders, ICU syntax, locale identifiers, untranslated values and hard-coded strings; production mode is strict. Locale rules: `lib/core/localization/app_locales.dart`. Details and glossary: LOCALIZATION_REPORT.md.

## 10. User preferences (`shared_preferences`)

| Key | Type | Default | Notes |
|-----|------|---------|-------|
| `pref.v1.languageCode` | String? | `null` → first run (the device's language is then saved) | `so` \| `ar` \| `en` |
| `pref.v1.themeMode` | String | `system` | `system` \| `light` \| `dark` |
| `pref.v1.textScale` | double | `1.0` | one of the discrete steps |
| `pref.v1.arabicFont` | String | `naskh` | `naskh` \| `amiri` \| `scheherazade` \| `sans` |
| `pref.v1.lineHeight` | double | `1.0` | `0.9` \| `1.0` \| `1.15` \| `1.3` \| `1.5`, times the designed line height |
| `pref.v1.focusMode` | bool | `false` | |
| ~~`pref.v1.keepAwake`~~ | bool | — | No longer read or written since 2026-12-23. Old backup files with `keepAwake` still open; the value is ignored |
| `pref.v1.lastReadSurah` | int? | `null` → no "Continue reading" | 1–114; the Surah last opened. Kept by Reset settings; cleared by Reset reading progress |
| `pref.v1.reminderTime` | int? | `null` → daily reminder off | 0–1439, minutes after midnight. Kept by Reset settings; not in the backup file, because it belongs to this device's schedule |
| `pref.v1.remindersShown` | StringList | empty | Teaching IDs of the reminders shown in this round, oldest first. A new round begins when all have been shown. Not in the backup file |
| `user.v1.favorites` | StringList | empty | Surah IDs `001`–`114`, each once; shown in Surah order |
| `user.v1.bookmarks` | StringList | empty | Surah IDs, newest first |
| `user.v1.recents` | StringList | empty | Surah IDs, newest first, at most 20 |
| `user.v1.positions` | String (JSON) | empty | `{"018": ["<block id>", 0.0–1.0]}`: the block at the top of the screen and how far into it |
| `user.v1.note.<id>` | String | no note | One key per Surah; plain text, up to 5,000 characters |
| `recovery.v1.<key>[.n]` | String | no copy | A `user.v1.*` value that could not be read, copied before the first new write (Phase 27). Only the reader deletes it |

The `user.v1.*` values are read entry by entry: unknown IDs, duplicates and wrong types are skipped and the rest is kept (LOCAL_USER_DATA_REPORT.md).

Religious content is never stored in preferences.

### 10.1 Backup file (Phase 27)

UTF-8 JSON, written and read by `UserBackup` (`lib/data/models/user_backup.dart`): a format name, `version`, the creation time, `data` (the lists, positions, notes, last Surah and preferences above) and a `checksum` of `data`. Decoding is strict: any unknown field or invalid value refuses the whole file (except `readingWidth`, from an option removed on 2026-12-23, which is ignored). See BACKUP_RESTORE_REPORT.md.

## 11. Educational content (`education/NNN.json`, Phase 26)

A separate file per Surah with its own `schemaVersion` (1). The Surah files are unchanged.

| Field | Content |
|-------|---------|
| `id`, `number`, `contentVersion` | As in the Surah file |
| `introduction` | `subject`, `purpose`, `message` (each so/ar/en) and `references` |
| `themes[]` | `id` (`NNN-tNN`), `text`, `verses`, `references` |
| `lessons[]` | `id` (`NNN-lNN`), `basis` (`explicit` or `inferred`), `text`, `verses`, `references` |
| `revelationContext[]` | `grade` (`authentic`, `reported`, `disputed`, `weak`), `text`, `verses`, `references`; an empty list means none is available |
| `relatedSurahs[]` | `number`, `basis` (so/ar/en), `references` |
| `verification` | Same shape and lifecycle as a Surah file (§6) |

References follow §5.2 plus `topic`: what the cited passage says. Model: `surah_education.dart`. Validator: `education_validator.dart`, run by `scripts/validate_content.dart`.

## 12. Reminders (`reminders.json`, 2026-12-23)

Very short sentences from all 114 Surahs, shown when the app opens and as the daily notification. Source sheet: `content/reminders/reminders.txt`, built by `tool/research/reminder_builder.dart`. A reminder adds no teaching: it shortens an existing one.

| Field | Content |
|-------|---------|
| `schemaVersion`, `contentVersion` | Format version (2); raise `contentVersion` with every change to the texts |
| `items[].basis` | `explicit` (the verses command or forbid it) or `derived` (a lesson drawn from them), as in the teaching. Only `explicit` ones are headed "Allah commands" / "Allah forbids"; the others "The Surah teaches" / "The Surah warns" |
| `items[].teaching` | ID of the teaching (`NNN-cNN` / `NNN-pNN`); its explanation and Tafsir sources stay in the Surah file |
| `items[].verses` | The same verse numbers as that teaching |
| `items[].text` | so/ar/en, at most 55 characters, no two alike |
| `verification` | Same shape and lifecycle as a Surah file (§6), for the file as a whole |

`SurahRepository.reminders(language)` returns only what the build may show: the file verified, the language approved and the reminder's Surah verified. Model: `reminder.dart`. Validator: `reminder_validator.dart`, run by `scripts/validate_content.dart`. The device keeps a copy of 31 texts (one per day of the month) for the notification, replaced each time the app opens.

## 13. Topics (`topics.json`, 2026-12-26)

The 25 topics approved by the owner (prayer, parents …) and the teachings about each, from all Surahs. Source sheet: `content/topics/topics.txt` (`id|so|ar|en|teaching IDs`), built by `tool/research/topic_builder.dart`. The file holds no teaching text: only names and IDs.

| Field | Content |
|-------|---------|
| `schemaVersion`, `contentVersion` | Format version (1); the builder raises `contentVersion` with every change |
| `topics[].id` | Kebab-case; also the key of its icon in `AppIcons.topics` |
| `topics[].name` | so/ar/en, no two alike |
| `topics[].teachings` | Existing teaching IDs (`NNN-cNN` / `NNN-pNN`), once each, in Surah order |
| `verification` | Same shape and lifecycle as a Surah file (§6), for the file as a whole |

A teaching is in at most three topics, and in none when none fits: 134 of the 879 teachings have no topic (e.g. fasting, hajj, alliances). `SurahRepository.topics(language)` returns only what the build may show (file verified, language approved, at least one Surah that may be opened); the teachings come from `teachingSearchIndex`, with its gates. Model: `topic.dart`. Validator: `topic_validator.dart`, run by `scripts/validate_content.dart`. Schema: `schemas/topics.schema.json`.
