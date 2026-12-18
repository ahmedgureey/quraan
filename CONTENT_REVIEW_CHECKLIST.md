# CONTENT_REVIEW_CHECKLIST — Hanuunka Quraanka

Use one copy per Surah and per content version. Tick every box or write the reason in the history entry's `notes`. Any unticked box in sections B–E means `revision_required` with the corrections listed. Rules referenced: CONTENT_GUIDELINES.md (CG), CONTENT_VERIFICATION_WORKFLOW.md (WF), TAFSIR_SOURCES.md (TS).

Surah: `NNN` · contentVersion: `__` · Reviewer ID: `R-__` · Role: `________` · Date: `YYYY-MM-DD`

---

## A. Author self-check (before handing over)

- [ ] `id`, `number`, `names`, `revelation`, `ayahCount` unchanged from the generated file
- [ ] `contentVersion` incremented if any earlier review exists (WF §6)
- [ ] Overview is 2–4 sentences and states only what the cited source says (CG §3, §6)
- [ ] At most 10 items per section, and no padding (CG §4)
- [ ] Empty sections are either still being worked on (status `draft`) or proposed for `emptySections` with a note (CG §4.2)
- [ ] Every item has verse numbers and at least one approved-source reference (CG §8, §10)
- [ ] No verse text, no Tafsir quotations, no placeholder markers left in real text (CG §2, §13)
- [ ] `aiAssisted: true` if any AI-produced text was used (CG §12)
- [ ] `dart run scripts/validate_content.dart` shows no errors for this file
- [ ] History entry added (`role: author`, `status: draft`)

## B. Source check (source checker)

Start from the Phase 11 audit record `reports/audit/NNN.md`: it shows each claim's original wording, the entries an AI read and what it found, and any correction. **Re-check every reference yourself in the selected edition**, including those the AI marked `verified`. An AI result is not a source check.

For **each** reference:
- [ ] The source ID is one of `saadi`, `ibn-kathir`, `muyassar`, `mukhtasar`
- [ ] The passage was found in the **selected edition** (TS §3); `location` filled from the book, or left `null`
- [ ] `digitalReference` (if used) points to an authentic copy of the same edition and was opened by me; the text there supports the item
- [ ] Long Surah: the research note shows the whole Surah was surveyed, and the overview says the list is not exhaustive (CG §4.2)
- [ ] The cited verse numbers match the passage and the Muṣḥaf (Ḥafṣ numbering)
- [ ] The source actually says what the item says: no additions, no stronger or weaker claims

For **each** item:
- [ ] Classification is correct: explicit only if the wording itself commands or prohibits; otherwise derived (CG §5)
- [ ] Not a supplication to Allah, a declaration or a statement of belief presented as an explicit command or prohibition (CG §5, pilot rules 1–3)
- [ ] The cited verse addresses believers or people, not only a past nation (CG §5, rule 4)
- [ ] Conditions and exceptions the sources give are either in the text or listed in the notes as deliberately omitted
- [ ] A derived item cites a source that draws this specific lesson
- [ ] `nature` is `null` unless the sources settle it (CG §7)
- [ ] Flags set where needed: `disputed`, `legal_ruling`, `context_sensitive` (CG §9); flagged items have two different sources
- [ ] Notes record what was checked (the source-verification result)

## C. Scholar review (scholar)

Content:
- [ ] The overview fairly represents the Surah's main themes as the sources describe them
- [ ] The selection is sound: the most important teachings, no duplicates, no significant omission (CG §4.1)
- [ ] Each item is accurate, in mainstream terms, and not misleading without context
- [ ] Classification, `nature` and flags are correct
- [ ] Disputed or legal points: wording stays within what the sources agree on; differences are not hidden (CG §9)
- [ ] Context-sensitive points carry the context the Tafsir gives
- [ ] Nothing in CG §13 ("Never write")
- [ ] `emptySections` declarations are correct: no applicable teachings of that kind (CG §4.2)

Process:
- [ ] A source-check entry exists for this `contentVersion` (WF §7)
- [ ] I am not the author of this version (WF §2)
- [ ] For AI-assisted content: every claim was checked against the sources, not taken from the AI wording

Decision:
- [ ] `revision_required`: corrections listed in the history entry, **or**
- [ ] Approve (after section D is complete): follow WF §4 step 6

## D. Translation review (language reviewer), one per language

Language: `so` / `en` / `ar`
- [ ] Meaning matches the Arabic master exactly: nothing added, removed, softened or strengthened (CG §11)
- [ ] Glossary terms used (ISLAMIC_TERMINOLOGY_GLOSSARY.md); any new term was added to the glossary first
- [ ] Clear, natural, correct spelling and grammar; Somali orthography per CG §6.3
- [ ] Titles 3–10 words, explanations 1–3 sentences
- [ ] No verse text or translation of verses
- [ ] Missing text is `null`, not filled from another language
- [ ] History entry with `language` added; `translations.<lang>` set to match

## E. Final approval record (scholar)

- [ ] `dart run scripts/content_hash.dart assets/data/surahs/NNN.json` run on the final file
- [ ] `approvedContentHash` = printed value; `approvedContentVersion` = `contentVersion`
- [ ] `reviewedBy` = my ID; `reviewedAt` = today; matching `scholar` / `verified` history entry
- [ ] All items, references and translations are `verified`
- [ ] `surah_index.json` status updated
- [ ] `dart run scripts/validate_content.dart --production` reports no errors for this Surah (collection-level errors such as `CONTENT_PENDING` for other Surahs are expected until all 114 are done)

## F. Automated checks (for information — they do not replace A–E)

The validator detects: missing fields; duplicate teaching IDs; invalid classifications; more than 10 items; invalid verse references; missing Tafsir references; invalid states; missing approval information; unreviewed translations; placeholder text in production; inconsistent content versions; changes that invalidate an approval; undeclared empty sections; invalid nature; missing cross-check sources; invalid reviewer IDs and dates; history/status mismatches; missing corrections; identical explanations or same-Surah titles (`DUPLICATE_CONTENT`, warning). Codes: DATA_MODEL.md §7.

Development checks added in Phase 11 (need the git-ignored Tafsir cache): `dart run tool/research/verse_overlap.dart 4` lists Arabic text sharing 4+ consecutive words with Quranic wording; `dart run scripts/content_audit.dart --check` confirms every claim has an audit record and the audit documents are current.
