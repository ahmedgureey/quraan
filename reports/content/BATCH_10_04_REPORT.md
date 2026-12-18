# BATCH 10.4 REPORT — Surahs 031–040

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.4 — Quran Content Production for Surahs 031–040 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Status before | Work done |
|-------|-----:|---------------|-----------|
| 031 Luqmaan | 34 | pending | New draft |
| 032 As-Sajdah | 30 | pending | New draft |
| 033 Al-Axzaab | 73 | pending | New draft |
| 034 Saba | 54 | pending | New draft |
| 035 Faatir | 45 | pending | New draft |
| 036 Yaa-Siin | 83 | pending | New draft |
| 037 As-Saaffaat | 182 | pending | New draft |
| 038 Saad | 88 | pending | New draft |
| 039 Az-Zumar | 75 | pending | New draft |
| 040 Ghaafir | 85 | pending | New draft |

Research documents: `content/research/031-luqman.md` … `040-ghafir.md`.

**Earlier content reviewed:** the Batch 10.1–10.3 drafts and the pilot were not changed. Their format, classification rules, reference style and reported-speech wording were reused.

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (31–40) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys (31–40) and direct verification of every selected verse that has its own header |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Research subagents did the whole-Surah surveys (all 749 verses of Surahs 31–40), working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly with `tool/research/verses.dart`: 142 verses, as listed per Surah in each research document §1.
- **Where al-Muyassar has no header for a verse:**
  - 33:42, 33:68, 37:105: the reference cites only al-Mukhtasar and al-Saʿdi.
  - 35:6, 37:4, 37:84, 39:18: it also cites al-Muyassar's covering block (35:5, 37:1, 37:83, 39:17).
  - Each case is stated in the item's note.
- While writing the research documents, several §5 statements were re-checked against the cached text (34:14, 35:32, 36:12, 33:59, 32:21). One unsupported statement about 36:12 was corrected before saving.
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 031 | 8 | 6 | 3 | 5 | 2 | 4 | 0 | 51 |
| 032 | 4 | 5 | 0 | 4 | 0 | 5 | 0 | 37 |
| 033 | 10 | 7 | 8 | 2 | 1 | 6 | 3 | 71 |
| 034 | 5 | 6 | 0 | 5 | 0 | 6 | 0 | 48 |
| 035 | 7 | 5 | 2 | 5 | 1 | 4 | 0 | 45 |
| 036 | 5 | 6 | 0 | 5 | 0 | 6 | 0 | 48 |
| 037 | 6 | 4 | 0 | 6 | 0 | 4 | 0 | 47 |
| 038 | 4 | 5 | 0 | 4 | 0 | 5 | 0 | 42 |
| 039 | 6 | 6 | 3 | 3 | 0 | 6 | 1 | 53 |
| 040 | 6 | 5 | 2 | 4 | 0 | 5 | 0 | 48 |
| **Total** | **61** | **55** | **18** | **43** | **4** | **51** | **4** | **490** |

**Flags:**
- `legal_ruling` (3): 033-c04, 033-c07, 033-c09.
- `context_sensitive` (2): 033-c09, 039-c03.
- `disputed` (1): 033-c09.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive.

**No section was padded.** Most of these Surahs are Makkan, so their imperatives are mostly addressed to the Prophet ﷺ or come inside narratives:
- 032, 034, 036, 037 and 038 have no explicit items at all.
- Al-Ahzab (033), a Madinan legal Surah, has the most explicit and flagged items.
- As-Saffat (037) has only 4 prohibitions.

**Validator fix during the batch:** four derived warnings were first given `nature: belief` (032-p04, 034-p04, 035-p03, 038-p04). The validator rejects `belief` on prohibitions (`INVALID_NATURE`), so they were changed to `warning`. Whether these statements belong among the warnings at all is one of the scholar questions.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 490 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal/disputed items have ≥ 2 sources | ✅ (validator and tests) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (2507), `CONTENT_PENDING` (72), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **561/561 passed** (510 before this batch) |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` (not installed or run on a device) |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings. See the note below |

**Verse-wording note:** all items were written from the start in reported or descriptive paraphrase ("Believers are commanded to…", "أُمر المؤمنون بـ…"). One rhetorical question in 035-p05 was first drafted too close to the verse and was rewritten. A human reviewer should still check for residual verse wording (risk R-05).

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 31–40.** The methodology requires it for flagged legal and theological items. This was not done, as in 10.1–10.3. It matters most for Al-Ahzab (033).
3. **Survey completeness:** the whole-Surah surveys were done by subagents. Selected items were re-checked directly; unselected material was not independently re-checked.
4. **Left out deliberately, held for the scholar:**
   - 33:28–33 (the Prophet's wives and their extension to all women);
   - 33:50–52 (marriage rules specific to the Prophet ﷺ);
   - 33:60–61;
   - the free/enslaved rationale given for 33:59;
   - any ruling on music from 31:6;
   - 37:89 (Ibrahim: "I am ill");
   - 37:141 (casting lots);
   - 38:31–34 (the horses; Sulayman's trial);
   - the oath details in 38:44;
   - concealment of faith (40:28) as a ruling.
5. **Legal items present:**
   - **Adoption** (033-c04) and **divorce before consummation** (033-c07).
   - **The outer garment** (033-c09). The tafsirs differ on the face: al-Muyassar and al-Saʿdi mention covering it, al-Mukhtasar does not. The item is flagged disputed and context_sensitive.
   - **Emigration** (039-c03, context_sensitive).
6. **Commands to the Prophet ﷺ or to earlier prophets** are kept as derived guidance unless a tafsir extends them to the community:
   - The command to Dawud (38:26): al-Muyassar extends it to rulers.
   - 39:2 and 39:11: only al-Muyassar extends them to followers.
   - 40:55: not extended by any of the three.
   - The exception is 33:1–3, which al-Mukhtasar and al-Muyassar extend, so it is classed explicit.
7. **Narrative cautions:**
   - Luqman's counsels (31:13–19) are derived guidance; Allah's own address on parents (14–15) is explicit.
   - The sacrifice (37:102–107) is a lesson of submission, not an act to imitate.
   - The believing man of Pharaoh's family (40:39–44) and the man who came running (36:20) are moral lessons.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 31 | none found |
  | 32 | none found |
  | 33 | al-Muyassar: 42, 46, 61, 65, 66 and 68 missing. al-Saʿdi: 9 = 10 |
  | 34 | al-Muyassar: 17 missing; 3/4 duplicated |
  | 35 | al-Muyassar: 6, 20–24, 30 and 35 missing. al-Saʿdi: 20 = 21 |
  | 36 | al-Mukhtasar: 4 = 5, 26 = 27. al-Muyassar: 3, 4, 17, 24 and 25 missing; 20 = 21. al-Saʿdi: 71–73 and 74/75 duplicated |
  | 37 | al-Muyassar: about 50 headers missing; 143 = 144. al-Mukhtasar: several duplicate pairs. al-Saʿdi: 82, 96, 176 and 179 missing, many duplicates |
  | 38 | al-Muyassar: 18 headers missing. al-Saʿdi: 85 missing; 35–38 one block |
  | 39 | al-Muyassar: 12, 18 and 26 missing (duplicate pairs reported by the survey, not re-checked) |
  | 40 | al-Muyassar: 54, 71, 72 and 74 missing. al-Saʿdi: 73 = 74 (duplicate pairs reported by the survey, not re-checked) |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **23 in total** for Surahs 31–40.
- **Main questions:**
  - What wording should 33:59 (outer garment) use, including the face?
  - What grade do the command to remember Allah often (33:41–42) and salat on the Prophet ﷺ (33:56) carry?
  - May the command to Dawud (38:26) be presented as guidance for every judge?
  - What scope does emigration (39:10) have today?
  - Should Luqman's counsels be shown as commands?
  - Should belief statements such as 35:18 and 34:14 sit among the warnings?
- Questions from Batch 10.1–10.3 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/031-luqman.md`, `032-as-sajdah.md`, `033-al-ahzab.md`, `034-saba.md`, `035-fatir.md`, `036-ya-sin.md`, `037-as-saffat.md`, `038-sad.md`, `039-az-zumar.md`, `040-ghafir.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/031.json` … `040.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 31–40)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 42 drafted Surahs; the access date is checked for 11–40.
  - `test/data/surah_index_test.dart`: 72 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 41 (Fussilat).
  - `test/widget/pilot_reading_test.dart`: adds Surah 33 in Arabic RTL at 320dp and 2.0×.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–030, 041–114, the app code and the design.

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
| Ibn Kathir for 31–40 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.4 is complete as a draft batch.** Batch 10.5 must not start without the owner's authorization.
