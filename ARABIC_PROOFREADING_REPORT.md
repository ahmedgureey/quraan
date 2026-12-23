# Arabic Proofreading Report: Phase 13

Date: 2026-12-18. AI-assisted proofreading of the Arabic (ar) master text: overview, titles and explanations of all 114 Surahs (986 claims). **Not a review by a qualified Arabic editor or a scholar.** Status: `ar: corrected` (AI) in all 114 records; qualified language review and meaning review `pending`.

## 1. Numbers

| Measure | Count |
|---|---:|
| Claims proofread | 986 |
| Claims edited | 207 (78 Surah files) |
| Edits | 217 (114 major) |
| Open findings | 46 religious (all languages), 15 linguistic on Arabic wording |

| Edit type | Count |
|---|---:|
| verse_wording (Quranic wording rephrased) | 134 |
| grammar (النحو والصرف) | 45 |
| punctuation (، ؛ ؟ : and sentence splits) | 22 |
| sentence_structure | 18 |
| readability | 13 |
| diacritics | 10 |
| terminology / consistency / word_choice | 5 / 5 / 2 |
| digits | 3 |
| repetition | 1 |

## 2. Rules applied

- **Religious meaning unchanged.** Every rewrite keeps:
  - the ruling verb (أُمر، نُهي، يجب، ينبغي، حذّر، توعّد);
  - the attribution (قال السعدي / الميسر / المختصر / ابن كثير);
  - conditions, exceptions and the addressee.
- Classification, nature and flags were not touched. Where the wording and the type disagree, this is recorded as a `religious` finding, not changed.
- **No Quranic verse text.** Phase 12 left 93 open verse-wording issues, and the wider `verse_overlap` scan found 94 runs of 4 or more words. The agents rewrote all of them, and more found by reading, in reported speech in their own MSA. Examples:
  - «لا يغني عنه ماله» → «لا ينفعه ماله»
  - «إلا الذين آمنوا وعملوا الصالحات» → «ويُستثنى من ذلك أهل الإيمان والعمل الصالح»
  - «والآخرة خير وأبقى» → «مع أن الآخرة أفضل وأدوم»
- **Remaining:**
  - 005-p06 keeps الخمر والميسر والأنصاب والأزلام. These are the fixed names of the four things, and recorded as a fixed term.
  - 014-c03 keeps the formula «لا إله إلا الله».
  - 009-p03 keeps a three-word quotation as reported speech.
- **Natural MSA.** Phrasing that read like translated Somali or English was recast. Two examples: a first-person al-Muyassar paraphrase changed to reported speech (039-c02), and a clause without a governing verb (039-c03).

## 3. Grammar, spelling and punctuation (examples)

| Claim | Problem | Correction |
|---|---|---|
| 004-p05 | «والتيمم» depended on «نُهي عن», so it read as if dry ablution were forbidden | «ويُشرع التيمم», which matches so/en |
| 010-p01 | «فلما كشفه» made the person the one who removed the harm | «فلما كشفه الله عنه» |
| 083-c01 | «يتسابقوا» without a governing particle | «ليتسابقوا» |
| 098-overview | «مخلصين له» with no noun to agree with | «بإخلاص» |
| 024-p01 | Missing «أنّ» | Added |
| Many (043–056, 022–032) | Run-on sentences before scholar attributions | Split, with «وقال» added before «قال» where it was missing |
| 033-c01, 022-c02, 023-overview, 027-p05, 032-overview, 043-p04 | Punctuation | Commas and colons as MSA requires |
| 009-p01, 019-p01, 020-p02 | Latin dashes inside Arabic | Arabic punctuation or parentheses |

Hamza, alif maqsura and ta marbuta: the agents found no systematic errors. Individual fixes are included in the grammar edits.

## 4. Diacritics (التشكيل)

> Replaced on 2026-12-23: the content is now fully vocalised (ARABIC_LINGUISTIC_VERIFICATION_REPORT.md). The text below describes Phase 13.

- **Rule:** tashkeel only where a word would otherwise be misread, never decorative, and never full vocalisation (which looks like verse text).
- **Added:**
  - passive marks: أُمِر / يُشرع / يُسمَّ / أُعطي / أُوحي / ويُجزَون / لن يُعذَّبوا / تُعجب;
  - distinguishing shaddas: مطهّرة، العليّ، يصلّون، الصدّيقين;
  - case endings that resolve ambiguity: صاحبُه، اعتداءً;
  - مَن (who) where it could be read as مِن.
- **Removed:**
  - decorative tanween and shadda (أهلٌ in 074-c05, أب/ابن in 031-c08, and items in 061, 062, 064, 066);
  - in 033-c04, a decorative shadda in تبنّوهم, and the fully marked تُعُمِّد replaced by the noun التعمد.
- **Result:** the highest share of diacritics in any field is 13% (a title with two marks); most fields have none. `POSSIBLE_VERSE_TEXT` (heavy diacritics) is not triggered anywhere.

## 5. Verse-wording detection: what the tool can and cannot see

- `tool/research/verse_overlap.dart` compares the Arabic with the verses quoted inside the cached al-Sa'di and Ibn Kathir texts (extended in Phase 12). After Phase 13 it reports only the 005-p06 fixed term.
- It **cannot** see a verse that neither Tafsir quotes in brackets. The agents found and rewrote several such runs by reading, for example:
  - 014-p01 and 020-c04 (7 words);
  - 020-p03 (6 words);
  - 042-c05 (42:38);
  - «من أوتي كتابه بيمينه/بشماله» in Surah 69;
  - 098, 100, 104 and 113.
- A full check needs the complete verse text, which the project does not store (rule 1 of CLAUDE.md, offline and no verse text). **An Arabic editor should still read the text for near-verse wording.** 15 rewrites are flagged as linguistic findings, mainly in 058–070, for a reviewer to confirm the new wording.

## 6. RTL and typography in the app

The app test is in LANGUAGE_QUALITY_REPORT.md §6.
- RTL direction, alignment, punctuation, diacritics, ﷺ and the order of mixed Arabic and digits are correct, with no missing glyphs or reversed text.
- One problem was found and fixed: the numeric range "(17: 22–39)" broke after the dash. Arabic text now writes «في الآيات من 22 إلى 39» (017) and «في الآيات من 151 إلى 153» (006).
- Validator rules added:
  - Latin `, ; ?` in Arabic, and Arabic-Indic digits, give a `TEXT_TYPOGRAPHY` warning (0 now);
  - control and zero-width characters give a `TEXT_INTEGRITY` error (0).

## 7. Open findings for the Arabic editor or scholar

- **Wording (linguistic):**
  - Confirm the 134 verse-wording rewrites, especially the 15 flagged in 058–070.
  - 029-c06: «أثنى الله على جزاء من صبروا» is an unusual collocation; it was left unchanged to avoid a change in meaning.
- **Religious (scholar):** 46 findings, listed in LANGUAGE_CORRECTIONS_LOG.md §3. Most were carried over from Phases 11 and 12:
  - type vs wording: 007-p02, 018-c02, 033-p01, 113-p01;
  - jussive as an explicit command?: 058-c04, 064-c03;
  - Makki/Madani labels: 076, 083;
  - disputed rulings: 011-c04, 051-c04, 073-c01;
  - and others.
  - New: 021-overview lists Mary after "many prophets", which can be read as counting her as a prophet.

Every Arabic edit is recorded with its exact before and after text. Undoing them gives exactly the Arabic that the Phase 11 audit checked; `content_audit.dart --check` verifies this.
