# Pilot research — Surah 2 Al-Baqarah (البقرة)

> **Status: AI-assisted DRAFT research. Not source-checked by a person, not reviewed by a scholar, not approved.** Prepared in Phase 9 (2026-12-02). App file: `assets/data/surahs/002.json` (status `draft`, `aiAssisted: true`).

## 1. Sources and method

Same four digital copies as for Surah 103 (see `103-al-asr.md` §1), for 2:1–286, accessed 2026-12-02.

| Step | What was done |
|------|---------------|
| 1. Whole-Surah survey | The complete text of **al-Mukhtasar** and **al-Muyassar** for all 286 verses was read in chunks, with no verse missing in either file. This produced a thematic map and an exhaustive list of every command, prohibition, warning and supplication as the two works explain them, with conditions, exceptions and the points where they differ. The survey was done by a research subagent working only from the downloaded files. |
| 2. Selection | 10 + 10 items were chosen across the Surah's themes (faith, worship, guidance, social, family, financial, justice, obedience) by the criteria in CONTENT_GUIDELINES §4.1. Selection was not by order of appearance. |
| 3. Verification of each selected item | For every selected verse, the al-Mukhtasar and al-Muyassar commentary was re-read directly (not taken from the survey). For 2:153, 2:173, 2:188, 2:208, 2:229, 2:264, 2:275, 2:282 and 2:283, al-Saʿdi's commentary was also read. All matched the survey. |
| Batch 10.1 addition (2026-12-02) | Ibn Kathir's commentary was read at the start of each selected verse (2:8, 21, 22, 110, 136, 152, 153, 159, 168, 173, 183–184, 188, 208, 229, 231, 254, 264, 267, 275, 278, 282, 283). It supports every item, and 22 Ibn Kathir references were added. Findings: on 2:184 Ibn Kathir gives the same view as al-Mukhtasar (an early option, later replaced); on 2:282 he reports a difference over whether writing is a command, guidance or abrogated, so 002-c10 is now also flagged `disputed`. On 2:8 he distinguishes hypocrisy of belief from hypocrisy of action. No text was changed, so contentVersion stays 1 (never reviewed). |

## 2. Thematic map (from al-Mukhtasar and al-Muyassar)

| Verses | Theme |
|--------|-------|
| 1–20 | The Quran as guidance; believers, disbelievers, hypocrites |
| 21–39 | Call to worship Allah alone; challenge of the Quran; Adam |
| 40–123 | The Children of Israel: favours, covenants, failings; the People of the Book in the Prophet's time |
| 124–152 | Ibrahim and the Kaaba; the believers' creed; change of the qibla |
| 153–177 | Patience; Safa and Marwa; concealing revelation; tawhid; lawful and forbidden food; true righteousness (birr) |
| 178–203 | Retaliation, bequests, fasting, wealth, fighting, Hajj |
| 204–242 | Hypocrite vs. believer; entering Islam fully; Q&A legislation: spending, wine and gambling, orphans, marriage, menstruation, oaths, divorce, ʿidda, nursing, widows |
| 243–260 | Fighting and lending to Allah; Ṭālūt and Jālūt; Āyat al-Kursī; no compulsion; Ibrahim's accounts |
| 261–286 | Spending; riba; recording debts; accountability; the closing creed and supplication |

## 3. Teachings drafted

| ID | Teaching | Class. | Verses | Sources | Flags |
|----|----------|--------|--------|---------|-------|
| 002-c01 | Worshipping Allah alone | explicit_command | 21 | mukhtasar, muyassar | — |
| 002-c02 | Establishing prayer and giving zakah | explicit_command | 110 | mukhtasar, muyassar | legal_ruling |
| 002-c03 | Believing in all prophets and revelation | explicit_command (belief) | 136 | mukhtasar, muyassar | — |
| 002-c04 | Remembering and thanking Allah | explicit_command | 152 | muyassar, mukhtasar | — |
| 002-c05 | Seeking help through patience and prayer | explicit_command | 153 | saadi, muyassar, mukhtasar | — |
| 002-c06 | Fasting Ramadan (with the concessions) | explicit_command | 183–185 | mukhtasar, muyassar | legal_ruling |
| 002-c07 | Embracing Islam completely | explicit_command | 208 | saadi, mukhtasar, muyassar | — |
| 002-c08 | Keeping or parting with a wife kindly | explicit_command | 229, 231 | mukhtasar, muyassar, saadi | legal_ruling, context_sensitive |
| 002-c09 | Spending from lawful, good wealth | explicit_command | 254, 267 | mukhtasar, muyassar | — |
| 002-c10 | Recording deferred debts in writing | explicit_command | 282 | mukhtasar, muyassar, saadi | legal_ruling |
| 002-p01 | Warning against hypocrisy | derived_warning | 8–10 | mukhtasar, muyassar | — |
| 002-p02 | Do not set up partners with Allah | explicit_prohibition | 22 | mukhtasar, muyassar | — |
| 002-p03 | Warning against concealing revelation | derived_warning | 159–160 | mukhtasar, muyassar | context_sensitive |
| 002-p04 | Do not follow Satan's footsteps | explicit_prohibition | 168–169, 208 | mukhtasar, muyassar | — |
| 002-p05 | Forbidden foods (necessity exception) | explicit_prohibition | 173 | mukhtasar, muyassar, saadi | legal_ruling |
| 002-p06 | Do not consume others' wealth unjustly | explicit_prohibition | 188 | mukhtasar, muyassar, saadi | — |
| 002-p07 | Do not take a wife back in order to harm her | explicit_prohibition | 231 | mukhtasar, muyassar, saadi | legal_ruling, context_sensitive |
| 002-p08 | Do not cancel charity with reminders or hurt | explicit_prohibition | 264 | mukhtasar, muyassar, saadi | — |
| 002-p09 | Riba is forbidden | explicit_prohibition | 275, 278–279 | mukhtasar, muyassar, saadi | legal_ruling |
| 002-p10 | Do not conceal testimony | explicit_prohibition | 283 | mukhtasar, muyassar | — |

**Why explicit:** each `explicit_*` item rests on wording that both tafsirs render as a command or prohibition addressed to people or to believers: an imperative, *kutiba ʿalaykum*, *lā* + jussive, *ḥarrama* or *lā yaḥillu*. Hypocrisy (2:8–20) and concealment (2:159) are descriptions and threats, not prohibitions in the wording, so they are derived warnings.

**Addressee check:** prayer and zakah are cited from 2:110 (to the believers), not 2:43 or 2:83 (to the Children of Israel).

## 4. Conditions and exceptions preserved

| Item | Kept in the text | In notes only (scholar to decide) |
|------|------------------|-----------------------------------|
| c06 fasting | Obligation on the resident and healthy; concession for the sick (when fasting is hard) and travellers, with making up the days; ease intended | **Difference on the fidya (2:184):** al-Mukhtasar says it was an early option later abrogated by obligatory fasting; al-Muyassar says it is for those who cannot bear fasting |
| c08 divorce | Revocable divorce twice; keep kindly or part kindly with her rights | Khulʿ (2:229), third divorce (2:230), ʿidda (2:228) |
| c10 debts | Fixed-term debt; fair writing; debtor (or guardian) dictates without reduction; witnesses | Spot trade exempt; pledge when travelling (2:283); al-Mukhtasar "legislated" vs al-Muyassar "recommended" for witnessing trade; obligatory vs recommended writing |
| p05 foods | The four items; necessity without going beyond need | al-Saʿdi: locusts and sea fish excepted |
| p09 riba | Trade lawful, riba unlawful; repent and keep capital; warning of war | Definition of riba in detail |

## 5. Deliberately not selected (for the scholar)

- **Fighting (2:190–195, 216, 244):** major theme, but it cannot be summarised fairly in 1–3 sentences without its conditions (only those who fight; no transgression; sacred places and months). Omitted per CONTENT_GUIDELINES §9.
- **Wine and gambling (2:219):** both tafsirs say this verse prepared for a later prohibition. It is not the full ban.
- **No compulsion in religion (2:256):** the tafsirs differ on scope (al-Mukhtasar: the truth is clear; al-Muyassar: those from whom jizya is accepted).
- **Marriage with polytheists (2:221), apostasy (2:217), qiṣāṣ and bequests (2:178–182), Hajj details (2:196–203), ʿidda and nursing (2:228–237):** important legal topics needing scholar-led wording.
- **Debtor in hardship (2:280)** and **the closing supplication (2:285–286):** strong candidates. They were dropped only because of the 10-item limit.

## 6. Questions for the scholar

1. Is the selection representative? Should fighting, no compulsion or 2:280 replace any item?
2. c06: mention the fidya, and which view?
3. c10: is "are to write" acceptable, given the difference over whether writing is obligatory?
4. p03: describe by trait only (current), or mention the People of the Book as both tafsirs do?
5. (Resolved in Batch 10.1: Ibn Kathir now cited for all 20 items.) Should Ibn Kathir's distinction between the two kinds of hypocrisy (2:8) be reflected in 002-p01?
6. Honorifics and the term "riba" (left untranslated, with "usury" in English).
