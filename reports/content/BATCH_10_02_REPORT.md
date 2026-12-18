# BATCH 10.2 REPORT — Surahs 011–020

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.2 — Quran Content Production for Surahs 011–020 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Status before | Work done |
|-------|-----:|---------------|-----------|
| 011 Huud | 123 | pending | New draft |
| 012 Yuusuf | 111 | pending | New draft |
| 013 Ar-Racd | 43 | pending | New draft |
| 014 Ibraahiim | 52 | pending | New draft |
| 015 Al-Xijr | 99 | pending | New draft |
| 016 An-Naxl | 128 | pending | New draft |
| 017 Al-Israa' | 111 | pending | New draft |
| 018 Al-Kahf | 110 | pending | New draft |
| 019 Maryam | 98 | pending | New draft |
| 020 Daahaa | 135 | pending | New draft |

Research documents: `content/research/011-hud.md` … `020-ta-ha.md`.

**Pilot content reviewed:** the Batch 10.1 drafts were not changed. Their format, classification rules and reference style were reused. Items in 11–20 that parallel earlier items cite them in their notes (e.g. 013-p01 → 008-p08, 015-p02 ↔ 020-p03).

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (11–20) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys (11–20) and direct verification of every selected verse |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse (88 verses) |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Each whole-Surah survey (all 1,010 verses of Surahs 11–20) was done by a research subagent working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly in all three works (88 verses).
- Single-source references (overview and range citations from al-Mukhtasar or al-Muyassar alone) were also re-read directly (27 passages).
- The drafts are built from per-Surah working files by `tool/research/draft_builder.dart`. This keeps IDs, names and metadata from the existing files and writes `status: draft` and `aiAssisted: true`. The working files themselves are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 011 | 6 | 6 | 4 | 2 | 2 | 4 | 2 | 43 |
| 012 | 6 | 4 | 1 | 5 | 0 | 4 | 0 | 38 |
| 013 | 4 | 3 | 0 | 4 | 0 | 3 | 0 | 31 |
| 014 | 5 | 3 | 1 | 4 | 0 | 3 | 0 | 36 |
| 015 | 2 | 2 | 1 | 1 | 1 | 1 | 0 | 23 |
| 016 | 7 | 4 | 6 | 1 | 4 | 0 | 3 | 41 |
| 017 | 6 | 8 | 6 | 0 | 8 | 0 | 1 | 48 |
| 018 | 4 | 5 | 2 | 2 | 1 | 4 | 0 | 36 |
| 019 | 3 | 2 | 1 | 2 | 0 | 2 | 0 | 24 |
| 020 | 5 | 3 | 2 | 3 | 1 | 2 | 0 | 32 |
| **Total** | **48** | **40** | **24** | **24** | **17** | **23** | **6** | **352** |

**Flags:** `legal_ruling` 3 (016-c07, 016-p03, 017-p06), `context_sensitive` 3 (011-p05, 016-c02, 016-c07) and `disputed` 1 (011-c04).

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive.

**Short sections are deliberate.** These are Makkan Surahs, and most of their imperatives are addressed to the Prophet ﷺ or occur inside narratives:
- Al-Xijr: 2 + 2 items.
- Maryam: 3 + 2 items.
- Ar-Racd: 4 commands, all derived.

No section was padded. The narrative Surahs (12, 18, 19, 20) were not turned into instructions; lessons are drawn only where a prophet's words, praise of a prophet, or an explicit general statement support them.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 352 references; 3–6 per item, 5–10 per overview |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal/disputed items have ≥ 2 sources | ✅ (3 each; validator and tests) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (1243), `CONTENT_PENDING` (92), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `flutter analyze` | No issues found |
| `flutter test` | **458/458 passed** (406 before this batch) |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings. Drafts paraphrase the tafsirs and do not quote verses |

**Problem found and fixed while drafting:** the first build used two `nature` values the schema does not allow (`worship`, and `belief` on a prohibition). The validator rejected them, and they were corrected to `obligation` and `warning`.

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 11–20.** The methodology requires it for flagged legal and theological items. This was not done (as in 10.1).
3. **Survey completeness:** the whole-Surah surveys were done by subagents. Selected items were re-checked directly; unselected material was not independently re-checked.
4. **Left out deliberately, held for the scholar:**
   - 16:106 (the coerced believer);
   - 17:33 (sanctity of life, retaliation and the heir's rights);
   - al-Muyassar's ruling on mosques over graves (18:21, single source);
   - details of 12:23–35;
   - Shu'ayb's measure commands to Madyan (11:84–86).
5. **Legal or context-sensitive items present:**
   - retaliation (16:126);
   - forbidden foods and necessity (16:115);
   - an orphan's wealth (17:34);
   - inclining to wrongdoers (11:113);
   - the conditions on covenants (16:91);
   - which sins good deeds erase (11:114).

   Each is flagged.
6. **Commands to the Prophet ﷺ** are marked as such: 11:112–115, 12:108, 15:88, 15:98–99, 16:125, 18:28, 19:65 and 20:130–132. Extension to the community is attributed to the tafsir that states it (16:125 both summaries; 18:23 and 18:28 al-Saʿdi; 19:65 al-Muyassar) or left to the scholar.
7. **Narrative cautions:** 12:20 and 12:26 (the summaries disagree on facts) are not used. 12:53 is attributed to the 'Aziz's wife by both summaries, and only its general statement about the soul is drafted.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded per Surah in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 11 | al-Muyassar: 55, 83 and 122 merged; 106 = 107 duplicated. al-Mukhtasar: 54–55 combined |
  | 13 | al-Muyassar: 13:20 merged under 13:19 |
  | 14 | al-Muyassar: 1–2 and 28–29 combined. al-Mukhtasar: 49–50 combined |
  | 15 | al-Muyassar: 26 headers missing; 6/7 and 14/15 duplicated |
  | 16 | al-Muyassar: 47, 100, 121 and 122 missing; 27/28, 31/32 and 106/107 duplicated |
  | 17 | al-Muyassar: 9 = 10 duplicated |
  | 18 | al-Muyassar: 3, 36, 40 and 41 missing; 23 = 24 duplicated |
  | 19 | al-Muyassar: 86 merged under 85 |
  | 20 | al-Muyassar: 17 headers missing; six duplicate pairs |
  | 12 | Complete in both files |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **28 in total** for Surahs 11–20.
- The main recurring question: should commands addressed to the Prophet ﷺ be presented as guidance for every believer where the tafsirs do not say so?
- Questions from Batch 10.1 and the pilot remain open.
- The tracker's "Outstanding issues" column summarises them per Surah.

## 9. Files created or modified

- **Created:**
  - `content/research/011-hud.md`, `012-yusuf.md`, `013-ar-rad.md`, `014-ibrahim.md`, `015-al-hijr.md`, `016-an-nahl.md`, `017-al-isra.md`, `018-al-kahf.md`, `019-maryam.md`, `020-ta-ha.md`
  - `tool/research/draft_builder.dart` (dev-only draft writer)
  - this report
- **Modified (content):**
  - `assets/data/surahs/011.json` … `020.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json`
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 22 drafted Surahs; the access date is checked per batch.
  - `test/data/surah_index_test.dart`: 92 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 21.
  - `test/widget/pilot_reading_test.dart`: adds Surahs 16 and 17 in Arabic RTL at 320dp and 2.0×.
- **Modified (config):** `.gitignore` now ignores the per-batch draft working files (`/tool/research/drafts/`).
- **Not changed:** Surahs 001–010, 021–114, the app code and the design.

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
| Ibn Kathir for 11–20 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.2 is complete as a draft batch.** Batch 10.3 must not start without the owner's authorization.
