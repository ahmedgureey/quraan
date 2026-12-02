# PILOT_CONTENT_REPORT — Phase 9: four-Surah pilot

> **Technical completion is not religious approval.** All pilot content is an AI-assisted **draft** (`status: draft`, `aiAssisted: true`). No person has source-checked it, no scholar has reviewed it, and no translation has been reviewed. No qualified reviewer has been appointed yet (blocker B-01).

Date: 2026-12-02. Claim-by-claim record: [PILOT_REVIEW_MATRIX.md](PILOT_REVIEW_MATRIX.md). Research notes: [content/pilot/](content/pilot/).

## 1. Research methodology

1. **Sources:** the four approved works only, from digital copies:

   | Source | Provider | Access |
   |--------|----------|--------|
   | al-Saʿdi | Quran.com | resource 91 |
   | Ibn Kathir | Quran.com | resource 14 |
   | al-Muyassar | Quran.com | resource 16 |
   | al-Mukhtasar | QuranEnc | `arabic_mokhtasar` |

   The Arabic text was downloaded through each provider's public API on 2026-12-02, and the URL pattern used for each provider was confirmed by opening sample pages (Surah 112) and finding the expected commentary text. Not every one of the 136 links was opened individually.
2. **Reading:**
   - **Surahs 1, 103 and 112:** al-Saʿdi, al-Muyassar and al-Mukhtasar were read in full; Ibn Kathir at the passages used.
   - **Al-Baqarah:** al-Mukhtasar and al-Muyassar were surveyed in full (286/286 verses) to map themes and list every command, prohibition, warning and supplication. For each selected verse, both were then re-read directly, and al-Saʿdi was checked for 9 verses. Ibn Kathir was not read for Al-Baqarah.
3. **Drafting:** Arabic is the canonical text. Somali and English are provisional renderings for layout testing. Every item records its classification reasoning in `verification.notes` (marked "AI research note (unreviewed)").
4. **No model knowledge alone:** every claim maps to source text read in this phase. Points found in only one source, or needing a ruling, were left out or flagged and listed as questions.

## 2. Sources actually consulted and limitations

| Source | Used for | Limitation |
|--------|----------|------------|
| al-Saʿdi (Quran.com) | 1, 103, 112 in full; 9 verses of 2 | Printed edition behind the digital text not stated |
| Ibn Kathir (Quran.com) | 103, 112 (vv. 2–4), 1 (selected passages) | Not read for Al-Baqarah; edition not stated |
| al-Muyassar (Quran.com) | All four Surahs in full | Edition not stated |
| al-Mukhtasar (QuranEnc) | All four Surahs in full | Version not exposed by the API |

- No printed book was consulted, so **no volume or page numbers** exist. Each reference carries a `digitalReference` (provider, URL, verse, access date) and `location` stays empty, as the guidelines require.
- The editions are still unconfirmed (B-03). A source checker must confirm that each digital text matches the selected printed edition.

## 3. Pilot drafts and counts

| Surah | Āyāt | Commands | Prohibitions | Explicit cmd. | Derived guid. | Explicit proh. | Derived warn. | Flagged |
|-------|-----:|---------:|-------------:|--------------:|--------------:|---------------:|--------------:|--------:|
| 001 Al-Fātiḥah | 7 | 6 | 3 | 0 | 6 | 0 | 3 | 2 (context) |
| 002 Al-Baqarah | 286 | 10 | 10 | 10 | 0 | 8 | 2 | 8 (7 legal, 3 context; two items carry both) |
| 103 Al-ʿAṣr | 3 | 4 | 1 | 0 | 4 | 0 | 1 | 0 |
| 112 Al-Ikhlāṣ | 4 | 2 | 2 | 1 | 1 | 0 | 2 | 0 |

Each Surah also has an overview with references: 4 overviews, 38 teachings and 136 references in total. Every teaching has 2–5 references from approved sources.

## 4. Classification results (key findings)

- **Al-Fātiḥah has no explicit command.** Verse 6 is imperative in form but is a **supplication** to Allah. Verse 5 is the servant's declaration. All teachings are derived.
- **Al-ʿAṣr has no explicit command or prohibition.** Verse 3 describes those exempt from loss. Its four qualities are derived guidance, and the loss in verse 2 is a derived warning, not a prohibition.
- **Al-Ikhlāṣ has one explicit command** (verse 1, addressed to the Messenger ﷺ). Its negations (no child or parent; no equal) are **derived warnings, never explicit prohibitions**.
- **Al-Baqarah:**
  - All 10 commands and 8 of the 10 prohibitions are explicit in the wording (imperative, *kutiba*, *lā* + jussive, *ḥarrama*, *lā yaḥillu*).
  - Hypocrisy (2:8–20) and concealment (2:159) are derived warnings, because they describe a group or state a threat.
  - Addressee was checked: prayer and zakah cite 2:110 (believers), not 2:43 (Children of Israel).
- Short Surahs were not expanded: 5 items for Al-ʿAṣr and 4 for Al-Ikhlāṣ.

## 5. Reference verification status

| Check | Result |
|-------|--------|
| References from approved sources only | ✅ all 136 |
| Traceable (digital copy with URL, verse, access date) | ✅ all 136 carry one; URL pattern confirmed per provider on sample pages |
| Printed location (volume/page) | ❌ none, since no printed edition was used |
| Source check by a person | ❌ pending |
| Scholar review | ❌ pending |
| Flagged items (legal or disputed) cite ≥ 2 sources | ✅ (tested) |

## 6. Religious accuracy concerns

1. **AI drafting risk (R-08):** wording was paraphrased from the commentary by an AI. Nuance may be lost, even though every point maps to a source.
2. **Al-Baqarah relied mainly on the two concise tafsirs.** Ibn Kathir was not consulted, and al-Saʿdi only for 9 verses.
3. **Survey step:** the whole-Surah survey of Al-Baqarah was done by an AI research subagent. Every *selected* item was re-checked directly against the text, but completeness of the survey (items not selected) was not independently verified.
4. **Legal items** (prayer and zakah, fasting, divorce, debts, foods, riba) state the core rule and the main exceptions. Further conditions are listed in the notes, not the text.
5. **Theological wording** (names and attributes, as-Ṣamad, "as befits His majesty") needs a scholar's precise review.
6. **Context-sensitive items** (1:7 groups; 2:159 concealment) describe traits rather than naming the groups the sources mention as examples.
7. **Interpretation differences documented, not resolved:** meaning of al-ʿAṣr; the fidya in 2:184; witnessing trade (2:282); scope of "no compulsion" (2:256, not selected).

## 7. Questions requiring scholarly review

The full list is in each research note (§ "Questions for the scholar") and the matrix's "Open points" column. The most important:

1. Is the Al-Fātiḥah classification (no explicit command) correct?
2. Should Al-Ikhlāṣ verse 1 be presented as a command to every believer?
3. Al-Baqarah selection: should fighting, "no compulsion" or 2:280 be included?
4. Al-Baqarah fasting: should the fidya be mentioned, and if so which view?
5. Should 001-c04, c05 and p01 be merged?
6. 1:7 and 2:159: should the examples the sources give be named?
7. Should virtues and occasions of revelation (Ibn Kathir) be added to overviews?

## 8. Translation limitations

- **Somali and English are provisional AI renderings** (`translations: draft`), made to test length and layout. They are not approved translations.
- Somali religious terms follow the draft glossary (all terms still `proposed`). New terms used in the pilot are added to the glossary as `proposed` (§11).
- The honorific ﷺ is used in all three languages, pending the owner's decision (TS-3).
- Full translation and language review: Phases 12–13.

## 9. UI/UX testing results

| Area | Method | Result |
|------|--------|--------|
| Three-section structure, numbered lists, spacing | Browser (release web build, 375×812) and widget tests | ✅ |
| Long content (Al-Baqarah, 20 items, 2-paragraph overview) | Widget test, browser | ✅ scrolls; all items reachable; count labels correct |
| Short content (103, 112) | Widget tests, browser | ✅ no padding, no filler elements |
| Arabic RTL | Browser (Al-Fātiḥah), existing matrix tests at 320dp × 2.0 | ✅ Verse ranges display right-to-left (e.g. "الآيات 6–7"); the language reviewer should confirm this convention |
| Dark mode, text scale 1.6 / 2.0 | Browser, matrix tests | ✅ no overflow. **Issue found and fixed:** Previous/Next buttons broke words mid-word at 1.6×; they now stack vertically at large text sizes (tested) |
| Reference presentation | Widget test, browser | ✅ classification badge ("Stated explicitly" / "Derived from Tafsir"), verse numbers, and source plus verse on "Show references" |
| Pending vs draft vs reviewed-empty | Browser and tests | ✅ pending = "In preparation"; draft = draft banner; reviewed-empty = "none identified" |
| Draft labelling | All languages | ✅ banner reworded: "in preparation, not independently approved, not ready for distribution"; list notice now says "draft content awaiting scholarly review" (it previously still said "sample text") |
| Release gating | Test | ✅ the release build refuses all four drafts |
| **Bug found by real content** | Widget tests | Al-Baqarah's file (65 KB) exceeded Flutter's 50 KB `loadString` isolate threshold, and loading hung in tests. Fixed: the service decodes bytes directly (the largest file is ~65 KB) |
| Physical device, emulator, offline mode, iOS | — | ❌ **not performed** (no device or emulator on this machine; iOS needs a Mac) |
| Screenshots | Browser pane only | Captured during testing; not saved as files |

## 10. Automated validation results

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | **PASSED**: 0 errors, 4 warnings (`SOURCE_EDITION` ×4) |
| `dart run scripts/validate_content.dart --production` | **FAILED, as expected**: `NOT_VERIFIED` (unverified drafts), `CONTENT_PENDING` ×110, `SOURCE_EDITION` ×4. No `PLACEHOLDER_*` errors remain |
| `dart run scripts/validate_l10n.dart` (dev and `--production`) | PASSED |
| `flutter analyze` | 0 issues |
| `flutter test` | **357/357 passed** (326 at the end of Phase 8) |

**New or changed validator rules:**
- `UNTRACEABLE_REFERENCE`: a real reference with neither a printed location nor a `digitalReference` (warning in drafts, error when verified or in production).
- `MISSING_REFERENCES`: now also warns for explicit items and for overviews in non-placeholder drafts.

**New tests:**
- `test/data/pilot_content_test.dart`: honest review record, counts, traceable approved sources, flags, no placeholders, classification, release gating.
- `test/widget/pilot_reading_test.dart`
- Traceability rules in `review_record_test.dart`.

## 11. Methodology improvements (applied in this phase)

| Change | File | Why |
|--------|------|-----|
| Supplication rule: imperatives addressed to Allah are never `explicit_command` | CONTENT_GUIDELINES §5 | Al-Fātiḥah 1:6 |
| Addressee check: cite the verse that addresses believers or people; commands to past nations only when a source extends them | CONTENT_GUIDELINES §5 | 2:43 vs 2:110 |
| Negating statements of belief → derived warnings | CONTENT_GUIDELINES §5 | Al-Ikhlāṣ |
| Long Surahs: survey the whole Surah first; overview must state the selection is not exhaustive | CONTENT_GUIDELINES §4 | Al-Baqarah |
| Digital-copy references: required format; location stays empty | TAFSIR_SOURCES §5, template | All pilot references |
| Research notes in `content/pilot/` (outside assets); "AI research note (unreviewed)" prefix in `verification.notes` | Workflow §4, template | Separates evidence from app data |
| Checklist items for supplication, addressee, omitted conditions | CONTENT_REVIEW_CHECKLIST | Pilot findings |
| Glossary additions (proposed): ḥamd, istiʿānah, ṣirāṭ mustaqīm, aṣ-Ṣamad, riba, fidya | ISLAMIC_TERMINOLOGY_GLOSSARY | Terms used in the pilot |

## 12. Readiness for Phase 10

**Technically ready, religiously not approved.** The schema, validator, preview and gating work with real content. Before Phase 10:

1. The owner appoints reviewers (B-01) and confirms editions (B-03).
2. A source checker and a scholar review the 42 pilot records using the matrix.
3. Ibn Kathir is consulted for the Al-Baqarah items.
4. The owner and scholar answer the questions in §7, and the methodology is revised again from their feedback.
5. Device and offline testing on Android, and iOS testing on a Mac.

## 13. Files

- **Created:**
  - `content/pilot/{001-al-fatihah,002-al-baqarah,103-al-asr,112-al-ikhlas}.md`
  - `PILOT_CONTENT_REPORT.md`, `PILOT_REVIEW_MATRIX.md`
  - `test/data/pilot_content_test.dart`, `test/widget/pilot_reading_test.dart`
- **Replaced (sample → draft):** `assets/data/surahs/{001,002,103,112}.json`
- **Modified:**
  - `surah_index.json` (statuses)
  - `metadata.json` (removed the `sample` source; contentVersion label)
  - `local_json_service.dart` (byte decoding)
  - `surah_validator.dart` (traceability)
  - `surah_details_screen.dart` (Prev/Next stacking)
  - ARB files and generated l10n (banner texts)
  - tests
  - methodology docs, DATA_MODEL, CLAUDE.md, ROADMAP
