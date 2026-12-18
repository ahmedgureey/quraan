# BATCH 10.8 REPORT — Surahs 071–080

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.8 — Quran Content Production for Surahs 071–080 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Revelation (index) | Status before | Work done |
|-------|-----:|------------|---------------|-----------|
| 071 Nuux | 28 | Makkan | pending | New draft |
| 072 Al-Jinn | 28 | Makkan | pending | New draft |
| 073 Al-Muzzammil | 20 | Makkan | pending | New draft |
| 074 Al-Muddaththir | 56 | Makkan | pending | New draft |
| 075 Al-Qiyaamah | 40 | Makkan | pending | New draft |
| 076 Al-Insaan | 31 | Madinan | pending | New draft |
| 077 Al-Mursalaat | 50 | Makkan | pending | New draft |
| 078 An-Naba | 40 | Makkan | pending | New draft |
| 079 An-Naazicaat | 46 | Makkan | pending | New draft |
| 080 Cabasa | 42 | Makkan | pending | New draft |

Verse counts and revelation come from `assets/data/surah_index.json` (381 verses in total).

Research documents: `content/research/071-nuh.md` … `080-abasa.md`.

**Earlier content reviewed:** the pilot and Batch 10.1–10.7 drafts were not changed. Their format, classification rules, reference style and reported-speech wording were reused. Commands addressed only to the Prophet ﷺ stay derived, as in earlier batches (e.g. 068-c02).

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (71–80) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys and direct verification of every selected verse or its covering block |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Three research subagents surveyed all 381 verses, working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly with `tool/research/verses.dart` in al-Mukhtasar and al-Saʿdi, with the covering al-Muyassar block read in full: **92 verses**, listed per Surah in each research document §1.
- **al-Muyassar** covers most of these Surahs in long blocks (headers missing for 6–39 verses per Surah). Each item cites the block that covers its verses, and the note says so.
- **Corrections before saving:**
  - Several Arabic item texts in 071–073 were first drafted too close to the verses' own wording. They were reworded as paraphrase of the tafsir before building (risk R-05).
  - Two reference ranges cited verses that had not been re-read (74:50–51 and 74:54–55 in al-Mukhtasar and al-Saʿdi). They were narrowed to the verses actually read.
  - For 80:1–10, verses 3, 4, 7 and 9 were read before the range was kept.
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 071 | 5 | 2 | 0 | 5 | 0 | 2 | 0 | 31 |
| 072 | 3 | 4 | 0 | 3 | 1 | 3 | 0 | 30 |
| 073 | 6 | 1 | 3 | 3 | 0 | 1 | 1 | 30 |
| 074 | 5 | 3 | 0 | 5 | 0 | 3 | 0 | 33 |
| 075 | 2 | 3 | 0 | 2 | 0 | 3 | 0 | 24 |
| 076 | 5 | 2 | 0 | 5 | 0 | 2 | 0 | 31 |
| 077 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 20 |
| 078 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 12 |
| 079 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 18 |
| 080 | 3 | 1 | 0 | 3 | 0 | 1 | 1 | 22 |
| **Total** | **34** | **19** | **3** | **31** | **1** | **18** | **2** | **251** |

**Flags:**
- `legal_ruling` (1): 073-c01 (night prayer after 73:20; no `nature`, status unresolved).
- `context_sensitive` (1): 080-c01 (the rebuke to the Prophet ﷺ about the blind man).
- `disputed`: none.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive. 071 says the Surah is a narrative; 072 says the jinn's words are not turned into commands; 076 says descriptions of Paradise are not turned into commands.

**No section was padded:** these are mostly short Makkan Surahs of narrative and description of the Hereafter.
- The only explicit items are in 073:20 (commands to the believers) and 72:18 (prohibition).
- An-Naba (078) has 1 + 1; Al-Mursalat (077) and An-Nazi'at (079) have 1 prohibition each; 'Abasa (080) has 1 prohibition.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 251 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal items have ≥ 2 sources | ✅ (validator and tests) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (4131), `CONTENT_PENDING` (32), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **765/765 passed** (714 before this batch) |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings |

**Verse-wording note:** all items use reported or descriptive paraphrase. Items that retell a verse closely should still be checked by a human (risk R-05), especially 071-c05 (Nuh's supplication), 074-p01 (the confession of the people of the Fire) and 080-c01.

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 71–80.** This matters most for 073-c01 (night prayer).
3. **Survey completeness:** unselected material was surveyed by subagents only. Survey-only claims appear only in research documents, marked "per the survey" (e.g. 71:4, 72:1, 72:20, 75:22–23, 75:34–35, 77:1–6, 78:40, 79:1, 79:45).
4. **Night prayer (73:20):** al-Mukhtasar and al-Muyassar say it was lightened; neither says in the text read whether it remains obligatory. al-Saʿdi says the community follows the Prophet ﷺ in rulings and that Allah made it very easy. 073-c01 carries no `nature` and is flagged.
5. **Left out deliberately, held for the scholar:**
   - Nuh's prayer against the disbelievers (71:26–27); al-Muyassar's remark on statues and domes over graves (71:21 block);
   - details about the jinn (72:1–15) and the guarded heavens;
   - 74:6 (three different readings), the named man in 74:11–25, the nineteen (74:30–31);
   - 75:16–19 (revelation) and seeing the Lord (75:22–23);
   - any ruling on vows (76:7);
   - descriptions of Paradise and the Fire across 76–80; the command to Musa (79:17–19);
   - al-Muyassar's ruling on swearing by other than Allah (79:1).
6. **The rebuke in 80:1–10** is worded close to the sources, with the motive they give; the blind man's name is not drafted.
7. **Rulings attributed to one source:** "major shirk" for seeking refuge with the jinn (72:6) is al-Muyassar's; the five prayers named in 076-c05 are al-Mukhtasar's.
8. **Commands to the Prophet ﷺ** stay derived: 73:4, 73:8–10, 74:2–7, 76:24–26.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 71 | al-Muyassar: 18 headers missing |
  | 72 | al-Muyassar: 6 headers missing |
  | 73 | al-Muyassar: 5 headers missing |
  | 74 | al-Muyassar: 39 headers missing. al-Saʿdi: 17 and 36 missing, 5 joins |
  | 75 | al-Muyassar: 23 headers missing. al-Saʿdi: 2 joins |
  | 76 | al-Muyassar: 12 headers missing |
  | 77 | al-Muyassar: 27 headers missing. al-Saʿdi: 5 missing, 1 join |
  | 78 | al-Muyassar: 18 headers missing. al-Saʿdi: 11 missing, 1 join |
  | 79 | al-Muyassar: 30 headers missing. al-Saʿdi: 10, 33 and 46 missing |
  | 80 | al-Muyassar: 27 headers missing. al-Saʿdi: joins 5–10, 34–36 |

- al-Muyassar also has many duplicated adjacent blocks in these Surahs.
- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **17 in total** for Surahs 71–80.
- **Main questions:**
  - After 73:20, is night prayer obligatory or recommended, and how should 073-c01 be worded?
  - May guidance be derived from a prophet's call to his own people (Surah 71)?
  - Is 72:18 rightly an explicit prohibition for the reader, and should al-Muyassar's "major shirk" ruling be shown?
  - Which reading of 74:6 should be used, if any?
  - Should anything about vows be said (76:7)?
  - Is the wording of the rebuke in 080-c01 appropriate, and should it be shown at all?
  - Should seeing the Lord (75:22–23) be included as a belief item?
- Questions from Batch 10.1–10.7 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/071-nuh.md`, `072-al-jinn.md`, `073-al-muzzammil.md`, `074-al-muddaththir.md`, `075-al-qiyamah.md`, `076-al-insan.md`, `077-al-mursalat.md`, `078-an-naba.md`, `079-an-naziat.md`, `080-abasa.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/071.json` … `080.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 71–80)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 82 drafted Surahs; the access date is checked for 11–80.
  - `test/data/surah_index_test.dart`: 32 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 81 (At-Takwir / التكوير).
  - `test/widget/pilot_reading_test.dart`: adds Surah 73.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–070, 081–114, the app code and the design.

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
| Debug APK build | ✅ built |
| Religious review | ❌ not started (no reviewer) |
| Ibn Kathir for 71–80 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.8 is complete as a draft batch.** Batch 10.9 must not start without the owner's authorization.
