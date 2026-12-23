# Surah Education Content Report (Phase 26)

Date: 2026-12-23. **Status: AI-assisted draft. No qualified person has reviewed this content.**

## What was added

One file per Surah in `assets/data/education/001.json` to `114.json` (1.08 MB in all). The existing Surah files were not changed.

| Section | Amount | Notes |
|---------|--------|-------|
| Introduction | 114 | General subject, main purpose, central message: one short sentence each |
| Key themes | 332 | About three per Surah, each with its verse numbers |
| Lessons learned | 228 | Two per Surah: 67 marked explicit, 161 marked inferred |
| Revelation context | 96 reports in 83 Surahs | 31 Surahs say that no verified specific context is available |
| Related Surahs | 114 | One per Surah, with the reason for the link |
| Source references | 1,304 | Every statement above has at least one, with the topic of the supporting passage |

All text exists in Somali, Arabic and English.

## In the app

On a Surah's page, Introduction and Key themes come after the overview. Lessons, Revelation context and Related Surahs come after the prohibitions. Each lesson carries its explicit or derived label, each report its grade, and every statement its sources. A related Surah opens with a button.

- The "not approved" notice was removed at the owner's request (2026-12-23). The approval gate is unchanged: a release build does not show unreviewed text.
- Release builds hide this content: it passes through the same approval gates as the rest.
- If an education file is missing or damaged, the Surah still opens without these sections.
- Search and sharing do not use this content.
- No verse text is shown, only verse numbers.

## How it is built and checked

The text is written by hand in `content/education/*.txt`. `tool/research/education_builder.dart` turns it into JSON. It refuses a reference whose passage is not in the Tafsir copy, and Arabic text that repeats four or more words of verse wording quoted in al-Sa'di or Ibn Kathir. It also refuses to overwrite a file that has a review record. `scripts/validate_content.dart` checks all 114 files.

## Limits

- "Two lessons" and "one related Surah" are an editorial choice, not a scholarly ranking.
- The verse-wording check cannot see verses that those two works do not quote.
- The Somali and Arabic need native readers.
