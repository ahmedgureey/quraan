# BATCH 10.10 REPORT — Surahs 091–100

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.10 — Quran Content Production for Surahs 091–100 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

## 1. Surahs researched

| Surah | Āyāt | Revelation (index) | Status before | Work done |
|-------|-----:|------------|---------------|-----------|
| 091 Ash-Shams | 15 | Makkan | pending | New draft |
| 092 Al-Layl | 21 | Makkan | pending | New draft |
| 093 Ad-Duxaa | 11 | Makkan | pending | New draft |
| 094 Ash-Sharx | 8 | Makkan | pending | New draft |
| 095 At-Tiin | 8 | Makkan | pending | New draft |
| 096 Al-Calaq | 19 | Makkan | pending | New draft |
| 097 Al-Qadr | 5 | Makkan | pending | New draft |
| 098 Al-Bayyinah | 8 | Madinan | pending | New draft |
| 099 Az-Zalzalah | 8 | Madinan | pending | New draft |
| 100 Al-Caadiyaat | 11 | Makkan | pending | New draft |

Verse counts and revelation come from `assets/data/surah_index.json` (114 verses in total).

Research documents: `content/research/091-ash-shams.md` … `100-al-adiyat.md`.

**Earlier content reviewed:** the pilot and Batch 10.1–10.9 drafts were not changed. Their format, classification rules, reference style and reported-speech wording were reused. Commands addressed only to the Prophet ﷺ stay derived, as in earlier batches (e.g. 087-c01, 088-c02).

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Read directly for **every verse** of 91–100 |
| al-Muyassar | Quran.com resource 16 | Read directly for every verse (every block) of 91–100 |
| al-Saʿdi | Quran.com resource 91 | Direct verification of the selected verses |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart`. Every reference in this batch records that access date.

**Method:**
- These Surahs are short, so no subagents were used: al-Mukhtasar and al-Muyassar were read in full for all 114 verses with `tool/research/verses.dart`. There are no survey-only claims in this batch.
- al-Saʿdi was read for the selected verses: **58 verses**, listed per Surah in each research document §1.
- References cite only verses actually read; where a range was only partly read in al-Saʿdi (91:8 missing, 92:11, 96:2, 96:10–13), custom reference lists cite the verses read.
- Arabic item texts paraphrase the tafsir, not the verse wording (risk R-05).
- The drafts are built by `tool/research/draft_builder.dart` from per-Surah working files, which are git-ignored.

## 3. Counts and classifications

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 091 | 1 | 2 | 0 | 1 | 0 | 2 | 0 | 17 |
| 092 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 19 |
| 093 | 1 | 2 | 0 | 1 | 0 | 2 | 0 | 12 |
| 094 | 2 | 0 | 0 | 2 | 0 | 0 | 0 | 12 |
| 095 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 15 |
| 096 | 3 | 2 | 0 | 3 | 0 | 2 | 0 | 30 |
| 097 | 2 | 0 | 0 | 2 | 0 | 0 | 0 | 15 |
| 098 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 18 |
| 099 | 2 | 1 | 0 | 2 | 0 | 1 | 0 | 18 |
| 100 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 14 |
| **Total** | **17** | **11** | **0** | **17** | **0** | **11** | **0** | **170** |

**Flags:** none (`legal_ruling`, `disputed`, `context_sensitive`: 0).

**No explicit items.** The imperatives in these Surahs are addressed to the Prophet ﷺ (93:9–11, 94:7–8, 96:1, 96:3, 96:19) or report what earlier communities were commanded (98:5). All are kept derived. al-Saʿdi generalises several of them (93:9–10, 94:7, 96:19); the scholar is asked about each.

**Empty sections (not padded):** Ash-Sharh (094) and Al-Qadr (097) have **no prohibition** drafted, because the sources read state none. These sections are left empty and are **not** declared in `emptySections`, since only a reviewer may do that. The validator therefore warns `EMPTY_SECTION_UNDECLARED` (a warning in development, an error in production), and the app shows "In preparation" for them. This is the first batch with an empty drafted section.

**Overviews:** all 10 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive. 091 says the Thamud narrative is not turned into a command.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 170 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal items have ≥ 2 sources | ✅ n/a (none flagged) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 6 warnings (4 `SOURCE_EDITION`, 2 `EMPTY_SECTION_UNDECLARED` for 094 and 097) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (4603), `CONTENT_PENDING` (12), `SOURCE_EDITION` (4), `EMPTY_SECTION_UNDECLARED` (2) |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **867/867 passed** (816 before this batch) |
| `dart format .` | 0 files changed (after one formatting fix) |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings |

**Verse-wording note:** all items use reported or descriptive paraphrase, following al-Mukhtasar's and al-Muyassar's wording where possible (e.g. "the weight of a tiny ant" for 99:7–8, "relief with distress" for 94:5–6). Items that retell a verse closely should still be checked by a human (risk R-05), especially 093-p01/p02, 094-c01, 097-c01 and 099-c01/p01.

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 91–100.**
3. **Commands to the Prophet ﷺ** stay derived: 093-c01, 093-p01, 093-p02, 094-c02, 096-c01, 096-c02. al-Saʿdi explicitly says 94:7 is for the Messenger first and the believers after him, and that 96:19 is general.
4. **Laylat al-Qadr (097):** drafted as merit and belief only. al-Mukhtasar's "for whoever stands it in faith, seeking reward" and al-Saʿdi's note on the last ten nights and i'tikaf are not drafted as rulings.
5. **98:5** reports what the People of the Book were commanded; drafted as derived although its content (sincere worship, prayer, zakat) is binding on Muslims by other evidence.
6. **Named individuals:** Abu Bakr (92:17, al-Mukhtasar and al-Saʿdi) and Abu Jahl (96, al-Mukhtasar and al-Muyassar) are not drafted as part of the teachings; 096-p02 says the warning comes from a historical event.
7. **Left out deliberately, held for the scholar:**
   - al-Muyassar's ruling that swearing by other than Allah is shirk (93:1 and 100:1 blocks);
   - 95:5 (read differently by the three sources);
   - prostration at 96:19 (not stated in the sources read);
   - the Qur'an sent down whole to the lowest heaven (al-Mukhtasar 97:1);
   - al-Saʿdi's view that voluntary spending which drops a duty is not legislated is quoted in 092-c02 as his view, without a ruling.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 91 | al-Muyassar: 12 headers missing (2 blocks). al-Saʿdi: 8 missing |
  | 92 | al-Muyassar: 10 headers missing, repeated blocks. al-Saʿdi: 17–18 same text |
  | 93 | al-Muyassar: 6 headers missing |
  | 94 | al-Muyassar: 1 header missing, overlapping blocks. al-Saʿdi: 5–6 same text |
  | 95 | al-Muyassar: 4 headers missing |
  | 96 | al-Muyassar: 12 headers missing, long overlapping blocks. al-Saʿdi: 10 missing; 6–7 joined |
  | 97 | none found |
  | 98 | none found |
  | 99 | al-Muyassar: 4 headers missing. al-Saʿdi: 7–8 same text |
  | 100 | al-Muyassar: 2 headers missing |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **11 in total** for Surahs 91–100 (none new for 99 and 100).
- **Main questions:**
  - Should the prohibitions sections of 094 and 097 be declared empty (`emptySections`)?
  - Should 93:9–11, 94:7–8, 96:19 or 98:5 be classed as explicit commands for the reader?
  - Should a recommendation on seeking Laylat al-Qadr be drafted, and from which source?
  - Which reading of 95:5 should be shown, if any?
  - Is "approval makes one a partner in the sin" (091-p02, al-Mukhtasar only) suitable to show?
- Questions from Batch 10.1–10.9 and the pilot remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/091-ash-shams.md`, `092-al-layl.md`, `093-ad-duha.md`, `094-ash-sharh.md`, `095-at-tin.md`, `096-al-alaq.md`, `097-al-qadr.md`, `098-al-bayyinah.md`, `099-az-zalzalah.md`, `100-al-adiyat.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/091.json` … `100.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 91–100)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/pilot_content_test.dart`: now covers all 102 drafted Surahs (094 and 097 with 0 prohibitions); the access date is checked for 11–100.
  - `test/data/surah_index_test.dart`: 12 pending.
  - `test/widget/content_states_test.dart`: the pending example moved to Surah 101 (Al-Qari'ah / القارعة).
  - `test/widget/pilot_reading_test.dart`: adds Surah 96.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–090, 101–114, the app code and the design.

## 10. Actual completion status

| Requirement | Status |
|-------------|--------|
| 10 Surahs with structured drafts (overview, commands, prohibitions) | ✅ draft (094 and 097 have no prohibitions, by the sources) |
| Every claim referenced, or flagged unresolved | ✅ |
| Explicit and derived distinguished; reasons in notes | ✅ |
| Short sections not padded | ✅ |
| Development validation | ✅ passed (6 warnings) |
| Production rejects drafts | ✅ |
| Tracker updated | ✅ |
| Debug APK build | ✅ built |
| Religious review | ❌ not started (no reviewer) |
| Ibn Kathir for 91–100 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.10 is complete as a draft batch.** Batch 10.11 must not start without the owner's authorization.
