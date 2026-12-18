# BATCH 10.11 REPORT — Surahs 101–114

> **Draft completion is not religious verification.** All content in this batch is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`, `contentVersion: 1`, empty review history). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed (blocker B-01). Production validation rejects all of it, as intended.

Date: 2026-12-18. Authorised by the owner ("Execute Phase 10.11 — Quran Content Production for Surahs 101–114 only"). Tracker: [CONTENT_PRODUCTION_TRACKER.md](../../CONTENT_PRODUCTION_TRACKER.md).

**With this batch all 114 Surahs have a draft; none is pending.** This is the end of drafting, not of review: every Surah still needs source checking, scholarly review and translation review.

## 1. Surahs researched

| Surah | Āyāt | Revelation (index) | Status before | Work done |
|-------|-----:|------------|---------------|-----------|
| 101 Al-Qaaricah | 11 | Makkan | pending | New draft |
| 102 At-Takaathur | 8 | Makkan | pending | New draft |
| 103 Al-Casr | 3 | Makkan | draft (Phase 9 pilot) | **Reviewed, not changed** |
| 104 Al-Humazah | 9 | Makkan | pending | New draft |
| 105 Al-Fiil | 5 | Makkan | pending | New draft |
| 106 Quraysh | 4 | Makkan | pending | New draft |
| 107 Al-Maacuun | 7 | Makkan | pending | New draft |
| 108 Al-Kawthar | 3 | Makkan | pending | New draft |
| 109 Al-Kaafiruun | 6 | Makkan | pending | New draft |
| 110 An-Nasr | 3 | Madinan | pending | New draft |
| 111 Al-Masad | 5 | Makkan | pending | New draft |
| 112 Al-Ikhlaas | 4 | Makkan | draft (Phase 9 pilot) | **Reviewed, not changed** |
| 113 Al-Falaq | 5 | Makkan | pending | New draft |
| 114 An-Naas | 6 | Makkan | pending | New draft |

Verse counts and revelation come from `assets/data/surah_index.json` (68 verses in the 12 new drafts).

Research documents: `content/research/101-al-qariah.md` … `114-an-nas.md` (12 files). The pilot records for 103 and 112 stay in `content/pilot/`.

**Pilot content reviewed:**
- 103 and 112 were read with their pilot records and left unchanged (`git status` shows no change to `103.json` or `112.json`). Their open questions (4 each, `content/pilot/*.md` §5) remain open.
- **112-c01 set the precedent** used here: an opening "Say" is classed `explicit_command`, with the open question that al-Mukhtasar and al-Muyassar address it to the Messenger. 113-c01 and 114-c01 follow it. 109-c01 does not (see §6).

## 2. Sources actually accessed

| Source | Copy | Used for |
|--------|------|----------|
| al-Mukhtasar | QuranEnc `arabic_mokhtasar` | Read directly for **every verse** of the 12 new Surahs |
| al-Muyassar | Quran.com resource 16 | Read directly for every verse (every block) |
| al-Saʿdi | Quran.com resource 91 | Direct verification of the selected verses |
| Ibn Kathir | Quran.com resource 14 | **Downloaded, not consulted** in this batch |

All texts were downloaded on 2026-12-18 with `tool/research/fetch_tafsir.dart` (101–114). Every new reference records that access date; 103 and 112 keep their pilot date (2026-12-02).

**Method:**
- No subagents: al-Mukhtasar and al-Muyassar were read in full for all 68 verses. There are no survey-only claims in this batch.
- al-Saʿdi was read for the selected verses: **44 verses**, listed per Surah in each research document §1. al-Saʿdi covers Surah 114 in one entry (cited at the verses it explains).
- References cite only verses actually read; where al-Saʿdi was partly read (102:4, 109:3–5), the reference lists cite the verses read.
- Arabic item texts paraphrase the tafsir, not the verse wording (risk R-05).
- The drafts are built by `tool/research/draft_builder.dart` (`b111.dart`, which does not rebuild 103 or 112) from git-ignored working files.

## 3. Counts and classifications (12 new drafts)

| Surah | Cmd | Proh | explicit cmd | derived guid. | explicit proh. | derived warn. | Flagged items | References |
|-------|----:|-----:|----:|----:|----:|----:|----:|----:|
| 101 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 12 |
| 102 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 14 |
| 104 | 0 | 2 | 0 | 0 | 0 | 2 | 0 | 12 |
| 105 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 18 |
| 106 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 9 |
| 107 | 2 | 4 | 0 | 2 | 0 | 4 | 0 | 26 |
| 108 | 1 | 1 | 0 | 1 | 0 | 1 | 0 | 15 |
| 109 | 1 | 0 | 0 | 1 | 0 | 0 | 1 | 15 |
| 110 | 1 | 0 | 0 | 1 | 0 | 0 | 1 | 9 |
| 111 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 9 |
| 113 | 1 | 1 | 1 | 0 | 0 | 1 | 0 | 12 |
| 114 | 2 | 1 | 1 | 1 | 0 | 1 | 0 | 15 |
| **Total** | **12** | **13** | **2** | **10** | **0** | **13** | **2** | **166** |

(Pilot 103 and 112, unchanged: 4 + 1 and 2 + 2, 36 references.)

**Flags:**
- `context_sensitive` (2): 109-c01 (109:6 is a separation, not approval of other religions); 110-c01 (tied to the end of the Prophet's ﷺ mission).
- `legal_ruling`, `disputed`: none.

**Empty sections (not padded):** the sources read give no item of that kind for
- commands: 104, 111;
- prohibitions: 106, 109, 110.

They are left empty and **not** declared in `emptySections` (only a reviewer may do that). The validator warns `EMPTY_SECTION_UNDECLARED` (7 in the project, including 094 and 097 from Batch 10.10), and the app shows "In preparation" for those sections.

**Overviews:** all 12 have a drafted overview in Arabic (canonical), with provisional Somali and English. Each says the selection is not exhaustive. 105 and 111 say the narrative is not turned into a command.

## 4. Reference completeness

| Check | Result |
|-------|--------|
| Every teaching and overview has references | ✅ 166 references |
| Approved sources only | ✅ |
| Traceable (`digitalReference`: provider, URL, verse, access date) | ✅ all; `UNTRACEABLE_REFERENCE` reports none |
| Printed location | ❌ none (digital copies; editions unconfirmed, B-03) |
| Source check by a person | ❌ pending |
| Flagged legal items have ≥ 2 sources | ✅ n/a (none flagged legal) |

## 5. Structural validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 11 warnings (4 `SOURCE_EDITION`, 7 `EMPTY_SECTION_UNDECLARED`) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as intended**: `NOT_VERIFIED` (4806), `EMPTY_SECTION_UNDECLARED` (7), `SOURCE_EDITION` (4); `CONTENT_PENDING` no longer appears |
| `dart run scripts/content_tracker.dart --check` | up to date |
| `dart run scripts/validate_l10n.dart` | PASSED (0 errors, 0 warnings) |
| `dart analyze tool/research/` and `flutter analyze` | No issues found |
| `flutter test` | **928/928 passed** (867 before this batch) |
| `dart format .` | 0 files changed (after formatting the edited tests) |
| `flutter build apk --debug` (Terminal panel) | Built `build\app\outputs\flutter-apk\app-debug.apk` |
| No Quranic verse text | `POSSIBLE_VERSE_TEXT` heuristic: no warnings |

**Test changes needed because no Surah is pending any more:**
- The "pending Surah" widget and repository tests used real pending files (most recently 101 and 114). They now use a `pendingSurah()` fixture with placeholder names (`test/data/fixtures.dart`), so the pending path stays covered.
- The production test now expects `CONTENT_PENDING` to be absent.

**Verse-wording note:** all items use reported or descriptive paraphrase. Items closest to the verse should still be checked by a human (risk R-05), especially 101-c01/p01, 107-p01–p04, 113-c01 and 114-c01.

## 6. Religious accuracy concerns

1. **AI drafting (R-08):** every item maps to source text that was read, but the wording is AI paraphrase.
2. **Ibn Kathir not consulted for 101–114.**
3. **"Say" classification:**
   - 113-c01 and 114-c01 are explicit, following pilot 112-c01. al-Saʿdi words both generally ("say it seeking refuge"; "the servant should seek refuge"); al-Mukhtasar and al-Muyassar address them to the Messenger.
   - 109-c01 is kept derived: the declaration is spoken to particular disbelievers (al-Muyassar 109:5), and al-Saʿdi also frames it as addressed to the Messenger.
   - The scholar should settle one rule for all four.
4. **109:6** is flagged `context_sensitive`: it must not be shown as approval of other religions.
5. **Commands to the Prophet ﷺ** stay derived: 108-c01 (prayer and sacrifice; no ruling on which sacrifice), 110-c01.
6. **107-c01 and 107-c02** come from al-Saʿdi's own summary of the Surah's lessons, mirroring its warnings.
7. **Named individuals:** Abu Lahab and his wife (111) and Abrahah (105) appear in overviews only; 111-p01 says it is not permission to condemn particular people today.
8. **Left out deliberately, held for the scholar:**
   - magic (113:4; al-Saʿdi says it is real) and the evil eye beyond al-Saʿdi's mention;
   - descriptions of al-Kawthar and the Basin;
   - historical details of the elephant year;
   - al-Saʿdi's barzakh remark (102:2);
   - al-Saʿdi's link of 106:1 to Surah 105.

## 7. Unresolved source limitations

- **Editions unconfirmed (B-03):** digital copies only, no page numbers.
- **Data quirks in the digital texts** (recorded in each research document §1):

  | Surah | Quirks |
  |-------|--------|
  | 101 | al-Muyassar: 7 and 9 missing |
  | 102 | al-Muyassar: 6–8 missing. al-Saʿdi: 3–5 one entry |
  | 104 | al-Muyassar: 9 missing; 6–7 near-duplicates |
  | 105 | al-Muyassar: 4 missing. al-Saʿdi: 2 and 5 overlap |
  | 106 | al-Muyassar: 1–2 duplicates |
  | 107 | al-Mukhtasar: 4–5 one entry. al-Muyassar: 5 missing |
  | 108–110, 113 | none found |
  | 111 | al-Muyassar: 3–4 near-duplicates |
  | 114 | al-Saʿdi: one entry for the whole Surah |

- **QuranEnc** exposes no version for al-Mukhtasar.

## 8. Questions requiring scholarly review

- Each research document lists them in §6: **11 in total** for the 12 new Surahs (none new for 101, 102 and 114).
- **Main questions:**
  - Should "Say" in 109, 112, 113 and 114 be classed the same way, and which way?
  - Should the 7 empty sections in the project (094, 097, 104, 106, 109, 110, 111) be declared in `emptySections`, or should items be added?
  - Should a ruling on sacrifice (108:2) or a belief item on magic (113:4) be drafted, from a source that states it?
  - Are 107-c01/c02 (from al-Saʿdi's summary) acceptable?
- The pilot questions for 103 and 112 and all questions from Batch 10.1–10.10 remain open.

## 9. Files created or modified

- **Created:**
  - `content/research/101-al-qariah.md`, `102-at-takathur.md`, `104-al-humazah.md`, `105-al-fil.md`, `106-quraysh.md`, `107-al-maun.md`, `108-al-kawthar.md`, `109-al-kafirun.md`, `110-an-nasr.md`, `111-al-masad.md`, `113-al-falaq.md`, `114-an-nas.md`
  - this report
- **Modified (content):**
  - `assets/data/surahs/101.json`, `102.json`, `104.json` … `111.json`, `113.json`, `114.json` (pending → draft)
  - `assets/data/surah_index.json` (statuses)
  - `content/tracker_notes.json` (entries 101–114, except the existing pilot entries 103 and 112)
  - `CONTENT_PRODUCTION_TRACKER.md` (regenerated)
- **Modified (tests):**
  - `test/data/fixtures.dart`: adds `pendingSurah()` and `indexWithStatus()`.
  - `test/data/pilot_content_test.dart`: covers all 114 Surahs; the access date is checked for 11–114 except the pilot Surahs.
  - `test/data/surah_index_test.dart`: 0 pending; every Surah available; the pending-repository test uses the fixture.
  - `test/data/validator_test.dart`: production no longer reports `CONTENT_PENDING`.
  - `test/widget/content_states_test.dart`: the pending-Surah screen test uses the fixture.
  - `test/widget/pilot_reading_test.dart`: adds Surah 107.
- **Not committed (git-ignored):** the working files in `tool/research/drafts/` and the Tafsir cache.
- **Not changed:** Surahs 001–100, 103 and 112, the app code and the design.

## 10. Actual completion status

| Requirement | Status |
|-------------|--------|
| 12 new Surahs with structured drafts (overview, commands, prohibitions) | ✅ draft (5 sections empty, by the sources) |
| Pilot 103 and 112 reviewed | ✅ read, unchanged |
| Every claim referenced, or flagged unresolved | ✅ |
| Explicit and derived distinguished; reasons in notes | ✅ |
| Short sections not padded | ✅ |
| Development validation | ✅ passed (11 warnings) |
| Production rejects drafts | ✅ |
| Tracker updated | ✅ |
| Debug APK build | ✅ built |
| Religious review | ❌ not started (no reviewer) |
| Ibn Kathir for 101–114 | ❌ not done |
| Device or offline test | ❌ not performed |

**Batch 10.11 is complete as a draft batch, and Phase 10 drafting now covers all 114 Surahs.** No further work (a new phase, review preparation or any edit to the drafts) starts without the owner's authorization.
