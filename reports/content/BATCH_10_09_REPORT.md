# BATCH 10.9 REPORT — Surahs 081–090

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.9 — Quran Content Production for Surahs 081–090 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Revelation (index) | Status before | Work done |
|-------|-----:|------------|---------------|-----------|
| 081 At-Takwiir | 29 | Makkan | pending | New draft |
| 082 Al-Infitaar | 19 | Makkan | pending | New draft |
| 083 Al-Mutaffifiin | 36 | Makkan | pending | New draft |
| 084 Al-Inshiqaaq | 25 | Makkan | pending | New draft |
| 085 Al-Buruuj | 22 | Makkan | pending | New draft |
| 086 At-Taariq | 17 | Makkan | pending | New draft |
| 087 Al-Aclaa | 19 | Makkan | pending | New draft |
| 088 Al-Ghaashiyah | 26 | Makkan | pending | New draft |
| 089 Al-Fajr | 30 | Makkan | pending | New draft |
| 090 Al-Balad | 20 | Makkan | pending | New draft |

Verse counts and revelation come from `assets/data/surah_index.json` (243 verses in total).

Research documents: `content/research/081-at-takwir.md` … `090-al-balad.md`.

**Earlier content reviewed:** the pilot and Batch 10.1–10.8 drafts were not changed. Their format, classification rules, reference style and reported-speech wording were reused. Commands addressed only to the Prophet ﷺ stay derived, as in earlier batches (e.g. 068-c02).

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (81–90) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys and the covering block of every selected verse, read in full |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Two research subagents surveyed all 243 verses, working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly with `tool/research/verses.dart` in al-Mukhtasar and al-Saʿdi, with the covering al-Muyassar block read in full: **77 verses**, listed per Surah in each research document §1.
- **al-Muyassar** covers most of these Surahs in long blocks (headers missing for 5–23 verses per Surah). Each item cites the block that covers its verses, and the note says so.
- **Lessons from 10.8 applied before saving:**
  - Arabic item texts paraphrase the tafsir, not the verse. One Arabic text (089-c02) still quoted a phrase from the verse; it was reworded before building.
  - References cite only verses actually read: custom reference lists for 085-p01 (8 and 10), 088-c01 (al-Saʿdi has no 88:18), 089-c01 and 090-c04 (8 and 10).
  - al-Saʿdi on 83:26 was read in full before it was cited.
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 081 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 18 |
| 082 | 3 | 2 | 0 | 3 | 0 | 2 | 0 | 24 |
| 083 | 1 | 3 | 0 | 1 | 0 | 3 | 0 | 21 |
| 084 | 2 | 2 | 0 | 2 | 0 | 2 | 0 | 21 |
| 085 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 18 |
| 086 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 18 |
| 087 | 4 | 1 | 0 | 4 | 0 | 1 | 0 | 24 |
| 088 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 19 |
| 089 | 2 | 3 | 0 | 2 | 0 | 3 | 0 | 25 |
| 090 | 4 | 1 | 0 | 4 | 0 | 1 | 1 | 27 |
| **Total** | **23** | **16** | **0** | **23** | **0** | **16** | **1** | **215** |

**Flags:**
- `context_sensitive` (1): 090-c01 (freeing a slave; historical and legal context, no ruling for today drafted).
- `legal_ruling`, `disputed`: none.

**No explicit items.** These Surahs have no imperative addressed to the believers in the sources read. The imperatives present are either addressed to the Prophet ﷺ (86:17, 87:1, 87:6, 87:9, 88:21, 84:24), general jussives inside a description (83:26), or addressed to man in a context the sources narrow to the denier (86:5). All are kept derived; the scholar is asked about 83:26, 86:5 and 87:1.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive. 085 says the narrative of the ditch is not turned into a command.

**No section was padded:** 085 has 1 + 1; 081, 086 and 088 have one prohibition each.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 215 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal items have ≥ 2 sources | ✅ n/a (none flagged legal) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (4395), `CONTENT_PENDING` (22), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **816/816 passed** (765 before this batch) |
| `dart format .` | 0 files changed |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings |

**Verse-wording note:** all items use reported or descriptive paraphrase. Items that retell a verse closely should still be checked by a human (risk R-05), especially 081-p01 (the question to the buried girl), 083-p01 (short measure), 087-c02 and 090-c01–c03 (the steep path).

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 81–90.**
3. **Survey completeness:** unselected material was surveyed by subagents only. Survey-only claims appear only in research documents, marked "per the survey" (e.g. 81:5, 81:19–24, 82:5, 83:7–9, 85:3, 86:7, 89:23).
4. **Slavery (90:13):** the sources differ in scope (al-Mukhtasar: male or female; al-Muyassar: a believer; al-Saʿdi: freeing, helping a freedom contract, ransoming a Muslim captive). 090-c01 is flagged `context_sensitive`; no ruling for today is drafted.
5. **Inheritance (89:19):** scope differs (women and orphans / inheritance / inherited wealth). 089-p02 drafts no ruling.
6. **Short measure (83:1–6):** drafted as a moral and commercial warning; no penalty or fiqh detail. al-Mukhtasar's remark on the people of Madinah is not drafted.
7. **Left out deliberately, held for the scholar:**
   - seeing the Lord (83:15, 83:23);
   - al-Muyassar's ruling that swearing by other than Allah is shirk (84:16, 85:1, 86:11 blocks);
   - the identity of the people of the ditch; Sijjin and 'Illiyyin;
   - 87:6–7 (specific to the Prophet ﷺ); zakat al-fitr at 87:14 (al-Saʿdi rejects that reading);
   - the narratives of 'Ad, Thamud and Pharaoh (89:6–13); the meaning of the ten nights;
   - prostration at 84:21 (not stated in the sources read).
8. **Commands to the Prophet ﷺ** stay derived: 087-c01, 087-c03, 088-c02.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 81 | al-Muyassar: 23 headers missing |
  | 82 | al-Muyassar: 12 headers missing. al-Saʿdi: joins 10–11, 17–18 |
  | 83 | al-Muyassar: 21 headers missing. al-Saʿdi: 19, 20 missing; joins 4–6, 8–9 |
  | 84 | al-Muyassar: 16 headers missing; stray fragment in the 84:6 block |
  | 85 | al-Muyassar: 16 headers missing. al-Saʿdi: joins 5–8, 17–18 |
  | 86 | al-Muyassar: 11 headers missing. al-Saʿdi: 2 missing; join 11–12 |
  | 87 | al-Muyassar: 6 headers missing, overlapping blocks. al-Saʿdi: join 11–12 |
  | 88 | al-Muyassar: 17 headers missing. al-Saʿdi: 18 missing; join 6–7 |
  | 89 | al-Muyassar: 15 headers missing, shifted 21–26. al-Saʿdi: 3 missing; join 29–30 |
  | 90 | al-Muyassar: 5 headers missing. al-Saʿdi: join 8–9 |

- al-Muyassar also has many duplicated adjacent blocks in these Surahs.
- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **13 in total** for Surahs 81–90.
- **Main questions:**
  - Should 83:26, 86:5 or 87:1 be classed as explicit commands?
  - Should a belief item on seeing the Lord (83:15, 83:23) be added?
  - How should 90:13 be presented today, and with which scope?
  - Which scope of 89:19 should be used?
  - Should the prostration at 84:21 be mentioned?
  - Is 088-c02 (reminding, not compelling) suitable as general guidance?
- Questions from Batch 10.1–10.8 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/081-at-takwir.md`, `082-al-infitar.md`, `083-al-mutaffifin.md`, `084-al-inshiqaq.md`, `085-al-buruj.md`, `086-at-tariq.md`, `087-al-ala.md`, `088-al-ghashiyah.md`, `089-al-fajr.md`, `090-al-balad.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/081.json` … `090.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 81–90)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 92 drafted Surahs; the access date is checked for 11–90.
  - `test/data/surah_index_test.dart`: 22 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 91 (Ash-Shams / الشمس).
  - `test/widget/pilot_reading_test.dart`: adds Surah 89.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–080, 091–114, the app code and the design.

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
| Ibn Kathir for 81–90 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.9 is complete as a draft batch.** Batch 10.10 must not start without the owner's authorization.
