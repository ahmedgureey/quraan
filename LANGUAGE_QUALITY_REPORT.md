# Language Quality Report: Phase 13 (Multilingual Proofreading & Linguistic QA)

Date: 2026-12-18. Scope: all 114 Surahs, 986 claims, in Somali (so), Arabic (ar) and English (en).

> **AI-assisted proofreading, not a human review.** Every edit in Phase 13 was made by AI (Claude). No qualified Somali, Arabic or English editor and no scholar has reviewed the result. Proofreading statuses stop at `corrected`. Qualified language review and religious meaning review are `pending` for all 114 Surahs. No reviewer, qualification or date was recorded. Every Surah stays `draft`, and every language stays `translated` (AI).

Detailed reports: [SOMALI_PROOFREADING_REPORT.md](SOMALI_PROOFREADING_REPORT.md), [ARABIC_PROOFREADING_REPORT.md](ARABIC_PROOFREADING_REPORT.md), [ENGLISH_PROOFREADING_REPORT.md](ENGLISH_PROOFREADING_REPORT.md), [CROSS_LANGUAGE_CONSISTENCY_REPORT.md](CROSS_LANGUAGE_CONSISTENCY_REPORT.md). The full list of corrections is in [LANGUAGE_CORRECTIONS_LOG.md](LANGUAGE_CORRECTIONS_LOG.md) (generated), with the before and after text of every edit in `reports/proofreading/NNN.md`.

## 1. Starting point

- All 114 Surahs had text in all three languages: no missing translations, empty fields or placeholders. Somali and English had been checked against the Arabic in Phase 12.
- An automatic scan before editing found:
  - few typographic problems: one Arabic reference in Arabic-Indic digits (017), and 4 so/en fields starting with a lower-case scholar name (107);
  - long English sentences (32 fields over 45 words);
  - Arabic diacritics that were light everywhere (no field above 15%).
- The Phase 12 log left 110 Arabic issues open, 93 of them Quranic wording repeated in the Arabic text, and 41 unresolved religious claims. Phase 13 had no human review records to build on, so none existed.

## 2. Method

1. **Infrastructure first.**
   - Proofreading records: `content/proofreading/NNN.json`, kept outside the app assets. Each has a status per track and an item per claim. Each edit stores the complete before and after text and a type, and items list open findings.
   - A validator and generator: `scripts/proofreading.dart`.
   - New validator checks: control and zero-width characters are now `TEXT_INTEGRITY` errors, and a new `TEXT_TYPOGRAPHY` warning covers typography.
   - Baseline logic, so that the Phase 11 audit hash and the Phase 12 translation records still check against the text they actually reviewed (DATA_MODEL.md §7.3).
2. **Eight AI proofreading agents.** Each took one range of Surahs (1–8, 9–21, 22–32, 33–42, 43–56, 57–70, 71–89, 90–114) and followed one written brief. They proofread every claim in all three languages. They rewrote Arabic that repeated verse wording, re-checked so/en after each Arabic change, and recorded religious and cross-language doubts as findings instead of changing the meaning.
3. **Coordinator pass (also AI):**
   - Checked that only so/ar/en strings of overview, titles and explanations changed: IDs, verses, references, types, natures, flags and verification are identical to the previous commit.
   - Made conventions uniform across the agents' ranges: scholar names at the start of a sentence capitalised (209 fields), and the Somali spellings *dambi* and *keligiis* (18 fields).
   - Fixed a line-break problem found in the app test (§6).
   - Raised `contentVersion` by 1 and re-linked every translation to the new Arabic hash.

## 3. Results (from `dart run scripts/proofreading.dart --stats`)

| | Somali | Arabic | English |
|---|---:|---:|---:|
| Claims proofread | 986 | 986 | 986 |
| Claims with at least one correction | 565 | 207 | 491 |
| Edits | 636 | 217 | 516 |
| Major edits | 40 | 114 | 18 |
| Status (114 Surahs) | `corrected` (AI) | `corrected` (AI) | `corrected` (AI) |

Total edits: 1,369. Open findings: 23 linguistic, 1 semantic, 46 religious. The cross-language track is `corrected` (AI) in all 114 Surahs. Qualified language review and meaning review are `pending` in all 114.

| Edit type | so | ar | en |
|---|---:|---:|---:|
| capitalization | 349 | 0 | 341 |
| consistency (so/en made to match the Arabic) | 142 | 5 | 62 |
| grammar | 123 | 45 | 24 |
| spelling | 77 | 0 | 1 |
| word_choice | 70 | 2 | 24 |
| sentence_structure | 64 | 18 | 72 |
| terminology | 44 | 5 | 77 |
| readability | 17 | 13 | 24 |
| punctuation | 13 | 22 | 12 |
| verse_wording | 6 | 134 | 6 |
| diacritics / digits | 0 | 10 / 3 | 0 |

(The type counts come from the records. An edit can have several types. The digits count includes the two range rewrites in §6.)

## 4. Assessment by language

| Language | Quality now (AI view) | Main remaining risk |
|---|---|---|
| Somali | Grammar, spelling and terms made uniform with the glossary. The speaker of each statement is restored (Allah, the Prophet ﷺ) where the text had turned it impersonal. Long sentences are split | Not reviewed by a native speaker. 8 word choices flagged for a native editor (e.g. *awliyo* → allies, *cayn-dhaliyuhu*). Natural style is the hardest thing for AI to judge |
| Arabic | Every verse-wording run the tool finds is gone, except one fixed list of names (005-p06). Grammar, punctuation (، ؛ ؟) and hamza are corrected, and diacritics are only where they prevent a misreading (highest share 13%) | 134 rewrites of verse wording need an Arabic editor's confirmation that the meaning is identical. The tool cannot see verses that the cached Tafsir does not quote (§5 of the Arabic report) |
| English | Capitalisation, "prohibited" for نهى and "commanded" for أمر used throughout, glossary terms applied, and long sentences split | Not reviewed by a professional English editor. TQ-02/03/08 are open |

## 5. Automated validation (actual output)

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | 0 errors, 11 warnings (7 EMPTY_SECTION_UNDECLARED, 4 SOURCE_EDITION; both existed before). 0 TEXT_TYPOGRAPHY, 0 TEXT_INTEGRITY: PASSED |
| `dart run scripts/validate_content.dart --production` | FAILED, as it must: NOT_VERIFIED 4,869, TRANSLATION_NOT_APPROVED 342, EMPTY_SECTION_UNDECLARED 7, SOURCE_EDITION 4 |
| `dart run scripts/proofreading.dart --check` | Records complete, documents up to date |
| `dart run scripts/translation_review.dart --check` | Records complete, documents up to date |
| `dart run scripts/content_audit.dart --check` | Complete. Undoing the recorded Arabic edits gives exactly the audited hash for every Surah |
| `dart run scripts/translation_link.dart --list` | 0 stale links |
| `dart run tool/research/verse_overlap.dart 4` | 2 findings, both the fixed list in 005-p06 (recorded) |
| `dart run scripts/validate_l10n.dart` | 0 errors, 0 warnings |
| `flutter analyze` | No issues |
| `flutter test` | See the final report in chat |

The checks now cover:
- missing translations and empty fields;
- duplicate and unknown IDs;
- glossary "avoid" forms;
- invalid Unicode, control and zero-width characters, and bidi controls;
- typography (spacing, punctuation, Arabic punctuation and digits, capitalisation);
- the RTL direction of `ar` (unit test);
- localization keys (`validate_l10n`);
- untranslated placeholders and unapproved language status (production gate);
- source content version and hash (`TRANSLATION_SOURCE_CHANGED`);
- that a proofreading status above `corrected` has a real reviewer entry.

References and classifications are single fields shared by the three languages, so they cannot differ between languages. **Automated checks cannot establish grammatical correctness, natural style or religious accuracy.**

## 6. Application rendering (web preview, release build, browser pane)

| Check | Result |
|-------|--------|
| Arabic RTL: list, search, details, overview, commands, prohibitions | Right-aligned, mirrored back arrow, numbered items, reference chips ("الآية 2") correct |
| Diacritics and ﷺ | Render correctly in Noto Naskh Arabic (أُمر, ﷺ); no missing glyphs, no reversed characters |
| Mixed Arabic and digits | Correct order. **Found:** the range "(17: 22–39)" broke after the dash, leaving "39)" alone on the next line. Fixed by writing "في الآيات من 22 إلى 39" in 017 and 006 (recorded edits). Rebuilt and re-checked at 320 dp and 160%: the range now wraps cleanly |
| Dark mode, 320×640, text at 160% | Arabic dark theme readable; long paragraphs wrap; no overflow; no console errors |
| Somali and English wrapping, list layout | Checked at 320 dp and 160%. The Phase 12 list fix (Arabic names never split) holds |
| Light mode, large screens | Light mode checked in Phase 12 and on this build in Somali; large screens via the widget test matrix |

**Not tested:** Android and iOS devices (none available), and screen readers.

## 7. Outstanding before release

1. **Qualified human language review** (`languageReview`) for each language, especially:
   - native Somali review of style and the 8 flagged words;
   - an Arabic editor's check of the 134 verse-wording rewrites and 45 grammar edits.
2. **Religious meaning review** (`meaningReview`) by a scholar:
   - the 46 religious findings (mostly carried over from Phases 11–12: classification questions, disputed rulings, Makki/Madani labels);
   - the semantic finding 045-c03 (who the pronoun in حكمه refers to);
   - the new finding 021-overview (Mary listed after "prophets").
3. **Glossary questions TQ-01 to TQ-08.**
4. Everything Phase 11 and 12 left open: source check against printed editions (B-03) and scholar approval (B-01).
5. On-device tests.

## 8. Production readiness

**Not ready.** Phase 13 is technically complete: all 114 Surahs have proofreading records in all three languages, automated validation passes, and all corrections are documented. That is not human linguistic or religious approval. The production gate fails, as designed, until real reviewers sign off.
