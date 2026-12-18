# BATCH 10.3 REPORT — Surahs 021–030

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.3 — Quran Content Production for Surahs 021–030 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Status before | Work done |
|-------|-----:|---------------|-----------|
| 021 Al-Anbiyaa | 112 | pending | New draft |
| 022 Al-Xajj | 78 | pending | New draft |
| 023 Al-Mu'minuun | 118 | pending | New draft |
| 024 An-Nuur | 64 | pending | New draft |
| 025 Al-Furqaan | 77 | pending | New draft |
| 026 Ash-Shucaraa | 227 | pending | New draft |
| 027 An-Naml | 93 | pending | New draft |
| 028 Al-Qasas | 88 | pending | New draft |
| 029 Al-Cankabuut | 69 | pending | New draft |
| 030 Ar-Ruum | 60 | pending | New draft |

Research documents: `content/research/021-al-anbiya.md` … `030-ar-rum.md`.

**Earlier content reviewed:** the Batch 10.1–10.2 drafts and the pilot were not changed. Their format, classification rules, reference style and reported-speech wording were reused.

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (21–30) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys (21–30) and direct verification of every selected verse that has its own header |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Research subagents did the whole-Surah surveys (all 956 verses of Surahs 21–30), working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly with `tool/research/verses.dart`: 143 verses in all three works, as listed per Surah in each research document §1.
- Where al-Muyassar has no header for a verse, the reference cites only al-Mukhtasar and al-Saʿdi, and the note says why. This applies to 25:28, 25:70, 26:88–89, 26:130, 26:151, 27:3, 27:5, 27:11, 27:19, 27:55 and 30:18.
- Single-source references were also re-read directly.
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 021 | 6 | 4 | 1 | 5 | 0 | 4 | 0 | 48 |
| 022 | 8 | 5 | 4 | 4 | 1 | 4 | 2 | 57 |
| 023 | 8 | 6 | 0 | 8 | 0 | 6 | 1 | 59 |
| 024 | 8 | 6 | 7 | 1 | 3 | 3 | 6 | 66 |
| 025 | 7 | 5 | 0 | 7 | 0 | 5 | 1 | 47 |
| 026 | 6 | 6 | 0 | 6 | 0 | 6 | 0 | 52 |
| 027 | 6 | 5 | 0 | 6 | 0 | 5 | 0 | 46 |
| 028 | 6 | 5 | 0 | 6 | 0 | 5 | 0 | 45 |
| 029 | 7 | 5 | 3 | 4 | 1 | 4 | 2 | 51 |
| 030 | 6 | 5 | 4 | 2 | 1 | 4 | 3 | 47 |
| **Total** | **68** | **52** | **19** | **49** | **6** | **46** | **15** | **518** |

**Flags:**
- `legal_ruling` (10): 022-c02, 024-c03, 024-c04, 024-c05, 024-c07, 024-p01, 024-p02, 025-p01, 029-c05, 030-c05.
- `context_sensitive` (8): 022-c02, 022-c08, 023-p02, 024-c07, 024-p01, 029-c04, 029-c05, 030-p02.
- `disputed` (2): 024-c05, 030-c01.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive.

**No section was padded.** Most of these Surahs are Makkan narrative Surahs. Their imperatives are mostly addressed to the Prophet ﷺ or spoken by earlier prophets to their peoples, so:
- 023, 025, 026, 027 and 028 have no explicit items at all.
- An-Nur (024), a Madinan legal Surah, has the most explicit and flagged items.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 518 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal/disputed items have ≥ 2 sources | ✅ (validator and tests) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (1891), `CONTENT_PENDING` (82), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **510/510 passed** (458 before this batch) |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings. See the note below |

**Problem found and fixed while drafting:** the first drafts of several items stayed too close to the verse wording, in Arabic and in some English and Somali lines (second-person imperatives, near-verbatim phrases). The `POSSIBLE_VERSE_TEXT` heuristic did not catch them. Every item in 21–30 was rewritten into reported or descriptive paraphrase ("Believers are commanded to…", "أُمر المؤمنون بـ…"). A human reviewer should still check for residual verse wording (risk R-05).

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 21–30.** The methodology requires it for flagged legal and theological items. This was not done, as in 10.1–10.2. It matters most for An-Nur (024).
3. **Survey completeness:** the whole-Surah surveys were done by subagents. Selected items were re-checked directly; unselected material was not independently re-checked.
4. **Left out deliberately, held for the scholar:**
   - 22:39–40 (permission to fight);
   - 22:60 (retaliation);
   - 24:3 (marriage of a zani);
   - 24:6–9 (li'an);
   - the slavery provisions in 24:33;
   - 24:58–61 (household permissions);
   - 26:86 (Ibrahim's prayer for his father);
   - 28:15 (Musa's killing, beyond c01);
   - the fighting clause in 29:46.
5. **Legal items present:**
   - An-Nur: the penalties for zina and qadhf (024-p01, 024-p02), the rulings on gaze, covering and entering homes (024-c03, 024-c04, 024-c05), and marriage (024-c07).
   - Elsewhere: Hajj (022-c02), emigration (029-c05) and the rights of kin (030-c05).

   Each is flagged. The tafsir differences are recorded, for example on the extent of the covering in 24:31 and on banishment in 24:2 (al-Muyassar).
6. **Commands to the Prophet ﷺ or by earlier prophets** are kept as derived guidance unless a tafsir extends them to the community. Examples: 21:108, 26:214–217, 28:88, 29:45, 30:60, and the commands of Nuh, Hud, Salih, Lut and Shu'ayb in Surah 26.
7. **Narrative cautions:**
   - Qarun's counsel (28:76–77) is attributed to his people.
   - The words of the daughter in Madyan (28:26) are a moral lesson, not a command.
   - Sulayman's words (27:19, 27:40) are drafted only as supplication and principle.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 21 | al-Muyassar: 49, 67, 97 and 104 missing; 26/27 and 68/69 duplicated |
  | 22 | al-Muyassar: 10 headers missing; 11/12, 27/28, 42/43 and 77/78 duplicated |
  | 23 | al-Muyassar: 25, 56 and 94 missing; 45/46 and 97/98 duplicated. al-Mukhtasar: 55–56 combined |
  | 24 | al-Muyassar: 7 and 9 missing |
  | 25 | al-Muyassar: 12 headers missing; 68 = 69 |
  | 26 | al-Muyassar: 84 headers missing, 16 duplicate pairs. al-Saʿdi: no separate 26:183 entry |
  | 27 | al-Muyassar: 11 headers missing; 5 duplicate pairs |
  | 28 | al-Muyassar: 34 missing; 7/8, 30/31 and 54/55 duplicated; 47 is a fragment |
  | 29 | al-Muyassar: 29 missing; 65 = 66 |
  | 30 | al-Muyassar: 4, 5, 15 and 18 missing; 2/3 and 6/7 duplicated |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **31 in total** for Surahs 21–30.
- **Main questions:**
  - How should An-Nur's penalties and rulings be presented, as teachings or as rulings for authorities?
  - What wording should 24:31 use, given that the tafsirs differ?
  - What scope do "striving" (22:78) and emigration (29:56) have today?
  - Is the glorification in 30:17–18 recommended, or does it refer to the obligatory prayers?
  - Should the words of earlier prophets to their peoples (Surah 26) be presented as guidance for us?
- Questions from Batch 10.1–10.2 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/021-al-anbiya.md`, `022-al-hajj.md`, `023-al-muminun.md`, `024-an-nur.md`, `025-al-furqan.md`, `026-ash-shuara.md`, `027-an-naml.md`, `028-al-qasas.md`, `029-al-ankabut.md`, `030-ar-rum.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/021.json` … `030.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json`
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 32 drafted Surahs; the access date is checked for 11–30.
  - `test/data/surah_index_test.dart`: 82 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 31 (Luqman).
  - `test/widget/pilot_reading_test.dart`: adds Surahs 22 and 24 in Arabic RTL at 320dp and 2.0×.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–020, 031–114, the app code and the design.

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
| Ibn Kathir for 21–30 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.3 is complete as a draft batch.** Batch 10.4 must not start without the owner's authorization.
