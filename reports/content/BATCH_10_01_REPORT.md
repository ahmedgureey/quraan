# BATCH 10.1 REPORT — Surahs 001–010

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-02. Authorised by the owner ("Execute Phase 10.1 — Surahs 001–010 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Status before | Work done |
|-------|-----:|---------------|-----------|
| 001 Al-Faatixah | 7 | Phase 9 pilot draft | Reviewed against the methodology; **no change** (already met it) |
| 002 Al-Baqarah | 286 | Phase 9 pilot draft | **Ibn Kathir check added** for all 20 items (22 references); 002-c10 also flagged `disputed`; notes updated. Text unchanged; IDs unchanged |
| 003 Aal-Cimraan | 200 | pending | New draft |
| 004 An-Nisaa' | 176 | pending | New draft |
| 005 Al-Maa'idah | 120 | pending | New draft |
| 006 Al-Ancaam | 165 | pending | New draft |
| 007 Al-Acraaf | 206 | pending | New draft |
| 008 Al-Anfaal | 75 | pending | New draft |
| 009 At-Tawbah | 129 | pending | New draft |
| 010 Yuunus | 109 | pending | New draft |

Research documents:
- **New Surahs:** `content/research/003-aal-imran.md` … `010-yunus.md`
- **Pilot Surahs:** `content/pilot/001-…`, `002-…`

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (3–10) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys (3–10) and direct verification of every selected verse |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse in 3–10 (≈ 140 verses) |
| Ibn Kathir | Quran.com resource 14 | Al-Baqarah selected verses only (22 passages) |

All texts were downloaded on 2026-12-02 with `tool/research/fetch_tafsir.dart`.

**Method:**
- Each whole-Surah survey (all 1,180 verses of Surahs 3–10) was done by a research subagent working only from the downloaded files.
- Each selected verse was then re-read directly in the three works before drafting.
- Every Surah 3–10 reference set cites al-Mukhtasar, al-Muyassar and al-Saʿdi.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 001 | 6 | 3 | 0 | 6 | 0 | 3 | 2 | 37 |
| 002 | 10 | 10 | 10 | 0 | 8 | 2 | 8 | 85 |
| 003 | 10 | 10 | 8 | 2 | 6 | 4 | 7 | 68 |
| 004 | 10 | 10 | 10 | 0 | 6 | 4 | 8 | 69 |
| 005 | 8 | 7 | 8 | 0 | 6 | 1 | 6 | 50 |
| 006 | 8 | 10 | 6 | 2 | 9 | 1 | 3 | 63 |
| 007 | 10 | 8 | 8 | 2 | 5 | 3 | 0 | 60 |
| 008 | 6 | 9 | 4 | 2 | 5 | 4 | 5 | 52 |
| 009 | 9 | 4 | 4 | 5 | 2 | 2 | 5 | 46 |
| 010 | 7 | 6 | 4 | 3 | 1 | 5 | 1 | 45 |
| **Total** | **84** | **77** | **62** | **22** | **48** | **29** | **45** | **575** |

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Every long-Surah overview says the selection is not exhaustive.

**Short sections are deliberate:** At-Tawbah 4 prohibitions, Yuunus 6, Al-Anfaal 6 commands. No section was padded.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 575 references; 2–6 per item |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal/disputed items have ≥ 2 sources | ✅ (validator and tests) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (793), `CONTENT_PENDING` (102), `SOURCE_EDITION` (4) |
| New rule `DUPLICATE_TEACHING` (same title twice in a section) | Added; no duplicates found |
| `flutter test` | **406/406 passed** (361 before this batch) |
| Release gating | All drafted Surahs refused in release mode (test) |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings. Drafts paraphrase the tafsirs and do not quote verses |

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 3–10.** The methodology requires it for flagged legal and theological items; this was not done in this batch.
3. **Survey completeness:** the whole-Surah surveys were done by subagents. Selected items were re-checked directly; unselected material was not independently re-checked.
4. **Sensitive topics left out deliberately and flagged for the scholar:**
   - 4:34 (nushūz);
   - fighting and treaty verses in 8 and 9;
   - judging by what Allah revealed (5:44–50);
   - polygyny (included but flagged).
5. **Context-sensitive items present:**
   - alliances and confidants (3:28, 3:118, 5:51, 9:23);
   - forgiveness for polytheists (9:113);
   - battle conduct (8:15–16, 8:45–46).

   Each states its context and is flagged.
6. **Commands to the Prophet ﷺ** (3:159, 7:199, 7:205, 8:61, 10:105, 10:109) are marked as such. Extension to the community is attributed to the tafsir that states it, or left to the scholar.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in al-Muyassar's digital text:**
  - 4:67–68 headers missing;
  - 8:63 duplicates 8:62;
  - 9:15 merged into 9:14;
  - a misspelling at 7:106.
- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6 (27 in total for Surahs 3–10).
- Pilot questions for Surahs 1 and 2 remain open.
- The tracker's "Outstanding issues" column summarises them per Surah.

## 9. Files created or modified

- **Created:**
  - `content/research/003-aal-imran.md`, `004-an-nisa.md`, `005-al-maidah.md`, `006-al-anam.md`, `007-al-araf.md`, `008-al-anfal.md`, `009-at-tawbah.md`, `010-yunus.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/002.json` (Ibn Kathir references, one flag)
  - `assets/data/surahs/003.json` … `010.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/pilot/002-al-baqarah.md`
  - `content/tracker_notes.json`
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (code and tests):**
  - `lib/data/validators/surah_validator.dart` (`DUPLICATE_TEACHING`)
  - `test/data/review_record_test.dart`, `pilot_content_test.dart` (now covers all 12 drafted Surahs), `surah_index_test.dart`
  - `test/widget/content_states_test.dart` (pending example moved to Surah 11)
  - `test/widget/pilot_reading_test.dart` (Surahs 3, 4, 7, 9 in Arabic RTL at 320dp and 2.0×)
- **Not changed:** Surahs 011–114 (except the pilot 103 and 112, untouched), app design.

## 10. Actual completion status

| Requirement | Status |
|-------------|--------|
| 10 Surahs with structured drafts (overview, commands, prohibitions) | ✅ draft |
| Every claim referenced, or flagged unresolved | ✅ |
| Explicit and derived distinguished; reasons in notes | ✅ |
| Short sections not padded | ✅ |
| Development validation | ✅ passed |
| Production rejects drafts | ✅ |
| Tracker updated | ✅ |
| Religious review | ❌ not started (no reviewer) |
| Ibn Kathir for 3–10 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.1 is complete as a draft batch.** Batch 10.2 must not start without the owner's authorization.
