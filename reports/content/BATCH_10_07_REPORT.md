# BATCH 10.7 REPORT — Surahs 061–070

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.7 — Quran Content Production for Surahs 061–070 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Revelation (index) | Status before | Work done |
|-------|-----:|------------|---------------|-----------|
| 061 As-Saf | 14 | Madinan | pending | New draft |
| 062 Al-Jumucah | 11 | Madinan | pending | New draft |
| 063 Al-Munaafiquun | 11 | Madinan | pending | New draft |
| 064 At-Taghaabun | 18 | Madinan | pending | New draft |
| 065 At-Talaaq | 12 | Madinan | pending | New draft |
| 066 At-Taxriim | 12 | Madinan | pending | New draft |
| 067 Al-Mulk | 30 | Makkan | pending | New draft |
| 068 Al-Qalam | 52 | Makkan | pending | New draft |
| 069 Al-Xaaqqah | 52 | Makkan | pending | New draft |
| 070 Al-Macaarij | 44 | Makkan | pending | New draft |

Verse counts and revelation come from `assets/data/surah_index.json` (256 verses in total).

Research documents: `content/research/061-as-saf.md` … `070-al-maarij.md`.

**Earlier content reviewed:** the pilot and Batch 10.1–10.6 drafts were not changed. Their format, classification rules, reference style and reported-speech wording were reused.
- 064-c03 (reliance on Allah, 64:13) is classed derived, like 058-c04 (58:10), for consistency. Both are raised as one question.
- 068-c02 follows the treatment of other commands to the Prophet ﷺ (derived).

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (61–70) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys and direct verification of every selected verse or its covering block |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Three research subagents did the whole-Surah surveys (all 256 verses), working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly with `tool/research/verses.dart` in all three tafsirs: **79 verses**, listed per Surah in each research document §1.
- **Where al-Muyassar has no header for a verse**, its covering block was read in full and cited, and the item's note says so. This applies in 65 (2–3), 68, 69 and 70.
- **Where al-Saʿdi has no header** (64:15), that verse cites two sources.
- **Caught before saving:** a note in 067-p01 first attributed the "highness" point on 67:16 to al-Muyassar. That part of al-Muyassar's text had not been read, so the note was corrected to al-Saʿdi only.
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 061 | 3 | 3 | 1 | 2 | 0 | 3 | 2 | 33 |
| 062 | 3 | 3 | 2 | 1 | 1 | 2 | 2 | 27 |
| 063 | 2 | 3 | 1 | 1 | 1 | 2 | 0 | 30 |
| 064 | 6 | 3 | 2 | 4 | 0 | 3 | 2 | 38 |
| 065 | 4 | 3 | 3 | 1 | 2 | 1 | 5 | 33 |
| 066 | 3 | 1 | 2 | 1 | 0 | 1 | 0 | 24 |
| 067 | 5 | 2 | 0 | 5 | 0 | 2 | 0 | 33 |
| 068 | 3 | 3 | 0 | 3 | 0 | 3 | 0 | 31 |
| 069 | 3 | 3 | 0 | 3 | 0 | 3 | 0 | 27 |
| 070 | 7 | 2 | 0 | 7 | 0 | 2 | 1 | 39 |
| **Total** | **39** | **26** | **11** | **28** | **4** | **22** | **12** | **315** |

**Flags:**
- `legal_ruling` (7):
  - 062-c01, 062-p01 (the Friday prayer);
  - 065-c01, 065-c02, 065-c03, 065-p01, 065-p02 (divorce, waiting period, housing and maintenance).
- `context_sensitive` (5): 061-c02, 061-c03 (striving and ranks in Allah's cause), 064-c06, 064-p01 (family), 070-c04 (chastity).
- `disputed`: none.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive.
- 062 and 065 say detailed legal rulings are not summarised.
- 066 says the household event is not turned into general instructions.
- 069 says descriptions of the Hereafter are not turned into instructions.

**No section was padded:**
- At-Tahrim (066) has 1 prohibition.
- Al-Munafiqun (063) has 2 commands.
- 067–070 have no explicit items, because their imperatives are addressed to the Prophet ﷺ or the polytheists, or describe the Hereafter.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 315 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal items have ≥ 2 sources | ✅ (validator and tests) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (3817), `CONTENT_PENDING` (42), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **714/714 passed** (663 before this batch) |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings |

**Verse-wording note:** all items use reported or descriptive paraphrase. Some items stay close to a verse's own wording and should be checked by a human (risk R-05):
- 062-p02 (the parable of the donkey);
- 063-c01 (the dying person's words);
- 067-c05 (looking again at the sky);
- 069 items quoting the words of the people of the right and the left.

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 61–70.** The methodology requires it for flagged legal items. This matters most for 062 (the Friday prayer) and 065 (divorce).
3. **Survey completeness:** the whole-Surah surveys were done by subagents. Selected items were re-checked directly; unselected material was not independently re-checked. Survey-only claims appear only in research documents, marked "per the survey", never in drafted items:
   - 66:1–5 (the household event), 67:1 (the Hand), 68:42, 68:51, 69:13, 70:4 and 70:35.
4. **Legal content (Surahs 62 and 65):**
   - The drafted items state the explicit commands and prohibitions only.
   - Definitions, conditions and case rulings are not drafted: the proper time for divorce, the length of waiting periods, who must attend the Friday prayer, the validity of sales after the call, and the scope of the exception in 65:1.
5. **Left out deliberately, held for the scholar:**
   - 66:1–5 (the Prophet's ﷺ household) and 66:2 (oath expiation);
   - 66:9 and the jihad context of 61:4 and 61:10–11 (drafted only as faith, striving and unity);
   - 65:4 (specific waiting periods);
   - 70:30–31 (spouses and "those their right hands possess");
   - creed points: 67:1, 67:16, 68:42 and the vision in 70:35;
   - 63:5–6 (no forgiveness for specific hypocrites);
   - no individual named by the summaries (63:8, 68:10–15) is named in an item.
6. **Family (64:14):** the warning (064-p01) is paired with the command to pardon (064-c06), and both are flagged. "Do not obey them" is attributed to al-Muyassar only.
7. **Commands to the Prophet ﷺ** stay derived: 68:48, 69:52, 70:5, and the prohibitions in 68:8–10.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 61 | al-Muyassar: 12 = 13 |
  | 62 | al-Muyassar: 2 = 3 |
  | 63 | al-Muyassar: 3 missing |
  | 64 | al-Saʿdi: 15 missing |
  | 65 | al-Muyassar: 9 missing, duplicated blocks. al-Saʿdi: 8 = 9 |
  | 66 | none |
  | 67 | al-Muyassar: 21 and 26 missing. al-Saʿdi: 25 = 26 |
  | 68 | al-Muyassar: 20 headers missing. al-Saʿdi: 4 joins |
  | 69 | al-Muyassar: 36 headers missing. al-Saʿdi: 15 missing, 6 joins |
  | 70 | al-Muyassar: 29 headers missing. al-Saʿdi: 2 joins |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **17 in total** for Surahs 61–70.
- **Main questions:**
  - How much of the Friday-prayer ruling should be stated, and what nature 062-c02 should carry?
  - Should any specific divorce or waiting-period ruling be stated, and is witnessing (65:2) obligatory?
  - Should anything from 66:1–5 or 66:2 be presented?
  - How should the jihad context of 61:4 and 61:10–11 be worded?
  - Are 64:13 and 58:10 explicit commands?
  - Is the pairing of 064-c06 and 064-p01 balanced?
  - Should the right in 70:24 be described as zakat, and how should 70:29–31 be presented?
  - Should creed items on 67:16 and 68:42 be added?
- Questions from Batch 10.1–10.6 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/061-as-saf.md`, `062-al-jumuah.md`, `063-al-munafiqun.md`, `064-at-taghabun.md`, `065-at-talaq.md`, `066-at-tahrim.md`, `067-al-mulk.md`, `068-al-qalam.md`, `069-al-haqqah.md`, `070-al-maarij.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/061.json` … `070.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 61–70)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 72 drafted Surahs; the access date is checked for 11–70.
  - `test/data/surah_index_test.dart`: 42 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 71 (Nuh / نوح).
  - `test/widget/pilot_reading_test.dart`: adds Surah 65.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–060, 071–114, the app code and the design.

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
| Ibn Kathir for 61–70 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.7 is complete as a draft batch.** Batch 10.8 must not start without the owner's authorization.
