# SCHOLAR_REVIEW_PACKAGE — handoff for qualified religious reviewers

Prepared 2026-12-18 at the end of Phase 11. For: the Qur'an Tafsir scholar and the source checker(s) the owner appoints (blocker B-01). **Nothing in this package has been reviewed by a person.**

## 1. What you are reviewing

- **Content:** 114 Surah files in `assets/data/surahs/NNN.json`, each with an overview (114), up to 10 commands and guidance points (484 in total) and up to 10 prohibitions and warnings (388 in total). Every Surah is `draft`, `aiAssisted: true`, `contentVersion` 1 or 2.
- **Arabic** is the master text. Somali and English are provisional and go to language review later (Phase 12). Review the Arabic for meaning, and the English if you read it.
- **Who wrote it:** the drafts were written with AI help from the four approved works: al-Saʿdi, Ibn Kathir, al-Muyassar and al-Mukhtasar (TAFSIR_SOURCES.md). The content rules are in CONTENT_GUIDELINES.md. Read §5 (explicit vs derived), §9 (flags), §13 and §15.
- **Phase 11 audit:** an AI compared every claim with the digital text of the entries it cites, recorded what it found, and corrected clear errors. Treat its "verified" as "the AI found supporting text": a pointer for you to check, not a check done for you.

## 2. Contents of the package

| What | Where |
|------|-------|
| Per Surah: every claim with its original wording, each reference (source, verses, the digital location read, the AI's result and evidence note), classification, context and repetition notes, the correction made (before → after), questions, source differences and omissions | `reports/audit/NNN.md` (114 files; data in `content/audit/claims/NNN.json`) |
| Current content (all languages, verses, references, flags, notes) | `assets/data/surahs/NNN.json` |
| One-line status per Surah | CONTENT_VERIFICATION_MATRIX.md |
| One row per claim | CONTENT_CLAIM_AUDIT.md |
| Every correction with the original text | CONTENT_CORRECTIONS_LOG.md (pre-audit files also in git commit `c8c277e`) |
| All open questions, all recorded source differences, removals | reports/audit/OPEN_QUESTIONS.md |
| Research notes written while drafting (sources read, data quirks, earlier questions) | `content/research/NNN-*.md`, `content/pilot/*.md` (as drafted; later corrections are in the audit) |
| Audit summary, method and limits | CONTENT_VERIFICATION_REPORT.md |

The JSON files are not convenient to read. If the owner wants, a printable sheet per Surah (current Arabic and English text next to the references) can be generated from them; it is not part of this phase.

## 3. Decisions needed first (they affect many items)

1. **Commands addressed to the Prophet ﷺ** ("Say…", and singular imperatives such as 30:30 and 33:1):
   - Pilot 112-c01 and 113-c01 and 114-c01 are `explicit_command`.
   - Most similar items elsewhere are `derived_guidance`.
   - One rule is needed (CONTENT_GUIDELINES §5 rule 5).
   - 16 items carry a classification question (CONTENT_VERIFICATION_REPORT.md §4.6).
2. **Legal rulings:**
   - 55 items are flagged `legal_ruling` and 12 `disputed`.
   - Decide for each whether the item states a ruling, which view (if any) the app should state, or whether to leave the point out (CONTENT_GUIDELINES §9: omitting is acceptable, misleading is not).
   - Main cases: 2:282 writing debts; 4:3 and 4:19; 6:121 tasmiyah; 8:15–16; Surah 24 (penalties, permission, guardianship, 24:31); 33:59; 58:2–4 and 65:1 (zihar, divorce); 62:9; Surah 73 (night prayer).
3. **Context-sensitive items (58):**
   - These concern warfare, relations with other faiths, family law and historical events.
   - Check that each explanation carries the context the Tafsir gives. Examples: 9:4 and 9:23, 45:14 (Ibn Kathir's abrogation note), 60:1 and 60:8, 109:6, and Surah 110 (the end of the Prophet's ﷺ mission).
4. **Empty sections (7):**
   - The empty sections are: 094 prohibitions, 097 prohibitions, 104 commands, 106 prohibitions, 109 prohibitions, 110 prohibitions, 111 commands.
   - If you agree nothing applies, declare the section in `emptySections`; otherwise propose items from the sources.
5. **Place of revelation:**
   - The Makkan/Madinan labels come from the Tanzil and Quran.com metadata, not from the Tafsir.
   - Auditors questioned 076 (al-Insan) and 083 (al-Mutaffifin) and could not check the label in the Tafsir.
6. **Selection and repetition:**
   - 164 claims overlap other items in the same Surah. Nothing was merged.
   - Decide whether each list is the right selection of the Surah's most important teachings.
7. **Corrections the AI could not make:**
   - **009 overview:** a sentence about rulings tied to circumstances has no source saying so.
   - **062-p02:** the title generalises beyond the People of the Book.
   - **076 overview:** the Madinan label.
8. **Verse wording:**
   - An automatic scan removed every run of 4+ words of Quranic wording.
   - Shorter echoes, and English or Somali that still read as a verse translation, need your eye.
   - The app must not show verse text.

## 4. How to review one Surah

1. Open `reports/audit/NNN.md` and the selected edition of each Tafsir work (the editions are not yet chosen, B-03; record the edition you use).
2. For each claim:
   - **Source check:** read the cited passage in the book and confirm that it supports the claim. Record the volume and page in `references[].location` only from the book you are holding. Do not rely on the AI evidence note.
   - **Classification:** explicit only if the verse's own wording commands or prohibits it, addressed to the believers or to all people.
   - **Context and qualifications:** check that both are present.
   - **Flags:** confirm them, and check that flagged items cite two different sources.
   - **Wording:** confirm there is no verse text and no ruling beyond the sources.
3. Answer the questions listed for that Surah (reports/audit/OPEN_QUESTIONS.md).
4. Record your review in the Surah file's `verification.history` under your pseudonymous reviewer ID (`R-NN`, assigned by the owner; the register stays outside the repository):
   - when you start: an entry setting `under_review`;
   - when the Surah needs changes: an entry setting `revision_required`, with `corrections` listed;
   - when you approve: an entry setting `verified` (CONTENT_VERIFICATION_WORKFLOW.md §5–§7).
   - Only you set these statuses; the AI and the developers never do.
5. Any edit after approval raises `contentVersion` and clears the approval (the validator enforces this).
6. Use CONTENT_REVIEW_CHECKLIST.md sections B (source check) and C (scholar review).

## 5. What has not been done

- No human has reviewed anything.
- No printed edition has been consulted, so no page numbers exist.
- Ibn Kathir was read for only 60 of the 986 claims.
- Translations (Somali and English) have not been reviewed.
- The open questions from the pilot (Surahs 1, 2, 103 and 112) and from all Phase 10 batches remain open.
- Auditor strictness varied between Surah groups (CONTENT_VERIFICATION_REPORT.md §2).
- Approval must not be inferred from the AI audit results.
