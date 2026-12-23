# Somali Proofreading Report: Phase 13

Date: 2026-12-18. AI-assisted proofreading of the Somali (so) overview, titles and explanations of all 114 Surahs (986 claims). **Not a native-speaker review.** Status: `so: corrected` (AI) in all 114 records; qualified language review `pending`.

## 1. Numbers

| Measure | Count |
|---|---:|
| Claims proofread | 986 |
| Claims corrected | 565 |
| Edits | 636 (40 major) |
| Open linguistic findings for a native speaker | 8 |

| Edit type | Count | What it was |
|---|---:|---|
| capitalization | 349 | Scholar names at the start of a sentence: "Al-Sacdi:", "Al-Muyassar …" (mid-sentence stays "al-") |
| consistency | 142 | Somali made to say what the Arabic says (missing qualifier, speaker, intensity or object) |
| grammar | 123 | Naxwe: verb agreement; *waa … yahay/yihiin* mixed with a finite verb; negation scope; habitual vs progressive forms; wrong pronoun (e.g. 102-c01 "dembiyadiisa" read as *His* sins) |
| spelling | 77 | Higgaad: dambi (not dembi), keligiis, burisaa (not buriysaa), og yahay, neceb tahay, u dhow tahay, xad-gudub, dambi-dhaaf |
| word_choice | 70 | Unnatural or misleading words replaced (see §2) |
| sentence_structure | 64 | Sentences over about 35 words split; broken clauses repaired |
| terminology | 44 | Glossary forms: soo-bixinta (البعث), faridda wanaagga, Shaydaanka/shayaadiinta, Rasuulka ﷺ vs Nebiga ﷺ as the Arabic has them |
| readability, punctuation, repetition | 17 / 13 / 9 | |
| verse_wording | 6 | Somali that read like a translation of the verse, now reported speech |

## 2. Most important corrections

**Meaning brought back in line with the Arabic (major):**

| Claim | Problem | Now |
|---|---|---|
| 001-p01 | Could be read as "not every kind of worship" | No kind of worship at all may go to anyone else |
| 003-p04 | "laban-laab" (double) | "many times over" (أضعافًا كثيرة) |
| 004-p03 | "walaalaha" (siblings) | Sisters (as in the Arabic), nieces made precise |
| 018-overview, 018-c01 | فعليه rendered weakly ("ha sameeyo") | "waa inuu" / "waajib ku tahay" |
| 024-p01 | The jussive did not say Allah prohibited it | ونهى rendered |
| 030-c06 | Wrong addressee | The Prophet ﷺ is commanded not to let the others drive him to impatience |
| 033-c10 | Stated as plain fact | Allah *promised* (وعدهم) |
| 047-p02 | المتوقع rendered "laga cabsanayaa" (it is feared) | "laga filayaa" (it is expected) |
| 072-c03, 076-c01 | "ka sii mudan" could reverse من باب أولى | Others are even further from having that power |
| 093-overview | Added "than this world" | Removed (the Arabic only says the Hereafter is better for him) |
| 094-overview | Command made impersonal | Addressed to the Prophet ﷺ (تأمره) |
| 096-c02, 096-c03 | Added details (Abu Jahl forbidding prayer; "the rich one") | Removed; الطاغي only |
| 098-c02 | "lasting residence" and "for ever" missing | Restored |
| 009-overview | A Phase 12 correction had not been applied | "ka hormarinta … Rasuulkiisa" |

**Speaker restored:**
- In 34–39 (and elsewhere) أخبر/أمر/أنكر/أثنى الله had become an impersonal passive. It is "Alle wuxuu …" again (034-c01, 035-c02, 035-c06, 036-p04, 037-p04, 038-c02, 038-c04, 039-c01, 033-p06).

**Words replaced because ordinary readers would misread them:**
- *awliyo* for أولياء: most readers understand "saints". It is now *xulafo / saaxiibo* (allies) or *ilaaliyeyaal* (patrons), by context. A native speaker must confirm this (TQ-07).
- *ku marmarsiyoodeen* (043), *Alle-na* (073, 082, 089), *dambi-dhaaf badane* (071-c02) and *waa u dambi-dhaafe* (085-c01) were recast as natural verb forms.

## 3. Open findings (need a native Somali editor)

| Claim | Word or phrase | Question |
|---|---|---|
| 003-p01, 005-p04, 007-p01 | xulafo / saaxiibo / ilaaliyeyaal for أولياء | Clearest Somali without implying "saints" (TQ-07) |
| 024-c07 | hodmiyo | Natural for "enrich"? |
| 035-p01 | khiyaamoobaan / ka khiyaameeyo Alle | Best verb for غرّ (to delude about Allah) |
| 038-c03 | la-hawlgalayaal | For الشركاء; alternative *shuraakada* |
| 101-overview | suuf la kala fiiqay | Carded wool (الصوف المنفوش) |
| 113-p01 | cayn-dhaliyuhu | One who casts the evil eye (العائن) |
| 067-p01 | dhulka la liqsiiyo | Flagged by an agent in its report but not recorded as a finding |

Open glossary questions affecting Somali: TQ-01 (Alle vs Ilaahay), TQ-04 (aayad), TQ-05 (loanwords in brackets), TQ-07.

## 4. Limits

- The AI can find grammatical and orthographic errors and meaning drift against the Arabic. It cannot reliably judge whether a phrase sounds natural to Somali readers in different regions.
- Northern vs southern usage and *dh/r* variants were not normalised beyond the glossary.
- Every edit (before and after) is in `reports/proofreading/NNN.md`, so a native editor can review the changes rather than the whole text.

## 5. One spelling per word (2026-12-23, owner's choice)

The owner chose one form for words that were written two ways: *nimco* (not nicmo), *Nabiga* (not Nebiga), *dambi* (not dembi), *weydii* (not weyddii), *abaalmarin* (not abaal-marin), past tense *-ay* (not -ey), and *r* for *dh* in words such as *yeer, gaar, xir, yiri, caro, ciriiri*. A few misspellings were corrected too (ammaanay, farriin, aayaddan, ummad, Suuraddu, and "barto" for "baarto" in the introduction of 071).

- 521 Surah texts in 109 Surahs (each has an entry in `content/proofreading/`) and 123 educational texts changed.
- A comparison with the previous commit found no change outside Somali text and `contentVersion`, and the same number of words in every text.
- This replaces "*dh/r* variants were not normalised" in §4.
- Done by an AI and **not reviewed by a native Somali editor**. Open: *amaanada / ammaanada* (trust) still appears both ways.
