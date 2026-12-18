# CONTENT_VERIFICATION_REPORT — Phase 11 religious content audit

Date: 2026-12-18. Authorised by the owner ("Phase 11 — Independent Religious Content Verification & Tafsir Audit").

> **What this phase is and is not.** Phase 11 compared every drafted claim of all 114 Surahs with the cached digital text of the approved Tafsir works it cites, corrected what the text clearly showed to be wrong, and prepared everything a qualified scholar needs. It was carried out by AI (Claude and AI sub-agents working under one written brief). **It is not independent and not human.** No person checked the audit, no qualified scholar has reviewed any content, and **no Surah, item or reference is `verified`.** Every Surah stays `draft` with `aiAssisted: true` and an empty review history. Source verification (A), technical validation (B) and religious approval (C) are separate (CONTENT_VERIFICATION_WORKFLOW.md §13); this phase advanced A (by AI only) and B. C has not started.

Related documents (all generated from the audit records unless marked):
- [CONTENT_VERIFICATION_MATRIX.md](CONTENT_VERIFICATION_MATRIX.md): one row per Surah.
- [CONTENT_CLAIM_AUDIT.md](CONTENT_CLAIM_AUDIT.md): one row per claim; full records in `reports/audit/NNN.md`.
- [CONTENT_CORRECTIONS_LOG.md](CONTENT_CORRECTIONS_LOG.md): every correction with the original text.
- [reports/audit/OPEN_QUESTIONS.md](reports/audit/OPEN_QUESTIONS.md): questions, source differences, removals.
- [SCHOLAR_REVIEW_PACKAGE.md](SCHOLAR_REVIEW_PACKAGE.md) and [CONTENT_RELEASE_READINESS.md](CONTENT_RELEASE_READINESS.md) (hand-written).
- Source data: `content/audit/claims/NNN.json` (114 files).

## 1. Review of previous work (§1)

| Item | Finding |
|------|---------|
| CLAUDE.md, CONTENT_GUIDELINES.md, TAFSIR_SOURCES.md, DATA_MODEL.md, CONTENT_VERIFICATION_WORKFLOW.md, CONTENT_REVIEW_CHECKLIST.md, SURAH_CONTENT_TEMPLATE.json/.md, PILOT_CONTENT_REPORT.md, PILOT_REVIEW_MATRIX.md | Present and read. CLAUDE.md still said "Phase 10 set up, no batch authorized" (out of date; updated) |
| CONTENT_PRODUCTION_TRACKER.md | Present, generated, up to date |
| 11 batch reports (`reports/content/BATCH_10_01…11_REPORT.md`) | Present |
| 114 research documents | Present: 110 in `content/research/`, 4 pilot records in `content/pilot/` |
| 114 JSON files | Present; all `draft`, `aiAssisted: true`, no review history, no approval fields |
| **CONTENT_PRODUCTION_REPORT.md** | **Missing.** ROADMAP Phase 10 names it as a final deliverable; it was never written. Not created here (it is a Phase 10 summary); see §16 |
| Documented limitations carried in | Ibn Kathir not consulted in most batches; editions unconfirmed (B-03); no reviewer (B-01); 7 undeclared empty sections; open scholar questions from every batch |

## 2. Method

1. **Audit packet tool** (`tool/research/audit_packet.dart`, new): prints each claim (overview or teaching, Arabic and English) next to the cached text of **every entry its references cite**. Every one of the 3,820 original references had cached text; no source was unavailable.
2. **Claim-by-claim audit:** 12 AI sub-agents (Surah groups 1–5, 6–11, 12–21, 22–26, 27–33, 34–39, 40–47, 48–57, 58–67, 68–77, 78–93, 94–114) followed one written brief. For each claim and each reference they recorded a result (verified / partially_verified / unsupported / source_unavailable / incorrect_reference), the location read, a short evidence paraphrase, and judgements on classification, context and repetition. They read Ibn Kathir and other uncited entries where legal, theological or disputed points needed a second source.
3. **Corrections** were applied to the drafts only where the cached text clearly showed the error and the fix, with the original kept in the record. No item was removed and none was added.
4. **Verse-wording pass:** several auditors found Arabic text repeating Quranic wording. A new scan (`tool/research/verse_overlap.dart`) compared every Arabic text with the verse wording that al-Saʿdi quotes in the cache. It found 188 runs of 4+ shared consecutive words in 141 claims. Four sub-agents rewrote them as Tafsir paraphrase (and Somali/English that were verse translations). The re-scan reports **0**.
5. **Coordinator checks (me):** generated the reports from the records; spot-checked sensitive corrections against the cache (e.g. 045-c01 Ibn Kathir 45:14; 004-p02 al-Saʿdi 4:19; 024-p02; 092-c02); removed 11 internal drafting notes from user-facing overviews; reworded one text that tripped the placeholder check (062-p01).

**Limits of the method (read before relying on the results):**
- AI judged AI-written drafts, using the same model family. Errors that the drafting model and the auditing model share can survive.
- Evidence is from digital copies (QuranEnc, Quran.com), not the selected printed editions (B-03). No page numbers exist or were invented.
- Long entries were read with character caps; where the relevant part was not read, auditors were told to mark `partially_verified`, not `verified`.
- **Auditor strictness varied.** The share of claims marked partial ranged from 11 % (Surahs 1–5) to 53 % (48–57), mostly because some auditors marked an overview partial whenever any statement lacked its own reference. Compare results across Surah groups with care.
- Ibn Kathir was read for only **60 of 986 claims** (where cited or needed for a legal or disputed point). It was not used as a systematic second source.

## 3. Final report (§20)

| # | Measure | Result |
|--:|---------|--------|
| 1 | Surahs audited | **114 / 114** (records for all; `content_audit.dart --check` confirms every current claim has one) |
| 2 | Overviews examined | **114** |
| 3 | Commands and guidance examined | **484** |
| 4 | Prohibitions and warnings examined | **388** |
| — | Claims in total | **986**: 782 `verified` (supporting text found), 201 `partially_verified`, **0 unsupported**, 3 `incorrect_reference` (090-c01, 101-p01, 105-c01; all fixed). Results are as found, before correction |
| 5 | References verified | **3,581** of 3,820 original references |
| 6 | References partially verified | **229** |
| 7 | Unsupported claims | **0** claims; **9 references** unsupported (overview refs 26:1 ×3, 53:29 ×3, 55:8–9 ×3: moved or removed) |
| 8 | Incorrect references | **1** reference (al-Muyassar 90:11 → 90:11–13); 3 claims whose support sat in an uncited verse (ranges widened) |
| 9 | Corrections made | **273 claims** changed in **91 Surah files** (contentVersion +1 each): 224 rewordings, 40 reference fixes or additions, 4 `nature` corrections, 5 flags added; 175 of them removed Quranic wording; 11 removed internal drafting notes from overviews. **0 removals.** 3 corrections not made for lack of evidence (009-overview, 062-p02, 076-overview) |
| 10 | Unresolved issues | **109**: 106 question entries for the scholar (some items appear at both claim and Surah level) + 3 corrections pending evidence. Also 127 recorded differences between sources (26 material), 16 classification questions, 7 undeclared empty sections |
| 11 | Tafsir sources actually accessed | Cached digital copies downloaded in Phases 9–10 (2026-12-02 / 12-18): al-Mukhtasar (QuranEnc `arabic_mokhtasar`), al-Muyassar (Quran.com 16), al-Saʿdi (Quran.com 91) for every cited entry; Ibn Kathir (Quran.com 14) where cited or needed (60 claims) |
| 12 | Source accessibility limitations | No printed edition consulted (B-03); no page numbers; long entries read with caps; known gaps in the digital texts (missing or duplicated verse headers, recorded per Surah in the research documents); QuranEnc gives no version for al-Mukhtasar |
| 13 | Automated validation | See §6 |
| 14 | Files created and modified | See §7 |
| 15 | Human scholarly review requirements | See SCHOLAR_REVIEW_PACKAGE.md |
| 16 | Production readiness | **Not releasable.** See CONTENT_RELEASE_READINESS.md |

Flags before → after the audit: `legal_ruling` 54 → 55, `disputed` 7 → 12, `context_sensitive` 55 → 58.

## 4. Main findings

1. **No fabricated support was found.** Every claim had at least one cited entry that supports its core, and no cited source was missing. The drafts' main weaknesses were wording and scope, not invented teachings.
2. **Quranic wording in content (most serious).** 175 claims repeated verse wording, mostly in Arabic, some as English or Somali verse translations. This broke the project's first rule. All found runs of 4+ words are gone, but the scan is a heuristic: shorter echoes and paraphrased translations need a human eye (risk R-05).
3. **Overviews:** most "partial" results come from overview statements (stories, themes, place of revelation) that no cited entry covered. Many were fixed by adding the entry that states them; others remain partial and are listed per Surah.
4. **Lost qualifications and attributions** (e.g. 004-p02's exception, 029-c04's exception and two readings, 062-p01 "only during the prayer", 072-p02 readings merged, 081-p01 title wider than the sources, 021-p04 scope). Fixed where the sources state them.
5. **Unsupported `nature`:** 4 items called obligation or recommendation without a source ruling; set to `null`. One ruling from al-Saʿdi alone was removed from 092-c02 (now a scholar question).
6. **Classification:** no explicit ↔ derived type was changed. 16 items need the scholar's decision, chiefly singular commands to the Prophet ﷺ ("Say", 30:30, 33:1, 112–114) where the batches were inconsistent.
7. **Repetition:** no exact duplicates; 164 claims overlap other items (159 partial overlaps, 2 artificial splits, 2 generic, 1 duplicate). None was merged or removed: that is a selection decision for the scholar. No Surah was padded to reach 10 items.
8. **Errors in my own Batch 10.11** were caught (101-p01 and 105-c01 references, 113-p01 title wider than the sources, editorial sentences in overviews).

## 5. Points needing particular care (§7)

Material source differences (26) cover, among others: whether writing debts is obligatory (2:282), night prayer (73:20), the slaughter tasmiyah (6:121), fleeing battle (8:15–16), 29:46's exception, face covering in 33:59, 45:14 and abrogation (Ibn Kathir), 53:38–39 and whether others' deeds benefit the dead, the Makkan/Madinan label of 76 and 83. All are listed in reports/audit/OPEN_QUESTIONS.md. No consensus was asserted where the sources differ.

## 6. Automated validation (§14)

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 11 warnings (4 `SOURCE_EDITION`, 7 `EMPTY_SECTION_UNDECLARED`) |
| `dart run scripts/validate_content.dart --production` | **FAILS as intended**: `NOT_VERIFIED` 4,869, `EMPTY_SECTION_UNDECLARED` 7, `SOURCE_EDITION` 4 |
| `dart run scripts/content_audit.dart --check` | Audit records complete; documents up to date |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 / 0) |
| `dart run tool/research/verse_overlap.dart 4` | 0 findings |
| `flutter analyze`, `dart analyze tool/research/` | No issues found |
| `flutter test` | **936 / 936 passed** (928 before; +8 new tests) |
| `dart format .` | 0 files changed |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` |

**Validator improvements:**
- New `DUPLICATE_CONTENT` warning: the same explanation twice anywhere, or the same title twice in one Surah. It found none.
- New audit-record checker (`scripts/content_audit.dart`, `lib/data/validators/content_audit.dart`). It reports:
  - a claim without a record, or a record for a claim that no longer exists;
  - invalid result values;
  - an auditor field that does not say "AI" and "not a human";
  - a version mismatch.
- New test (`content_audit_test.dart`) that fails if any Surah, item or reference status is above `draft`, or if any history entry or approval field is filled.
- The other requirements in §14 were already covered by existing codes: missing Surahs, missing fields, duplicate teaching IDs, invalid classifications, invalid verse ranges, missing references, invalid states, version consistency, missing review records, unapproved content in production, possible verse text, and Surah numbering. See DATA_MODEL.md §7.
- Structural validation remains separate from religious accuracy. No release protection was changed.

## 7. Files

- **Created:**
  - `content/audit/claims/001–114.json`
  - `reports/audit/001–114.md`
  - `reports/audit/OPEN_QUESTIONS.md`
  - CONTENT_VERIFICATION_MATRIX.md
  - CONTENT_CLAIM_AUDIT.md
  - CONTENT_CORRECTIONS_LOG.md
  - this report, SCHOLAR_REVIEW_PACKAGE.md, CONTENT_RELEASE_READINESS.md
  - `tool/research/audit_packet.dart`, `tool/research/verse_overlap.dart`
  - `lib/data/validators/content_audit.dart`, `scripts/content_audit.dart`
  - `test/data/content_audit_test.dart`
- **Modified (content):**
  - 91 Surah files in `assets/data/surahs/`, with contentVersion 1 → 2 and statuses unchanged;
  - CONTENT_PRODUCTION_TRACKER.md (regenerated).
- **Modified (code and tests):**
  - `lib/data/validators/surah_validator.dart` (`DUPLICATE_CONTENT`)
  - `test/data/validator_test.dart`
  - `test/data/pilot_content_test.dart` (accepts the 12-18 access date on references the audit added to Surahs 1–10)
- **Modified (docs):** CONTENT_GUIDELINES.md (§15 lessons), CONTENT_VERIFICATION_WORKFLOW.md (§13), CONTENT_REVIEW_CHECKLIST.md, DATA_MODEL.md (§7, §7.1), CLAUDE.md, ROADMAP.md.
- **Not changed:**
  - earlier reports and research documents (the audit trail stays intact);
  - verification statuses, history and approval fields;
  - the release gate.
- The research documents in `content/research/` describe the drafts as first written. The corrections are in the audit records and the corrections log.
- **Not committed:** nothing is committed yet. The Tafsir cache and draft scripts stay git-ignored.

## 8. Why nothing is `under_review`

The brief asked to mark content awaiting scholarly approval as `under_review`. In this data model, a status must match the latest `verification.history` entry, and every entry needs a real reviewer ID (`R-NN`), date and role. No reviewer exists (B-01), so setting `under_review` would mean fabricating a review record. It was not done. The package is ready, and the first real reviewer moves each Surah to `under_review` with their own history entry (SCHOLAR_REVIEW_PACKAGE.md §4).

## 9. Completion (§18)

| Criterion | Status |
|-----------|--------|
| All 114 Surahs through the documented audit | ✅ AI-assisted |
| Every substantive claim has an audit record | ✅ 986 / 986 |
| References examined where access permits | ✅ 3,820 / 3,820 against the cached digital text; ❌ no printed edition |
| Unsupported claims identified | ✅ none at claim level; 9 unsupported references handled |
| Incorrect references corrected or flagged | ✅ |
| Direct vs derived reviewed | ✅ reviewed; 16 decisions left to the scholar |
| Artificial and repetitive content identified | ✅ recorded; not merged (scholar's selection) |
| Corrections documented | ✅ CONTENT_CORRECTIONS_LOG.md |
| Automated validation executed | ✅ §6 |
| Matrix covers 114 Surahs | ✅ |
| Scholar review package complete | ✅ |
| Unresolved religious questions documented | ✅ |
| No fabricated approvals | ✅ (enforced by test) |
| **Religious approval** | ❌ **not started: no qualified reviewer (B-01)** |

Phase 11 is technically complete as an AI-assisted audit. Phase 12 (translation) must not begin until the owner approves and, under the project rules, the Arabic content is approved by a scholar.
