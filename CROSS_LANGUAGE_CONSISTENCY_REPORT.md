# Cross-Language Consistency Report: Phase 13

Date: 2026-12-18. AI-assisted comparison of Somali, Arabic and English for all 986 claims of the 114 Surahs. **Not a human meaning review.** Status: `crossLanguage: corrected` (AI) in all 114 records; religious meaning review `pending`.

This report keeps **semantic** problems apart from ordinary grammar. Grammar is covered in the three language reports.

## 1. Structural consistency (automatic, all 114 Surahs)

| Check | Result | How it is guaranteed |
|---|---|---|
| Same teaching ID in all languages | Yes | One `id` per teaching; the text map holds so/ar/en |
| Same classification (`type`, `nature`, flags) | Yes | Single fields. Unchanged since the last commit (structural diff) |
| Same Quran references (`verses`) | Yes | Single field. Unchanged; validated against the index ayah counts |
| Same Tafsir references | Yes | Single field. Unchanged |
| All three languages present, none empty or copied | Yes | `validate_content` (MISSING/EMPTY, UNTRANSLATED_TEXT, TEXT_INTEGRITY): 0 |
| Translations linked to the current Arabic | Yes | `translation_link --list`: 0 stale links after the Arabic edits |

## 2. Semantic consistency (AI reading, claim by claim)

The agents compared each claim's meaning, conditions, intensity, addressee and attribution in the three languages. Wherever Somali or English differed from the Arabic, they corrected Somali or English (edit type `consistency`). The Arabic was never changed to fit a translation.

| Language | Consistency edits | Of which major |
|---|---:|---|
| Somali | 142 | Most of the 40 major Somali edits |
| English | 62 | Most of the 18 major English edits |
| Arabic | 5 | Only where the Arabic grammar itself misled (004-p05, 010-p01) or an honorific was missing |

**Kinds of differences found and fixed:**

| Kind | Examples |
|---|---|
| Obligation vs recommendation | 018-overview / 018-c01 (فعليه rendered weakly in Somali) |
| Command vs description | 002-c04 (نهاهم as a description), 094-overview (impersonal), 102-c01 (title with an added imperative) |
| Prohibition vs warning | "forbidden/prohibited" aligned with نهى / حرّم; 065-p01 ("should not" → "may not") |
| Lost qualification | 001-c01 ("some of" the names), 002-c10 (witnessing), 059-c03 ("among" the successful), 098-c02 ("for ever") |
| Added interpretation | 065-c03, 093-overview, 096-c02/c03, 106-c01, 112-c01 |
| Wrong speaker or agent | 010-p01 (ar), 030-c06, 033-c10, 048-p01, Somali passives in 034–039 |
| Reversed or ambiguous sense | 001-p01, 047-p02, 072-c03, 076-c01, 004-p05 (ar) |
| Faith / belief / tawheed / Hereafter terms | Glossary G01–G76 applied; no "avoid" forms left (`translation_review`) |

## 3. Open semantic and religious findings

- **Semantic (1):** 045-c03. In al-Muyassar's sentence, the masculine pronoun in حكمه may refer to Allah or to the Prophet ﷺ. Somali and English refer it to the Sharia ("its rulings"). Its `crossLanguage` stays `open` until a scholar decides.
- **Religious (46):** recorded per claim in LANGUAGE_CORRECTIONS_LOG.md §3. Each of the three languages renders these claims at the same strength as the Arabic; none is decided. Main groups:
  - classification vs wording (e.g. 007-p02, 018-c02, 033-p01, 113-p01);
  - whether a jussive or an address to the Prophet ﷺ makes an explicit command (058-c04, 064-c03, 112-c01, 113-c01, 114-c01, 033-c01);
  - disputed or abrogated rulings (011-c04, 045-c01, 051-c04, 073-c01);
  - Makki/Madani labels (076, 083);
  - points of Tafsir detail (002-c10, 003-p04, 053-c03, 092-c02 and others);
  - **new in Phase 13:** 021-overview lists Mary after "many prophets", which can be read as counting her as a prophet.

## 4. Terminology across languages (spot list)

| Concept | Arabic | Somali | English | State |
|---|---|---|---|---|
| Tawheed | التوحيد | tawxiidka / kelinimaynta Alle | the oneness of Allah (tawheed) | Uniform |
| Shirk | الشرك | shirki | associating partners with Allah (shirk) | Uniform |
| Iman | الإيمان | iimaan | faith | Uniform |
| Taqwa | التقوى | cabsida Alle / taqwo (glossary) | mindfulness of Allah (taqwa) | Uniform; TQ-03 open |
| Sabr | الصبر | samir | patience | Uniform |
| Tawbah | التوبة | toobad | repentance | Uniform |
| Salah | الصلاة | salaadda | the prayer | Uniform |
| Zakah | الزكاة | sakada | zakah | Uniform (last "zakat" fixed in Phase 12) |
| Forgiveness | المغفرة | dambi-dhaaf | forgiveness | Uniform (spelling fixed in Phase 13) |
| Hypocrisy | النفاق | nifaaq / munaafiqiinta | hypocrisy / the hypocrites | Uniform |
| The Hereafter | الآخرة | aakhirada | the Hereafter | Uniform |
| Allies (أولياء) | أولياء | xulafo / ilaaliyeyaal | allies / patrons | Changed in Phase 13; TQ-07 open |

"Uniform" means the glossary form is used and the automatic "avoid" check finds nothing. Whether each use is the best word in its context is for the human reviewers.
