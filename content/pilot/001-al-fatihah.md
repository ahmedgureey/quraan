# Pilot research — Surah 1 Al-Fātiḥah (الفاتحة)

> **Status: AI-assisted DRAFT research. Not source-checked by a person, not reviewed by a scholar, not approved.** Prepared in Phase 9 (2026-12-02). App file: `assets/data/surahs/001.json` (status `draft`, `aiAssisted: true`).

## 1. Sources consulted

Same four digital copies as for Surah 103 (see `103-al-asr.md` §1), for verses 1:1–7, accessed 2026-12-02. Al-Saʿdi, al-Muyassar and al-Mukhtasar were read in full. Ibn Kathir (about 130 KB) was searched and read at the passages used: the names of the Surah; 1:2 on praise; 1:4; 1:5 on restriction and disavowal of shirk; 1:7 on the two groups. No edition or page numbers are known.

**Verse numbering:** Ḥafṣ/Kufan count, 7 verses, the basmalah being verse 1 (matches the app index and al-Muyassar/al-Mukhtasar, which comment on the basmalah as 1:1).

## 2. Findings by verse (paraphrased)

| Verse | Findings |
|-------|----------|
| 1 | al-Muyassar and al-Mukhtasar: beginning the recitation in Allah's name, seeking His help. "Allah" = the One truly worshipped; ar-Raḥmān and ar-Raḥīm = vast mercy and mercy that reaches the believers. al-Muyassar: the two names affirm the attribute of mercy *as befits His majesty*. al-Saʿdi: belief in Allah's names and attributes, and in what they imply, is a principle agreed upon by the salaf |
| 2 | Praise of Allah for His perfect attributes and favours (all four). al-Muyassar: *implies a command* to His servants to praise Him. Ibn Kathir reports the same from Ibn Jarīr. al-Saʿdi: general and special lordship (rabb) |
| 3 | The two names of mercy again (praise after praise, al-Mukhtasar) |
| 4 | Allah alone is Master of the Day of Recompense, the day of judgement by deeds (all four). al-Muyassar: reciting this in every rak'ah reminds of the Last Day and **urges preparing with righteous deeds and refraining from sins** |
| 5 | Worship and seeking help are for Allah alone. al-Saʿdi and Ibn Kathir: fronting the object gives restriction. al-Saʿdi defines worship (all that Allah loves, words and deeds, inward and outward) and its two conditions (for Allah's sake, according to the Messenger's way), and seeking help (relying on Allah to bring benefit and avert harm). al-Muyassar: **no act of worship (supplication, calling for rescue, sacrifice, circumambulation) may be directed to other than Allah**. al-Mukhtasar: "we do not associate others with You". Ibn Kathir (from some of the salaf): the first half disavows shirk, the second disavows one's own power and strength |
| 6 | A supplication: guide us, show us, help us, keep us firm on the straight path = Islam (all three). al-Saʿdi: guidance *to* the path and *within* it. It is obligatory to make this supplication in every rak'ah because one needs it |
| 7 | The path of those favoured (prophets, the truthful, martyrs, the righteous), not of those who earned anger (knew the truth and did not act on it) nor of those astray (left the truth through ignorance; al-Mukhtasar: through negligence in seeking it). **All four sources name historical examples of each group** (al-Saʿdi, al-Muyassar and al-Mukhtasar say "such as" or "and those like them"). Ibn Kathir: the first lost action, the second lost knowledge |

## 3. Supplication vs belief vs command (Phase 9 focus)

| Verse | Form | Treated as |
|-------|------|-----------|
| 2–4 | Statements of praise and belief about Allah | Derived guidance (praise, belief, remembering the Day) |
| 5 | The servant's declaration | Derived guidance and a derived warning (not addressed to people as a command) |
| 6–7 | Imperative in form, but a **supplication** to Allah | Derived guidance (asking for guidance) and derived warnings (the two paths to avoid) |

**Result: Al-Fātiḥah has no `explicit_command` and no `explicit_prohibition`.** This follows the requirement not to treat supplication as a direct command.

## 4. Teachings drafted

| ID | Classification | Verses | Sources |
|----|----------------|--------|---------|
| 001-c01 Belief in Allah's names and attributes | derived_guidance (belief) | 1–3 | saadi, muyassar, mukhtasar |
| 001-c02 Praising Allah | derived_guidance | 2 | muyassar, ibn-kathir, saadi, mukhtasar |
| 001-c03 Remembering the Day of Recompense and preparing for it | derived_guidance | 4 | muyassar, saadi, ibn-kathir, mukhtasar |
| 001-c04 Worshipping Allah alone | derived_guidance | 5 | saadi, muyassar, mukhtasar, ibn-kathir |
| 001-c05 Seeking help from Allah alone | derived_guidance | 5 | saadi, mukhtasar, muyassar, ibn-kathir |
| 001-c06 Asking Allah for guidance to the straight path | derived_guidance | 6–7 | saadi, muyassar, mukhtasar |
| 001-p01 Warning against directing worship to other than Allah | derived_warning | 5 | muyassar, mukhtasar, ibn-kathir |
| 001-p02 Warning against abandoning the truth after knowing it | derived_warning, `context_sensitive` | 7 | all four |
| 001-p03 Warning against straying from the truth through ignorance | derived_warning, `context_sensitive` | 7 | all four |

Every item has at least three sources.

## 5. Decisions and open points

- **Historical examples in 1:7:** the draft describes the two groups by their traits (knowledge without action; action without knowledge, or neglect of seeking the truth), as all sources explain. It does not name the examples the sources give. Both items are flagged `context_sensitive` so the scholar decides how to present them (CONTENT_GUIDELINES §9).
- **Ruling not stated:** al-Saʿdi's statement that this supplication is obligatory in every rak'ah is a fiqh point. The draft says only that the servant needs it in every rak'ah.
- **Possible overlap:** 001-c04 and 001-p01 (worship alone / no worship to others) and 001-c04 and 001-c05 (worship / seeking help). Kept separate because the sources treat them separately. The scholar may merge them.
- **Not included:** the many names of the Surah and hadiths on its virtues (Ibn Kathir). Left for the scholar.

## 6. Questions for the scholar

1. Is the absence of any explicit command correct, given that verse 6 is imperative in form?
2. Wording of 001-p02 and 001-p03: mention the sources' examples or not?
3. Merge 001-c04 with 001-c05, or 001-c04 with 001-p01?
4. Add the ruling about reciting it in every rak'ah (would need `legal_ruling` and two sources)?
5. Theological wording of 001-c01 ("as befits His majesty").
