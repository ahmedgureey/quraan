# Translation Report: Phase 12 (Multilingual Translation & Semantic Consistency)

Date: 2026-12-18. Scope: all 114 Surahs, 986 claims (114 overviews, 484 commands, 388 prohibitions), in Somali (so), Arabic (ar) and English (en).

> **Nothing in this report is a human review or a religious approval.** Every review step in Phase 12 was done by AI (Claude). No language reviewer, meaning reviewer or scholar has seen these translations. No status was raised above `translated`, no history entry was added, and no reviewer identity or date was recorded (B-01).

## 1. Approval state at the start and end

| Item | Start of Phase 12 | End of Phase 12 |
|------|-------------------|-----------------|
| Human-approved Surahs | 0 | 0 |
| Surah status | `draft` (114) | `draft` (114) |
| Translation status per language | none (schema v1 had only `pending`/`verified`) | `translated`, `aiAssisted: true` for so, ar and en in all 114 files |
| `verification.history` entries | 0 | 0 |
| Approval fields | empty | empty |

The Arabic master is itself an unapproved AI draft (Phases 10 and 11). The translations follow the Arabic master, so no translation can be approved before the Arabic is approved.

## 2. What was built

**Schema v2** (`kContentSchemaVersion = 2`; DATA_MODEL.md §5.3, §6, §7.2):
- `verification.translations.<lang>` is now a record: `{status, aiAssisted, sourceContentVersion, sourceHash}`.
- Statuses: `not_translated`, `translated`, `language_reviewed`, `meaning_reviewed`, `approved`.
- `sourceHash` is the canonical hash of the **Arabic** reviewable content (`canonicalHash` in `content_hash.dart`). When the Arabic changes, every translation linked to the old hash is flagged `TRANSLATION_SOURCE_CHANGED` and must be re-reviewed.
- Review steps for a language are history entries with a `language` and a `translationStatus`. Roles are checked: `translated` needs a translator, `language_reviewed` a language reviewer, `meaning_reviewed` and `approved` a language reviewer or a scholar. Approval needs all three steps at the current version.

**Validator codes added:**

| Code | Checks |
|------|--------|
| `TRANSLATION_STATUS` | Status value and the matching history steps |
| `TRANSLATION_SOURCE_CHANGED` | Translation linked to an older Arabic version |
| `TRANSLATION_ROLE` | Wrong role for a translation step |
| `TRANSLATION_NOT_APPROVED` | Production gate: every language must be `approved` |
| `TEXT_INTEGRITY` | Arabic text has Arabic letters and no Latin words; so/en have no Arabic-script words (only ﷺ allowed); no U+FFFD or bidi control characters |
| `UNTRANSLATED_TEXT` | so/en identical to ar (error), or so identical to en (warning) |
| `INVALID_LOCALIZATION_KEY` | A text map uses a key other than `so`, `ar` or `en` |

Existing checks still run: 114 records, matching IDs, references, classifications, empty fields, duplicates and verse ranges.

**Tools:**
- `scripts/translation_link.dart` stamps a language as `translated` at the current Arabic version and hash. It refuses any language that is human-reviewed. `--list` shows stale links.
- `scripts/translation_review.dart` validates the review records and generates the matrix, the issues log and `reports/translation/NNN.md`. `--check` is a test; `--stats` prints totals.
- `tool/research/verse_overlap.dart` now also uses the verses quoted in the cached Ibn Kathir text, and parentheses as well as braces (see §6).

**Review records:**
- Kept outside the production assets in `content/translation/review/NNN.json`. They are never bundled.
- Each issue keeps the text before and after a fix, so the history can be checked against the current file.

**Documents:**
- MULTILINGUAL_GLOSSARY.md (76 terms, ruling-intensity table, open questions TQ-01 to TQ-06), with `content/translation/glossary.json` for the automatic "avoid" check.
- TRANSLATION_REVIEW_GUIDELINES.md.
- TRANSLATION_VERIFICATION_MATRIX.md and TRANSLATION_ISSUES_LOG.md (both generated).

## 3. Method

1. Eight AI review agents each took a range of Surahs: 1–8, 9–21, 22–32, 33–42, 43–56, 57–70, 71–89 and 90–114. They followed one written brief.
2. For every claim, each agent compared the Somali and English overview text, title and explanation with the Arabic master. They checked meaning, qualifications, ruling intensity (أمر/نهى/ينبغي/توعّد), classification, added interpretation, verse-like wording and glossary terms.
3. Agents could change **only** so/en strings. They could not touch Arabic, IDs, references, types, flags or verification. A problem found in the Arabic was recorded as an **open** issue. Arabic meaning problems may never be marked fixed (enforced by `translation_review.dart`).
4. A coordinator pass (also AI) then made these changes:
   - It checked that only so/en strings changed in all 114 files, by comparing them with the last commit with so/en removed. Arabic, IDs, references, flags and verification were all unchanged.
   - It raised 87 issues from minor to major, because the rule says meaning-type issues are major.
   - It unified English prophet names across all files (34 fields, 15 files). The glossary now also lists Jacob, Lot, Jonah, David, Solomon, Job and Aaron.
   - It fixed one remaining "zakat" → "zakah".
   - It ran the wider verse-wording scan and recorded 68 new open Arabic issues.
5. `contentVersion` was raised by 1 in all 114 files, because the so/en text changed. All three languages were then re-linked to the current Arabic hash. Result: 0 stale links.

## 4. Results (from `dart run scripts/translation_review.dart --stats`)

| | Somali | Arabic | English |
|---|---:|---:|---:|
| Claims equivalent / ok | 374 | 885 | 464 |
| Claims corrected | 611 | 0 | 522 |
| Claims with an open issue | 1 | 101 | 0 |
| Issues fixed | 748 | 0 | 641 |
| Issues open | 1 | 110 | 0 |
| Status (all 114 files) | `translated` (AI) | `translated` (AI) | `translated` (AI) |

- 1,500 issues in total (917 major, 583 minor).
- 41 claims carry `unresolvedReligious: true`. The translations of these claims were checked to be no firmer than the Arabic, and none is decided.
- Glossary "avoid" forms left in the text: 0. Stale source links: 0.

| Issue type | Count | | Issue type | Count |
|---|---:|---|---|---:|
| terminology | 492 | | spelling | 111 |
| mistranslation | 311 | | added_interpretation | 101 |
| omitted_qualification | 277 | | intensity_change | 95 |
| verse_wording | 197 | | grammar | 90 |
| style | 139 | | classification_mismatch | 33 |
| unresolved_religious | 13 | | misleading | 5 |
| punctuation | 4 | | | |

**Kinds of meaning errors found and fixed in so/en (examples; full list in TRANSLATION_ISSUES_LOG.md):**
- **Reversed or wrong meaning:**
  - 002-c10/p10 (so): "deynlaha" means the creditor, but the Arabic is about the debtor.
  - 025-p01 (so): a negation was missing.
  - 036-p01 (so): the Somali said "Allah grieved"; the Arabic is about the servants' regret.
  - 090-overview: "no one sees him" instead of "Allah sees him".
  - 068 (so/en): المسلمين was rendered "the obedient".
- **Ruling intensity:**
  - أُمر/نُهي rendered "told"/"should" → "commanded"/"prohibited" in many places.
  - 061-p01: ينبغي rendered "must".
  - 091-c01 (so): a description became an obligation.
  - 049-c05: the intensities of تقتضي and توجب were swapped.
- **Omitted qualifications:** "Allah alone", "only" (إنما/إلا), "on the Day of Resurrection", "falsely" (بالباطل), "whom he finds good", and parts of al-Sa'di's alternatives.
- **Added interpretation removed:**
  - A name the Arabic does not give (024-overview).
  - "without repentance" (056-p02).
  - "in sha' Allah" (018-c02).
  - Tafsir not in the Arabic (107–110).
- **Verse-like translations:** 197 issues in total. So/en text that read as a translation of the verse itself was rewritten as reported paraphrase.
- **Terminology:**
  - English: zakah, Quran, the polytheists, taqwa → "mindfulness of Allah", Day of Resurrection, English prophet names.
  - Somali: Nebiga/Rasuulka, dambi-dhaaf, Maalinta Abaal-marinta, "laga reebay" for نُهي.

## 5. Cross-language consistency

| Check | Result |
|-------|--------|
| IDs, references, types, nature, flags identical across languages | Yes. They are single fields; agents could not edit them, and this was confirmed by diff against HEAD |
| Command vs recommendation, prohibition vs warning | Checked per claim against the Arabic verb; 95 `intensity_change` and 33 `classification_mismatch` issues. Classification mismatches *in the Arabic itself* stay open (e.g. 007-p02, 018-c02 and 033-p01 have a type that differs from their wording) |
| Faith/belief, tawheed, Hereafter terms | Glossary G01–G76 applied; 0 "avoid" forms left |
| Conditional and context-specific teachings | Restored where so/en had dropped the condition (`omitted_qualification` 277) |
| Arabic integrity | `TEXT_INTEGRITY` and `UNTRANSLATED_TEXT` pass for all 114 files |
| Placeholders | 0 untranslated placeholders in production files (`validate_content`) |

## 6. Verse wording in the Arabic master (needs an editor or scholar)

- The Phase 11 tool compared the Arabic only with the verse fragments that al-Sa'di quotes in braces. It reported 0 findings.
- Several agents found Arabic text that still repeats Quranic wording. The tool now also reads the verses quoted in the cached Ibn Kathir text, and parentheses.
- With that wider source it finds **94 runs of 4 or more words**. There are 110 open Arabic issues in all: 93 `verse_wording` issues (68 added by the coordinator, 25 from the agents), plus classification mismatches, unresolved religious points and style.
- Some of the 94 runs are fixed lists or terms that cannot be paraphrased, for example the names of the four forbidden things in 005-p06. Others are clearly quotations, with runs of up to 9 words.
- The so/en text of these claims is already paraphrased. The Arabic was **not** changed in Phase 12, because the phase forbids changing the Arabic meaning.
- An Arabic editor or the scholar must rephrase each one or confirm it is acceptable. After any Arabic change, run `verse_overlap 4`, update the audit record, and re-link the translations.

## 7. App testing (web preview, release build with `ALLOW_UNVERIFIED`, browser pane)

| Check | Result |
|-------|--------|
| Schema v2 files load | Pass (list and details) |
| Somali selection, list and details | Pass: LTR, draft banner |
| Arabic selection | Pass: full RTL. Paragraphs right-aligned, back arrow mirrored, numbered items RTL, references with Arabic and digits ("الآيات 1–7") in the right order |
| English selection | Pass |
| Light / dark theme | Pass (Arabic in dark, English in light) |
| Small screen 320×640 | Pass for details. **List: issue found, fixed** (next row) |
| Text scaling 145% and 160% | Details: no overflow, long text wraps. **List: at 320 dp and 160%, a one-word Arabic Surah name broke mid-word ("الإخلا / ص"), which breaks the letter joins.** Fixed in `SurahListItem`: the Arabic name moves to its own line when the two names do not fit side by side. Where both names fit, the Arabic name keeps its full width, so English names no longer break at hyphens either ("Al-Fatiha / h" before). A widget test covers this and fails without the fix. Rebuilt and re-checked in the browser at 320 dp and at pane width with 160% text: no broken words and no console errors |
| Long Surah (Al-Baqarah, 21 claims) | Pass: scrolls to the end with no console errors |
| Short Surah (Al-Ikhlas) | Found through search; layout as above |
| Large screens | Earlier phases' widget matrix; not re-checked by hand |

**Not tested:** Android or iOS devices and emulators (none available), and screen readers.

## 8. Checks run (actual output)

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | 0 errors, 11 warnings (7 EMPTY_SECTION_UNDECLARED, 4 SOURCE_EDITION, as before): PASSED |
| `dart run scripts/validate_content.dart --production` | FAILED as intended: NOT_VERIFIED 4,869, TRANSLATION_NOT_APPROVED 342, EMPTY_SECTION_UNDECLARED 7, SOURCE_EDITION 4 |
| `dart run scripts/translation_review.dart --check` | Records complete, documents up to date |
| `dart run scripts/translation_link.dart --list` | 0 stale links |
| `dart run scripts/content_audit.dart --check` | Audit records complete, documents up to date |
| `dart run scripts/validate_l10n.dart` | 0 errors, 0 warnings |
| `flutter analyze` | No issues |
| `flutter test` | All tests passed (969; run after the data changes, re-run after the last widget change) |

## 9. Outstanding before any release

1. **Native-speaker language review** of Somali (and English) by a person, recorded as a `language_reviewed` history step with a real reviewer ID (B-01). The one open Somali issue (113-p01, the word for "one who casts the evil eye") needs a native speaker.
2. **Meaning review** against the Arabic by a bilingual reviewer or scholar (`meaning_reviewed`), and then `approved`.
3. **Arabic master:**
   - Scholar review and source check (Phase 11 outstanding items).
   - The 110 open Arabic issues, including 93 verse-wording runs and the 41 unresolved religious claims.
4. **Open glossary questions TQ-01 to TQ-06**, for example "the polytheists" vs "those who associate partners", and the remaining transliterated names (Hud, Salih, Shu'ayb, Yahya, Ilyas, Idris).
5. On-device tests (Android, iOS, screen readers).

## 10. Production readiness

**Not ready.** The production gate fails, as it should. Nothing is human-reviewed or approved in any language, and the Arabic master is an unapproved draft. The translations are now consistent with the Arabic draft and are tracked by version and hash. They are ready for a human language and meaning review, not for release.
