# CONTENT_VERIFICATION_WORKFLOW — Hanuunka Quraanka

Status: **Phase 8 draft for owner approval** (Phase 11 audit added in §13). This defines how a Surah's content moves from empty to approved, who signs each step, and how the app proves an approval still matches the content. **No content has gone through the human steps yet** (no reviewer appointed, B-01). All 114 Surahs are AI-assisted drafts with an AI-assisted source audit (Phase 11).

---

## 1. Overview

```
 pending file ──► author drafts ──► source check ──► scholar review ──► translation review ──► approved (verified)
                        ▲                 │                 │                    │
                        └──── revision_required (with listed corrections) ◄──────┘
```

Every step is recorded in the Surah file's `verification.history`. The validator checks that the record is complete and consistent, and that the approved content has not changed since approval.

## 2. Roles

| Role (`role`) | Who | Does | May set |
|---------------|-----|------|---------|
| `author` | Content writer (may use AI per CONTENT_GUIDELINES.md §12) | Selects candidate teachings, writes the Arabic master and drafts, adds verses and references | `draft` |
| `source_checker` | Person able to read the Arabic Tafsir works | Opens each cited source and edition; confirms the verse numbers, that the source says what the item says, the explicit/derived classification, and fills `location` | `under_review`, `revision_required` |
| `scholar` | Qualified scholar of Tafsir approved by the owner | Reviews meaning, selection, classification, nature, flags, wording and context; gives final approval | `revision_required`, `verified` |
| `translator` | Somali or English translator | Writes or corrects the Somali/English text from the Arabic master | `translated` for their language |
| `language_reviewer` | Bilingual reviewer (Arabic plus Somali or English) | Checks language and terminology; if qualified, also that the meaning matches the Arabic master | `language_reviewed`, `meaning_reviewed`, `approved` for their language (§14) |

Rules:
- **Separation of duties:** the scholar who approves a version must not be its author (validator: `SELF_APPROVAL`). Preferably the source checker is not the author either.
- **AI is never a reviewer.** There is no AI role, and an unknown role is rejected by the parser.
- One person may hold different roles on *different* Surahs.

## 3. Lifecycle states

| Status | Meaning | Who sets it | Shown in release builds? |
|--------|---------|-------------|--------------------------|
| `placeholder` | No real content. Labelled sample text, or a pending file | — | No (pending files show "In preparation") |
| `draft` | Content written, not yet checked | author / translator | No |
| `under_review` | Being checked against sources or by the scholar | source checker / scholar | No |
| `revision_required` | A reviewer found problems; listed corrections must be made | source checker / scholar / language reviewer | No |
| `verified` | Source-checked and approved by a scholar for **this exact content version**, all translations approved | scholar (Surah); language reviewer (each translation) | Yes |

Allowed transitions:

```
placeholder → draft → under_review → verified
                 ▲          │
                 │          ▼
                 └── revision_required
verified → draft (any change; see §9)
```

Status exists at three levels: the Surah (`verification.status`), each translation (`verification.translations.<lang>.status`, its own five states, §14), and each teaching and reference (`verification.status` / `status`). A verified Surah requires every level to be verified.

## 4. Procedure for one Surah

1. **Prepare.** The author copies SURAH_CONTENT_TEMPLATE.json (or the pending file), keeps `id`, `number`, `names`, `revelation` and `ayahCount` exactly as generated, and sets `contentVersion: 1`, or keeps the current version if it was never reviewed.
2. **Research and draft (author).** Write a research note in `content/pilot/` (later `content/research/`): sources and copies consulted with access dates, findings per verse (paraphrased, never quoted), interpretation differences, each teaching's classification reason, items considered and left out, and questions for the scholar (format: the Phase 9 pilot notes). Then write the Arabic master, the overview and the items following CONTENT_GUIDELINES.md. Add verses and references. Set the Surah and items to `draft`, `aiAssisted` if applicable, and add a history entry `{role: author, status: draft}`. Run `dart run scripts/validate_content.dart`.
3. **Source check (source checker).** For every reference, open the selected edition, confirm the passage, verse numbers and classification, and fill `location`. Record the result:
   - all good → entry `{role: source_checker, status: under_review, notes: "<summary of what was checked>"}` and Surah status `under_review`;
   - problems → entry `{status: revision_required, corrections: [...]}` and the Surah status `revision_required`, back to the author.
4. **Scholar review (scholar).** Review against CONTENT_REVIEW_CHECKLIST.md §C.
   - Changes needed → `{role: scholar, status: revision_required, corrections: [...]}`.
   - Approved → continue with step 5. Final approval is step 6.
5. **Translation (translator, language reviewer), per language** (§14, TRANSLATION_REVIEW_GUIDELINES.md). Translator writes or corrects the language from the Arabic master (`{role: translator, language: "so", status: translated}`) and links it to the current Arabic (`scripts/translation_link.dart`). Language reviewer: `language_reviewed`; a reviewer qualified in religious meaning (or the scholar): `meaning_reviewed`, then `approved`. Arabic text is also reviewed (`language: "ar"`) for language and terminology.
6. **Final approval (scholar).** Only when steps 3–5 are complete for the **current** `contentVersion`:
   1. run `dart run scripts/content_hash.dart assets/data/surahs/NNN.json` and copy the printed value;
   2. set every item and reference `status` to `verified` (translations must already be `approved` by step 5);
   3. set `status: verified`, `reviewedBy` (own ID), `reviewedAt` (today), `approvedContentVersion` (= `contentVersion`), `approvedContentHash` (step 1);
   4. append `{role: scholar, status: verified, reviewerId, date, contentVersion}`;
   5. run both validators; `--production` must report no errors for this Surah.
   
   Changing item and reference statuses does not alter the content fingerprint, so step 1 may come before step 2.
7. **Index.** Update `status` in `surah_index.json` to match (validator: `STATUS_MISMATCH`).

Every entry is appended, never edited or deleted.

## 5. Review history record

```json
"history": [
  {
    "date": "YYYY-MM-DD",
    "status": "revision_required",
    "reviewerId": "R-NN",
    "role": "scholar",
    "contentVersion": 2,
    "language": null,
    "notes": "What was checked, and the source verification results.",
    "corrections": ["Required correction 1", "Required correction 2"]
  }
]
```

| Field | Rules (validator code) |
|-------|------------------------|
| `date` | Real calendar date `YYYY-MM-DD` (`INVALID_DATE`); entries in date order (`HISTORY_ORDER`) |
| `status` | The status the step resulted in; never `placeholder` (`INVALID_VERIFICATION_STATE`) |
| `reviewerId` | Pseudonymous `R-` + 2 or more digits (`INVALID_REVIEWER_ID`). Never a personal name |
| `role` | One of the five roles in §2 |
| `contentVersion` | The version the reviewer looked at; ≥ 1, ≤ current, never decreasing (`INCONSISTENT_VERSION`) |
| `language` | Required for `translator` / `language_reviewer` steps (`INVALID_FIELD`); also allowed for a scholar's meaning review or approval of one language. A step with `language` records a translation status (§14) |
| `notes` | Source-verification results and remarks (not shown to users) |
| `corrections` | Required, non-empty, when `status` is `revision_required` (`MISSING_CORRECTIONS`) |

Consistency rules:
- The last Surah-level entry's status must equal `verification.status`, and the last entry for each language must equal that translation's status (`STATUS_HISTORY_MISMATCH`).
- A Surah in `revision_required` must have the history entry listing the corrections (`MISSING_CORRECTIONS`).
- Pending files must have no history and no approval fields (`INVALID_VERIFICATION_STATE`).

## 6. Content version and fingerprint

- `contentVersion` (integer ≥ 1) is incremented by the author for **every** change to reviewable content after any review has started.
- The **content fingerprint** (`lib/data/validators/content_hash.dart`, CLI `scripts/content_hash.dart`) is computed over everything a reviewer approves: names, ayah count, overview text and references, every item's ID, order, type, nature, title, explanation, verses and references (including `location`, `edition`, `digitalReference`), and `emptySections`. It excludes the review record itself (`verification`, each reference's `status`, `contentVersion`, `contentStatus`), so recording an approval does not change it.
- Format: `fnv1a64:<16 hex digits>` (64-bit FNV-1a over canonical JSON with sorted keys). It detects accidental or unrecorded edits. It is **not** a cryptographic signature and does not prove who approved. That is what the history and repository review are for.

## 7. Approval

A Surah is validly approved only if all of these hold (validator codes in brackets):

1. `status` is `verified`, with `reviewedBy` and `reviewedAt` (`REVIEW_RECORD`).
2. `approvedContentVersion` and `approvedContentHash` are present (`MISSING_APPROVAL_RECORD`).
3. `approvedContentVersion` equals `contentVersion` (`APPROVAL_OUTDATED`).
4. `approvedContentHash` equals the fingerprint of the file as it is now (`APPROVAL_INVALIDATED`).
5. The history has a `scholar` entry with `status: verified`, the same `reviewerId`, `date` and `contentVersion` (`MISSING_APPROVAL_RECORD`).
6. The history has a `source_checker` entry for the same version that is not `revision_required` (`MISSING_SOURCE_CHECK`).
7. The approver did not author that version (`SELF_APPROVAL`).
8. All three translations are `approved`, each with language-review, meaning-review and approval entries for the current version, and linked to the current Arabic (`TRANSLATION_NOT_APPROVED`, `MISSING_APPROVAL_RECORD`, `APPROVAL_OUTDATED`, `TRANSLATION_SOURCE_CHANGED`).
9. All items and references are `verified` (`UNVERIFIED_ITEM`, `UNVERIFIED_REFERENCE`), every empty section is declared (`EMPTY_SECTION_UNDECLARED`), flagged items have two sources (`CROSS_CHECK_REQUIRED`), and there is no placeholder text or `sample` source (`PLACEHOLDER_TEXT`, `PLACEHOLDER_SOURCE`).

When a file is not `verified`, the approval fields must be empty (`STALE_APPROVAL`).

## 8. Translation review status

- Each language is reviewed and approved separately: `verification.translations.{so,ar,en}`, plus history entries with `language`.
- A translation reviewed for an older `contentVersion` is outdated (`APPROVAL_OUTDATED`) and must be re-reviewed after any content change.
- Unreviewed translations block release: production validation requires all three to be `approved` (§14).
- In the app, a missing translation shows "translation unavailable", never another language.

## 9. Changes after approval

Any edit to reviewable content (§6) of a verified Surah:

1. increment `contentVersion`;
2. set `status` to `draft` (or `under_review` if a reviewer is already checking it); set the affected items to `draft`; reset translations whose text changed;
3. clear `reviewedBy`, `reviewedAt`, `approvedContentVersion`, `approvedContentHash`;
4. append an `author` entry describing the change;
5. repeat the workflow from the appropriate step. The scholar re-approves the new version.

If someone edits a verified file and forgets this, the validator reports `APPROVAL_INVALIDATED` (content changed) or `APPROVAL_OUTDATED` (version changed), and the production build fails. **Never "fix" these errors by recomputing the hash without a real re-review.**

## 10. Validator gate

```
dart run scripts/validate_content.dart                # development: drafts allowed, problems reported
dart run scripts/validate_content.dart --production   # release gate: everything verified and consistent
dart run scripts/content_hash.dart <file>             # fingerprint for an approval
```

The validator checks structure and consistency only. **It cannot judge whether a teaching is correct.** Only the human review steps can.

## 11. Reviewer identity and privacy

- The repository stores only pseudonymous IDs (`R-01`, `R-02`, …).
- The owner keeps the ID → person register **outside** the repository. It records name, qualification, roles, languages, contact and date of appointment.
- IDs are never reused. Reviewer names are not shown in the app. The About screen describes the review process, not individuals, unless the owner and the reviewers agree otherwise.
- Never invent a reviewer ID or a review date. Entries are written by, or on the instruction of, the person who did the review.

## 12. Before the pilot (Phase 9, not started)

- Owner appoints at least one scholar, one source checker, and Somali and English language reviewers (blocker B-01) and assigns IDs.
- Owner and scholar confirm the editions (TAFSIR_SOURCES.md §3, blocker B-03), the honorifics and the glossary.
- Owner approves CONTENT_GUIDELINES.md, this workflow and the checklist.
- The pilot Surahs are chosen by the owner. This document does not choose them.

## 13. Phase 11: AI-assisted source audit (2026-12-18)

Phase 11 compared every drafted claim with the cached digital Tafsir text it cites. It is a **preparation step for the human reviewers**, not one of the review steps above. Three things stay separate:

| Concept | Question it answers | Who can complete it | Where it is recorded |
|---------|---------------------|---------------------|----------------------|
| **A. Source verification** | Does the cited Tafsir passage support the claim? | Phase 11 did an **AI-assisted** check against the cached digital copies. The workflow still needs a human source checker (§4 step 2) working from the selected edition | AI audit: `content/audit/claims/NNN.json`, `reports/audit/NNN.md`. Human check: `verification.history` (`source_checker`) |
| **B. Technical validation** | Is the data structurally sound? | Automated: `validate_content.dart`, `content_audit.dart --check`, `verse_overlap.dart` | Script output, tests |
| **C. Religious approval** | Is the interpretation correct and fit to publish? | **Only a qualified human scholar** | `verification.history` (`scholar`), approval fields |

Rules:
- An AI audit result of `verified` means "supporting text was found in the cached copy". It never sets a status, never fills a review field and never counts as the source-check step.
- **No Surah was moved to `under_review`.** That state must match the latest `verification.history` entry (`STATUS_HISTORY_MISMATCH`), and a history entry needs a real reviewer ID. No reviewer is appointed (B-01), so writing one would fabricate a review. A Surah moves to `under_review` when the scholar or source checker actually starts, with their own history entry.
- Corrections made during the audit are logged with the original text (`CONTENT_CORRECTIONS_LOG.md`, git history), and `contentVersion` was raised once per changed Surah.
- The reviewer starts from `SCHOLAR_REVIEW_PACKAGE.md`, then for each Surah reads `reports/audit/NNN.md` next to the actual book. AI evidence notes are pointers, not proof.

Commands:
```
dart run tool/research/audit_packet.dart <surah> 700 2500   # claims next to the cited Tafsir text (needs the cache)
dart run tool/research/verse_overlap.dart 4 [surah…]        # Arabic text that repeats Quranic wording (needs the cache)
dart run scripts/content_audit.dart [--check|--stats]       # audit records → matrix, claim audit, corrections log
```

## 14. Translation statuses and Phase 12 (2026-12-18)

Each language has a record `verification.translations.<lang>` = `{status, aiAssisted, sourceContentVersion, sourceHash}` (DATA_MODEL.md §5.3). It is separate from the Surah's religious status.

| Status | Recorded by | Meaning |
|--------|-------------|---------|
| `not_translated` | — | some text missing in that language |
| `translated` | translator (history entry) or the translator tool `scripts/translation_link.dart` (AI-assisted drafts) | complete and linked to the Arabic it was made from |
| `language_reviewed` | `language_reviewer` | grammar, spelling, terminology, readability |
| `meaning_reviewed` | `language_reviewer` qualified in religious content, or `scholar` | the religious meaning equals the Arabic master |
| `approved` | `language_reviewer` or `scholar`, after both reviews of the same `contentVersion` | release-ready for this version |

**Validator rules** (DATA_MODEL.md §7):
- `TRANSLATION_ROLE`: the role recording a status must fit it.
- `STATUS_HISTORY_MISMATCH`: the status must match the language's last history entry.
- `MISSING_APPROVAL_RECORD`: approval needs both reviews of the current version.
- `TRANSLATION_SOURCE_CHANGED`: the Arabic changed after the language was translated or reviewed.
- `TRANSLATION_NOT_APPROVED`: reported in production, and for a verified Surah.

**Phase 12 (AI-assisted).**
- All 114 Surahs had text in all three languages from Phase 10.
- Phase 12 compared every Somali and English claim with the Arabic and checked the language of all three. AI did this: 8 sub-agents, one brief.
- It corrected translation problems and recorded every issue in `content/translation/review/NNN.json` (TRANSLATION_ISSUES_LOG.md, TRANSLATION_VERIFICATION_MATRIX.md, `reports/translation/`).
- It changed no religious meaning in the Arabic. Arabic meaning problems were left `open` for the scholar.
- Every language stays `translated` with `aiAssisted: true`. No review history was written: no translator, language reviewer or scholar has reviewed anything.
- The Arabic master itself is unapproved (B-01). The translations will therefore need to be re-checked against whatever the scholar changes; `TRANSLATION_SOURCE_CHANGED` will list them.

