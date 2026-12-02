# Pilot research — Surah 103 Al-ʿAṣr (العصر)

> **Status: AI-assisted DRAFT research. Not source-checked by a person, not reviewed by a scholar, not approved.** Prepared in Phase 9 (2026-12-02). App file: `assets/data/surahs/103.json` (status `draft`, `aiAssisted: true`). These notes are not bundled with the app.

## 1. Sources consulted

| Source ID | Work | Digital copy used | Accessed | Edition known? |
|-----------|------|-------------------|----------|----------------|
| `saadi` | Tafsir al-Saʿdi (Arabic) | Quran.com, `https://quran.com/103:N/tafsirs/ar-tafseer-al-saddi` (API resource 91) | 2026-12-02 | No. Quran.com does not state the printed edition |
| `ibn-kathir` | Tafsir Ibn Kathir (Arabic) | Quran.com, `…/tafsirs/ar-tafsir-ibn-kathir` (resource 14) | 2026-12-02 | No |
| `muyassar` | Al-Tafsir al-Muyassar (Arabic) | Quran.com, `…/tafsirs/ar-tafsir-muyassar` (resource 16) | 2026-12-02 | No |
| `mukhtasar` | Al-Mukhtasar fi Tafsir al-Quran (Arabic) | QuranEnc, `https://quranenc.com/ar/browse/arabic_mokhtasar/103` (API key `arabic_mokhtasar`) | 2026-12-02 | No. The QuranEnc API states no version |

The full Arabic text of all four works for verses 103:1–3 was downloaded and read. The URL pattern for each provider was confirmed by opening sample pages for Surah 112 (see 112 notes); the Surah 103 pages themselves were not opened one by one. No volume or page numbers are recorded, because no printed edition was used.

## 2. Findings by verse (paraphrased, not quoted)

| Verse | al-Saʿdi | Ibn Kathir | al-Muyassar | al-Mukhtasar |
|-------|----------|------------|-------------|--------------|
| 1 | Allah swears by al-ʿAṣr = night and day, the setting of people's deeds | Time in which human actions (good and bad) occur; reports Zayd ibn Aslam's view (via Mālik) that it is the late afternoon, and says the first view is the well-known one. Also reports al-Shāfiʿī's remark on the Surah's comprehensiveness and an incident about the Surah (not used) | Allah swears by time (الدهر) | Allah swears by the time of ʿAṣr |
| 2 | Every human is in loss; loss has degrees, from total (losing this world and the Hereafter) to partial | Humankind is in loss and ruin | Humankind is in ruin and decline | Humankind is in decline and ruin |
| 3 | Exception: four qualities. (1) Faith in what Allah commanded belief in, which needs knowledge; (2) righteous deeds, all good outward and inward, rights of Allah and of people, obligatory and recommended; (3) urging one another to the truth (= faith and righteous deeds); (4) urging one another to patience in obedience, away from disobedience, and upon painful decrees. The first two perfect oneself, the last two perfect others | Exception: those who believe with their hearts, do good with their limbs, and urge one another to the truth (= doing acts of obedience, leaving the forbidden) | Exception: those who believe in Allah, do righteous deeds, and urge one another to hold to the truth, act in obedience, and be patient in that | Exception: those who believe in Allah and His messengers, do righteous deeds, and urge one another to the truth and to patience upon it; they are saved in this life and the Hereafter |

**Interpretation differences:** the meaning of *al-ʿAṣr* (time and age; night and day; the time of ʿAṣr prayer or late afternoon). The overview presents both main views rather than choosing one.

**Additional point found:** al-Muyassar (verses 1–2) adds that a person may swear only by Allah, and that swearing by other than Allah is shirk. None of the other three sources makes this point at this Surah. **Not included:** it is a legal ruling tangential to the Surah's theme and has a single source here. Scholar to decide (§5).

## 3. Teachings drafted

| ID | Classification | Verses | Sources | Why this classification |
|----|----------------|--------|---------|------------------------|
| 103-c01 Faith built on knowledge | `derived_guidance` (nature: belief) | 3 | saadi, mukhtasar, muyassar | Verse 3 *describes* those exempt from loss; there is no imperative. "Built on knowledge" is al-Saʿdi's explanation |
| 103-c02 Righteous deeds | `derived_guidance` | 3 | saadi, ibn-kathir, mukhtasar | Descriptive quality, no command in the wording |
| 103-c03 Urging one another to the truth | `derived_guidance` | 3 | saadi, ibn-kathir, muyassar | Same; meaning of "truth" from al-Saʿdi and Ibn Kathir (both reflected) |
| 103-c04 Urging one another to patience | `derived_guidance` | 3 | saadi, mukhtasar, muyassar | Same; three kinds of patience from al-Saʿdi |
| 103-p01 Loss for those who lack these qualities | `derived_warning` | 2–3 | saadi, mukhtasar, ibn-kathir | Verse 2 states a fact; it is not a prohibition. Degrees of loss from al-Saʿdi |

**No explicit commands and no explicit prohibitions:** the Surah has none in its wording. Four qualities are listed as four items because al-Saʿdi explicitly enumerates *four* distinct qualities. The scholar may prefer two items (perfecting oneself / perfecting others), as al-Saʿdi groups them.

**Proportionality:** 5 items for a 3-verse Surah. Nothing was added beyond what verse 3 lists and the single warning in verse 2.

## 4. Claim check (summary)

- Overview: every sentence maps to a row in §2 (oath and its two meanings; loss; the four qualities; perfecting oneself and others, from al-Saʿdi).
- No verse text is included. Arabic drafts paraphrase the commentary. The terms التواصي بالحق and التواصي بالصبر are used as names of the qualities.
- No virtues or incidents are included (Ibn Kathir's reports are left for the scholar).

## 5. Questions for the scholar

1. Four items (as al-Saʿdi enumerates) or two grouped items?
2. Include al-Muyassar's ruling on swearing only by Allah (single source here, `legal_ruling`)?
3. Mention al-Shāfiʿī's remark on the Surah's comprehensiveness (reported by Ibn Kathir) in the overview?
4. Is `nature: belief` correct for 103-c01?
