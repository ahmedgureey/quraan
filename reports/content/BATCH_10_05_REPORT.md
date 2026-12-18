# BATCH 10.5 REPORT — Surahs 041–050

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.5 — Quran Content Production for Surahs 041–050 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Revelation | Status before | Work done |
|-------|-----:|------------|---------------|-----------|
| 041 Fussilat | 54 | Makkan | pending | New draft |
| 042 Ash-Shuuraa | 53 | Makkan | pending | New draft |
| 043 Az-Zukhruf | 89 | Makkan | pending | New draft |
| 044 Ad-Dukhaan | 59 | Makkan | pending | New draft |
| 045 Al-Jaathiyah | 37 | Makkan | pending | New draft |
| 046 Al-Axqaaf | 35 | Makkan | pending | New draft |
| 047 Muxammad | 38 | Madinan | pending | New draft |
| 048 Al-Fatx | 29 | Madinan | pending | New draft |
| 049 Al-Xujuraat | 18 | Madinan | pending | New draft |
| 050 Qaaf | 45 | Makkan | pending | New draft |

Verse counts and revelation come from `assets/data/surah_index.json` (457 verses in total).

Research documents: `content/research/041-fussilat.md` … `050-qaf.md`.

**Earlier content reviewed:** the pilot and Batch 10.1–10.4 drafts were not changed. Their format, classification rules, reference style and reported-speech wording were reused. Where a teaching repeats an earlier one, the note cross-references it (041-c06 / 045-c04; 041-c02 / 046-c03; 031-c01 / 046-c01).

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (41–50) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys (41–50) and direct verification of every selected verse (or its covering block) |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse, except where its headers are misaligned (see below) |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Research subagents did the whole-Surah surveys (all 457 verses), working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly with `tool/research/verses.dart`: **98 selected verses** in all three, plus neighbouring or covering blocks where alignment or meaning needed checking (al-Saʿdi 43:31, 33, 35, 37; al-Mukhtasar and al-Muyassar 44:10, 44:16; al-Mukhtasar 46:15 in full; 48:26 in full in all three). Each research document §1 lists the verses.
- **Where al-Muyassar has no header for a verse**, its covering block is cited and the item's note says so: 44:3 (cited as 44:2–8), 50:25 (cited as 50:24–26).
- **al-Saʿdi header shift in Surah 43:** around 43:32–37 its blocks contain the commentary on the next verse. al-Saʿdi is therefore **not cited** for 43:32 (043-p06) and 43:36 (043-p04); those items cite al-Mukhtasar and al-Muyassar only.
- **Claims corrected before saving** after re-reading the cache:
  - 042-p01: an al-Muyassar gloss on 42:13 did not match the text and was replaced.
  - 044 research §5: the description of the smoke (44:10–16) was rewritten from the texts actually read.
  - 043 research §1: the description of the al-Saʿdi shift was corrected.
  - 049 research §4: an unsupported phrase ("for authorities") was removed.
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 041 | 6 | 6 | 1 | 5 | 1 | 5 | 0 | 45 |
| 042 | 6 | 4 | 2 | 4 | 1 | 3 | 1 | 45 |
| 043 | 5 | 6 | 0 | 5 | 1 | 5 | 0 | 40 |
| 044 | 3 | 3 | 0 | 3 | 0 | 3 | 0 | 29 |
| 045 | 4 | 4 | 1 | 3 | 0 | 4 | 1 | 33 |
| 046 | 5 | 4 | 1 | 4 | 0 | 4 | 0 | 36 |
| 047 | 6 | 5 | 1 | 5 | 1 | 4 | 1 | 45 |
| 048 | 4 | 3 | 0 | 4 | 0 | 3 | 2 | 33 |
| 049 | 8 | 9 | 4 | 4 | 7 | 2 | 1 | 66 |
| 050 | 6 | 3 | 0 | 6 | 0 | 3 | 0 | 45 |
| **Total** | **53** | **47** | **10** | **43** | **11** | **36** | **6** | **417** |

**Flags:**
- `legal_ruling` (2): 042-c06 (pardon / retaliation), 049-c03 (reconciliation; the fighting clause is not drafted).
- `context_sensitive` (5): 045-c01, 047-c04, 048-c02, 048-c04, 049-c03.
- `disputed`: none.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive. The overviews of 047 and 048 state that fighting and spoils rulings are not summarised.

**No section was padded.**
- Ad-Dukhan (044) has 3 + 3, Al-Fath (048) 4 + 3 and Qaf (050) 6 + 3.
- 043, 044, 048 and 050 have no explicit commands.
- Al-Hujurat (049), with many direct imperatives to believers, has the most explicit items (4 + 7).

**Validator:** no `INVALID_NATURE` error this time. Derived warnings with a nature use `warning`, never `belief`.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 417 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal items have ≥ 2 sources | ✅ (validator and tests) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (3034), `CONTENT_PENDING` (62), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **612/612 passed** (561 before this batch) |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` (not installed or run on a device) |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings |

**Verse-wording note:** all items use reported or descriptive paraphrase. Rhetorical questions and Hereafter speech (43:20, 45:24, 50:24) are reported as statements, not quoted. A human reviewer should still check for residual verse wording (risk R-05).

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 41–50.** The methodology requires it for flagged legal and theological items. This matters most for 042-c06, 045-c01 (abrogation question) and 049-c03.
3. **Survey completeness:** the whole-Surah surveys were done by subagents. Selected items were re-checked directly; unselected material was not independently re-checked.
4. **Left out deliberately, held for the scholar:**
   - 47:4 (captives), 47:20, 47:31 and 47:35 (fighting and peace);
   - 48:15–25 (spoils and fighting), 48:17 (exemptions);
   - the "stern against the disbelievers" clause of 48:29 (al-Mukhtasar limits it to those at war);
   - the fighting clause of 49:9;
   - the equal-retaliation permission in 42:40;
   - the timing of the smoke (44:10–16);
   - 43:61 ('Isa as a sign of the Hour);
   - any ruling from the "thirty months" or "forty years" in 46:15;
   - any interpretation of the letter Qaf.
5. **Commands to the Prophet ﷺ** are kept as derived guidance unless a tafsir extends them: 45:18, 46:35, 47:19, 50:39, 50:45. For 47:19 al-Saʿdi calls knowledge of tawhid an obligation on every person, so its nature is `obligation` while the type stays derived.
6. **Explicit classifications that need confirmation:**
   - 42:13 (establish the religion, do not divide): reported as given to the prophets.
   - 45:14 (forgive): conveyed through the Prophet ﷺ; al-Saʿdi calls it a command to believers.
   - 46:15 ("We enjoined man"): classed explicit as 031-c01 was.
7. **Readings that differ between the tafsirs** are attributed by name in the item text (43:44, 44:19, 47:33, 48:9, 50:39) rather than merged.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 41 | al-Muyassar: 20, 23, 32 and 42 missing (near-duplicate pairs reported, not re-checked) |
  | 42 | al-Mukhtasar: 1 = 2, 49 = 50. al-Muyassar: 50 missing. al-Saʿdi: 1 = 2 |
  | 43 | al-Muyassar: 4, 7, 8, 14, 35, 47, 70, 75 and 76 missing. al-Saʿdi: 14 missing, 56 = 57, **headers shifted around 32–37** |
  | 44 | al-Muyassar: 3–8, 12, 14, 21, 26, 27, 35, 42, 44, 46 and 58 missing; 38 = 39. al-Saʿdi: 14, 44, 46, 47 and 48 missing; 15/16, 25/26, 26/27 joined |
  | 45 | al-Saʿdi: 8 = 9 (typos reported by the survey, not re-checked) |
  | 46 | none found |
  | 47 | al-Muyassar: 6, 21 and 37 missing |
  | 48 | al-Muyassar: 3 and 22 missing; 8 = 9 |
  | 49 | none found |
  | 50 | al-Muyassar: 13, 14, 25, 26, 40 and 44 missing. al-Saʿdi: 43 missing, 9 = 10 |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **15 in total** for Surahs 41–50.
- **Main questions:**
  - Was 45:14 (forgiving those who harm believers) later qualified or abrogated?
  - How should the fighting rulings of 47:4 and 47:35 be represented, if at all?
  - Should 48:29 and 49:9 be presented with or without their omitted clauses?
  - Is 42:13 an explicit command for this community?
  - How should pardon (42:40, 43) be presented next to permitted retaliation?
  - Can commands to the Prophet ﷺ (46:35, 50:39) be shown as guidance for every believer?
- Questions from Batch 10.1–10.4 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/041-fussilat.md`, `042-ash-shura.md`, `043-az-zukhruf.md`, `044-ad-dukhan.md`, `045-al-jathiyah.md`, `046-al-ahqaf.md`, `047-muhammad.md`, `048-al-fath.md`, `049-al-hujurat.md`, `050-qaf.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/041.json` … `050.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 41–50)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 52 drafted Surahs; the access date is checked for 11–50.
  - `test/data/surah_index_test.dart`: 62 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 51 (Adh-Dhariyat / الذاريات).
  - `test/widget/pilot_reading_test.dart`: adds Surah 49.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–040, 051–114, the app code and the design.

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
| Debug APK build | ✅ built (not run on a device) |
| Religious review | ❌ not started (no reviewer) |
| Ibn Kathir for 41–50 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.5 is complete as a draft batch.** Batch 10.6 must not start without the owner's authorization.
