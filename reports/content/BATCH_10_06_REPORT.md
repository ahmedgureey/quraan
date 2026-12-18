# BATCH 10.6 REPORT — Surahs 051–060

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.6 — Quran Content Production for Surahs 051–060 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Revelation (index) | Status before | Work done |
|-------|-----:|------------|---------------|-----------|
| 051 Adh-Dhaariyaat | 60 | Makkan | pending | New draft |
| 052 At-Tuur | 49 | Makkan | pending | New draft |
| 053 An-Najm | 62 | Makkan | pending | New draft |
| 054 Al-Qamar | 55 | Makkan | pending | New draft |
| 055 Ar-Raxmaan | 78 | Madinan | pending | New draft |
| 056 Al-Waaqicah | 96 | Makkan | pending | New draft |
| 057 Al-Xadiid | 29 | Madinan | pending | New draft |
| 058 Al-Mujaadilah | 22 | Madinan | pending | New draft |
| 059 Al-Xashr | 24 | Madinan | pending | New draft |
| 060 Al-Mumtaxanah | 13 | Madinan | pending | New draft |

Verse counts and revelation come from `assets/data/surah_index.json` (488 verses in total).

Research documents: `content/research/051-adh-dhariyat.md` … `060-al-mumtahanah.md`.

**Earlier content reviewed:** the pilot and Batch 10.1–10.5 drafts were not changed. Their format, classification rules, reference style and reported-speech wording were reused. To avoid repetition, 52:29 ("remind") was not drafted again after 050-c06 and 051-c06. 058-p05 and 060-c01 cross-reference each other.

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Whole-Surah surveys (51–60) and direct verification of every selected verse |
| al-Muyassar | Quran.com resource 16 | Whole-Surah surveys and direct verification of every selected verse or its covering block |
| al-Saʿdi | Quran.com resource 91 | Direct verification of every selected verse |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- Three research subagents did the whole-Surah surveys (all 488 verses), working only from the downloaded al-Mukhtasar and al-Muyassar files.
- Each selected verse was then re-read directly with `tool/research/verses.dart` in all three tafsirs: **79 verses**, listed per Surah in each research document §1.
- **Where al-Muyassar has no header for a verse**, its covering block is cited and the item's note says so: 51:18 (cited as 17), 53:23/28/39/62 (cited as 21/27/38/59), 55:9 (cited as 8), 57:24 (cited as 23).
- **Caught before saving:** 59:11 and 59:16 were first cited from al-Mukhtasar and al-Muyassar only, without having been read. All three were then read, and the item now cites all three. The full text of 60:4 was also read before the exception about Ibrahim's father was drafted.
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 051 | 6 | 2 | 1 | 5 | 1 | 1 | 0 | 33 |
| 052 | 3 | 2 | 0 | 3 | 0 | 2 | 0 | 24 |
| 053 | 3 | 3 | 1 | 2 | 1 | 2 | 0 | 30 |
| 054 | 1 | 3 | 0 | 1 | 0 | 3 | 0 | 27 |
| 055 | 4 | 1 | 1 | 3 | 1 | 0 | 0 | 24 |
| 056 | 4 | 2 | 0 | 4 | 0 | 2 | 0 | 27 |
| 057 | 5 | 4 | 3 | 2 | 0 | 4 | 0 | 39 |
| 058 | 5 | 5 | 3 | 2 | 1 | 4 | 2 | 42 |
| 059 | 5 | 3 | 2 | 3 | 1 | 2 | 1 | 39 |
| 060 | 3 | 4 | 0 | 3 | 3 | 1 | 3 | 30 |
| **Total** | **39** | **29** | **11** | **28** | **8** | **21** | **6** | **315** |

**Flags:**
- `legal_ruling` (1): 058-p02 (zihar; the expiation is not drafted).
- `context_sensitive` (5): 058-p05, 059-p02, 060-c01, 060-p01, 060-p02.
- `disputed`: none.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive. Those of 055 and 056 say descriptions of Paradise are not turned into instructions; those of 058, 059 and 060 say which legal rulings are not summarised.

**No section was padded.** These Surahs are largely oaths, narratives and descriptions of the Hereafter:
- Al-Qamar (054) has 1 command, Ar-Rahman (055) 1 prohibition, At-Tur (052) 3 + 2.
- 052, 054 and 056 have no explicit items.
- The Madinan legal Surahs 058–060 hold most of the explicit and flagged items.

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
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (3427), `CONTENT_PENDING` (52), `SOURCE_EDITION` (4) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **663/663 passed** (612 before this batch) |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings |

**Verse-wording note:** all items use reported or descriptive paraphrase. Two places come close to a verse's own wording and should be checked by a human: 058-p02 restates the zihar formula as the summaries explain it, and 055-c02 reports the jinn's answer as al-Muyassar and al-Saʿdi give it (risk R-05).

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 51–60.** The methodology requires it for flagged legal items. This matters most for 058-p02 (zihar) and the alliance items in 058 and 060.
3. **Survey completeness:** the whole-Surah surveys were done by subagents. Selected items were re-checked directly; unselected material was not independently re-checked. Two survey claims are used only with attribution: al-Muyassar on 56:79, and the differences in the zihar conditions (58:3–4).
4. **Left out deliberately, held for the scholar:**
   - 58:3–4 (the zihar expiation) and 58:12 (charity before a private talk, later lifted);
   - 59:6–8 (distribution of fay'), 59:5 (the palms);
   - 60:10–11 (testing emigrant women, marriage and dowries) and 60:12 (the women's pledge);
   - 56:79 (who may touch the Book);
   - 57:10 (ranking by time of spending) and 57:27 (monasticism);
   - 55:26–27 (the attribute of the Face) and 52:48 (the attribute named by al-Muyassar);
   - the splitting of the moon (54:1) as a teaching;
   - historical groups named in the summaries (58:8, 59:2–4, 59:11–16) are not named in items.
5. **Alliance and kindness:** 058-p05, 060-p01 and 060-p02 (no alliance with those who fight the believers over religion) are drafted together with 060-c01 (kindness and justice to those who do not), following al-Saʿdi's explanation of 60:8–9. All four are flagged or cross-referenced.
6. **Commands to the Prophet ﷺ** stay derived: 51:55, 52:48, 53:29, 56:74.
7. **Explicit classifications that need confirmation:** 57:28 (al-Saʿdi: the address may be to the People of the Book); 58:10 (a third-person directive, classed derived).

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 51 | al-Muyassar: 12 headers missing. al-Saʿdi: 5 = 6 |
  | 52 | al-Muyassar: 18 headers missing |
  | 53 | al-Muyassar: 31 headers missing; 19/20 and 31/32 identical. al-Saʿdi: 12 missing, 38 = 39 |
  | 54 | al-Muyassar: 10 headers missing. al-Saʿdi: 26, 39 and 40 missing |
  | 55 | al-Muyassar: 12 headers missing. al-Saʿdi: 22 missing, 21 = 23 |
  | 56 | al-Muyassar: 52 headers missing. al-Mukhtasar: 51 = 52, 90 = 91. al-Saʿdi: 4 missing, 6 joins |
  | 57 | al-Muyassar: 24 missing |
  | 58 | none |
  | 59 | al-Mukhtasar: 22 = 23 |
  | 60 | none |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **14 in total** for Surahs 51–60.
- **Main questions:**
  - How should the zihar ruling (58:2–4) be presented?
  - How should 60:10–12 (emigrant women, the women's pledge) be represented, if at all?
  - Is the balance between alliance (58:22, 60:1, 60:9) and kindness (60:8) worded correctly?
  - How should 56:79 be handled, given the differing readings?
  - Is 57:28 addressed to Muslims or to believing People of the Book?
  - How should 53:39 be worded so as not to imply a position on deeds benefiting the deceased?
- Questions from Batch 10.1–10.5 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/051-adh-dhariyat.md`, `052-at-tur.md`, `053-an-najm.md`, `054-al-qamar.md`, `055-ar-rahman.md`, `056-al-waqiah.md`, `057-al-hadid.md`, `058-al-mujadila.md`, `059-al-hashr.md`, `060-al-mumtahanah.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/051.json` … `060.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 51–60)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 62 drafted Surahs; the access date is checked for 11–60.
  - `test/data/surah_index_test.dart`: 52 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 61 (As-Saf / الصف).
  - `test/widget/pilot_reading_test.dart`: adds Surah 58.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–050, 061–114, the app code and the design.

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
| Ibn Kathir for 51–60 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.6 is complete as a draft batch.** Batch 10.7 must not start without the owner's authorization.
