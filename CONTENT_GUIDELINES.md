# CONTENT_GUIDELINES — Hanuunka Quraanka

Status: **Phase 8 methodology, draft for owner and scholar approval** (lessons from the Phase 11 audit in §15). These rules govern every piece of religious content in the app. All 114 Surahs now hold AI-assisted drafts written under them (Phases 9–10), audited by AI in Phase 11; none is reviewed by a scholar.

Related documents: TAFSIR_SOURCES.md (approved sources), SURAH_CONTENT_TEMPLATE.md/.json (file format), CONTENT_VERIFICATION_WORKFLOW.md (who approves what), CONTENT_REVIEW_CHECKLIST.md (what reviewers tick), ISLAMIC_TERMINOLOGY_GLOSSARY.md (fixed terms), DATA_MODEL.md (schema).

---

## 1. Purpose and scope

For each of the 114 Surahs, the app presents:

1. an **overview** (2–4 short sentences),
2. up to **10 commands and guidance**,
3. up to **10 prohibitions and warnings**,

in Somali, Arabic and English, each item linked to verse **numbers** and to at least one approved Tafsir reference.

The app is a **study aid that summarises what recognised Tafsir works say**. It is not a fatwa service, it does not replace a scholar, and it does not offer new interpretations.

## 2. Non-negotiable principles

1. **Source-bound.** Every statement must be traceable to the cited verse numbers *and* to what an approved Tafsir (TAFSIR_SOURCES.md) says about them. If no approved source supports it, it is not written.
2. **No verse text.** Never include Quranic verse text, in Arabic or in translation, and no close paraphrase that reads as a translation of a verse. Use verse numbers only.
3. **No quotations from Tafsir works.** Summarise in our own words. Short technical terms are allowed. Sentences copied from a book are not.
4. **No fabrication.** Never invent teachings, verse numbers, volume or page numbers, editions, links, reviewer IDs, review dates or approvals.
5. **Human approval only.** Only a qualified human scholar can approve content (`verified`). AI and automated checks never do.
6. **Mainstream and cautious.** Present the position the approved sources share. Where they differ, follow §9.
7. **Respectful, neutral tone.** No polemics, no criticism of groups or individuals, and no political commentary.

## 3. What a Surah file contains

See SURAH_CONTENT_TEMPLATE.md for the field-by-field format. In short:

- **Overview:** the Surah's main themes, as the cited Tafsir describes them. No virtues (faḍāʾil) or reports unless an approved source states them and the scholar approves. No revelation stories (asbāb al-nuzūl) unless an approved source records them and the scholar approves.
- **Commands and guidance:** things the Surah tells people to do, believe or value.
- **Prohibitions and warnings:** things the Surah tells people to avoid, or warns against.

## 4. Selecting teachings

### 4.1 Selection criteria (in priority order)

1. **Explicitly stated** in the Surah's own wording (commands or prohibitions in the text).
2. **Central to the Surah's theme**, as identified by the approved Tafsir.
3. **Practically relevant** to a general Muslim reader's belief, worship, conduct or character.
4. **Supported by more than one approved source**, where possible.
5. **Not duplicated**: two items must not say the same thing in different words.

### 4.2 Limits

- **Maximum 10** items per section (validator: `TOO_MANY_ITEMS`).
- **No minimum.** Never pad a short Surah to reach a number. If a Surah has two clear commands, list two.
- **Reviewed-empty sections.** If the Tafsir review finds no teaching of a kind in a Surah, the scholar records that section in `emptySections` (for example `["prohibitions"]`). Users then see "No teachings of this type were identified for this Surah." An empty section **not** listed in `emptySections` is treated as unfinished, and users see "In preparation". The validator rejects an undeclared empty section in verified content (`EMPTY_SECTION_UNDECLARED`).
- **Long Surahs.** When a Surah has more than 10 candidate items, select by §4.1. The scholar decides the final selection. Record significant omissions in the item's `verification.notes` or in the review history notes.
  - **Survey the whole Surah first** (at least one concise tafsir, verse by verse) and list every candidate before choosing. Never select by order of appearance.
  - Cover the Surah's main themes. When a theme cannot be summarised fairly in 1–3 sentences (for example rules of fighting), leave it out and record why.
  - The overview must say that the selected teachings are **not a complete list** of everything in the Surah.
  - Research notes live in `content/pilot/` (later `content/research/`), outside `assets/`. They are never bundled with the app.

### 4.3 Order

Order items by the first verse they rest on (ascending). The scholar may override this when another order is clearly more useful, and should note why.

## 5. Classification

Every item has exactly one `type`:

| `type` | Section | Use when |
|--------|---------|----------|
| `explicit_command` | commands | The cited verses' own wording commands it (for example an imperative or a direct instruction). |
| `derived_guidance` | commands | The approved Tafsir draws this guidance from the verses, but the wording does not state it as a command. |
| `explicit_prohibition` | prohibitions | The cited verses' own wording prohibits it. |
| `derived_warning` | prohibitions | The approved Tafsir draws this warning from the verses (for example from a description of a punished people), but the wording does not state a prohibition. |

**Decision test.** Ask: "Could a reader point at the cited verse numbers and see the command or prohibition in the wording itself?"
- Yes → `explicit_*`.
- Only through the Tafsir's explanation → `derived_*`.
- **When in doubt, choose `derived_*`.** An inferred lesson must never be labelled explicit. Wrong placement (a command type in the prohibitions list) is rejected by the validator (`INVALID_CLASSIFICATION`).

A *derived* item must have a Tafsir reference that actually draws that lesson. The verse alone is not enough.

**Rules added after the Phase 9 pilot:**

1. **Supplications are not commands.** An imperative addressed *to Allah* (for example a request for guidance) is a supplication. Lessons from it are `derived_guidance` or `derived_warning`, never `explicit_*`. Example: Al-Fātiḥah 1:6.
2. **Declarations and statements of belief are not commands.** A servant's declaration (1:5) or a description of Allah (112:2) gives derived guidance at most.
3. **Negating statements of belief are derived warnings.** "He has no child", "none is equal to Him" (112:3–4) are not explicit prohibitions, even though they reject false beliefs.
4. **Check the addressee.** Cite the verse that addresses the believers or all people. A command addressed to a past nation (for example the Children of Israel, 2:43) is cited only when an approved source applies it to believers, or when a parallel verse addresses believers (2:110).
5. **Commands to the Messenger.** When the imperative is addressed to the Messenger ﷺ ("Say…"), say so in the explanation. Whether it applies to every believer is a question for the scholar.
6. **Record the reason.** Each item's `verification.notes` states why the classification was chosen, starting with "AI research note (unreviewed):" when drafted with AI help.

## 6. Writing style

### 6.1 Length

| Field | Length |
|-------|--------|
| Overview | 2–4 sentences (one short paragraph; at most two) |
| Item title | 3–10 words, a short statement, not a question |
| Item explanation | 1–3 sentences |

### 6.2 Style (all languages)

- Plain, modern language for a general adult reader. Short sentences.
- State what the source says, in the form "The Surah commands/warns…" or a direct statement. Avoid "Allah says: …" followed by a paraphrase that reads like a verse translation.
- Sentence case for titles. No exclamation marks, no rhetorical questions.
- Use the fixed terms in ISLAMIC_TERMINOLOGY_GLOSSARY.md. Do not invent new renderings of religious terms.
- Use honorifics consistently. In Somali and Arabic, follow the glossary convention. English uses "Allah" and "the Prophet ﷺ" or "the Prophet (peace be upon him)", whichever the owner approves (to be decided before the pilot).
- No numbers of reward or punishment, conditions or rulings unless the approved source states them.

### 6.3 Somali

- Standard written Somali (Af-Soomaali), official Latin orthography; long vowels doubled; `c` for ع and `x` for ح, as in the Surah-name convention (SURAH_INDEX_REPORT.md §3).
- Prefer established Somali religious vocabulary used in mosques and Islamic education. Arabic loanwords follow the glossary spelling.
- Do not translate from the English version. Write from the Arabic master and the Tafsir, then compare with English.

### 6.4 Arabic

- Modern Standard Arabic, clear and simple, in the style of a short Tafsir summary.
- Light vowel marks only where needed for clarity. Heavily vowelled passages trigger the validator's verse-text warning (`POSSIBLE_VERSE_TEXT`) and must be checked by a person.

### 6.5 English

- Plain international English. Transliterate Arabic terms per the glossary and explain them on first use in an item.

## 7. Teaching nature (optional `nature` field)

Classification (§5) says *where the teaching comes from* (wording vs Tafsir). `nature` says *what kind of instruction it is*, **only when the approved sources make it clear**:

| `nature` | Section | Meaning |
|----------|---------|---------|
| `obligation` | commands | The sources treat it as obligatory |
| `recommendation` | commands | The sources treat it as recommended |
| `belief` | commands | A matter of belief (ʿaqīdah) |
| `prohibition` | prohibitions | The sources treat it as forbidden |
| `disliked` | prohibitions | The sources treat it as disliked (makrūh) |
| `warning` | prohibitions | A general warning, not a specific ruling |
| `moral_lesson` | either | A lesson of character or reflection |

- Leave `nature` as `null` when the sources do not settle it. **Never guess a legal ruling.**
- An explicit command is not automatically an obligation. Imperatives can express recommendation or permission, so the ruling comes from the sources, not the grammar.
- The validator rejects a `nature` that belongs to the other section (`INVALID_NATURE`).
- `nature` is not shown to users in the current version. It supports review and future features.

## 8. Verse references

- `verses` holds verse-number ranges within the same Surah (`{"from": 4, "to": 6}`), validated against the ayah counts from Tanzil and Quran.com (`INVALID_VERSE_REF`).
- Numbering follows the Ḥafṣ ʿan ʿĀṣim (Kufan) count used by the Madinah Muṣḥaf (`numberingStandard: "hafs"`).
- Cite the **narrowest** range that supports the item. Cite several ranges if the point rests on separate verses.
- The verse numbers must be checked by the source checker against the Muṣḥaf and against the Tafsir passage. Never fill them in from memory.

## 9. Sensitive, disputed and legal matters

Mark an item with `verification.flags` when it needs extra scrutiny:

| Flag | When | Extra requirement |
|------|------|-------------------|
| `disputed` | Approved sources (or major schools) differ on the meaning or the ruling | References from **at least two different approved sources**, a neutral wording that does not take sides beyond what the sources agree on, and the scholar's explicit approval |
| `legal_ruling` | The item states or implies a fiqh ruling (obligation, prohibition, conditions) | References from **at least two different approved sources** and scholar approval. Wording must not go beyond what the sources say |
| `context_sensitive` | The point concerns warfare, punishments, relations with other faiths, gender roles, or specific historical events, where a summary without context could mislead | The explanation must give the context the Tafsir gives. Scholar approval |

- The validator enforces the two-source rule for `disputed` and `legal_ruling` (`CROSS_CHECK_REQUIRED`: a warning in drafts, an error in verified or production content).
- If a point cannot be summarised fairly in 1–3 sentences, **leave it out** and note this in the review history. Omitting is always acceptable. Misleading is not.
- Do not present one school's position as the only one when the approved sources record a difference.

## 10. Tafsir referencing

- Every item needs **at least one** reference before it can be verified. Derived items need a reference that draws that specific lesson.
- Use **only** the approved source IDs: `saadi`, `ibn-kathir`, `muyassar`, `mukhtasar` (TAFSIR_SOURCES.md). The `sample` pseudo-source is for placeholder data only and is rejected in verified and production content.
- `location` (volume, page, section) and `digitalReference` are filled in **only by the person who looked at that edition**, never estimated. Leave them `null` if unknown.
- Every real reference must be **traceable**: a printed `location`, or a `digitalReference` in the form `<work> (<language>), <provider>: <URL> (verse S:A; accessed YYYY-MM-DD)`. The validator reports `UNTRACEABLE_REFERENCE` otherwise. A digital copy never justifies a page number.
- `edition` is set only when a different edition from the one registered in `metadata.json` was used.
- Each reference has its own `status`. A verified item needs verified references (`UNVERIFIED_REFERENCE`).
- Recommended: cross-check every item against at least two sources, even when not flagged.

## 11. Translation rules

- **Arabic is the master text** for meaning. Somali and English must say the same thing: no additions, no omissions, no softening or hardening.
- Each language has its own review status in `verification.translations` and its own entries in the review history (`language` field). See CONTENT_VERIFICATION_WORKFLOW.md §8.
- If a translation is not ready, leave it `null`. The app shows "translation unavailable" and **never** falls back to another language for religious text.
- Translators use the glossary terms. A term missing from the glossary is added to the glossary (with review) before it is used.

## 12. AI assistance policy

AI tools may be used for: formatting JSON, checking structure, suggesting wording **for a human author to rewrite**, and comparing translations for omissions. Under these conditions:

1. Any file with AI-produced religious text sets `"aiAssisted": true`. It is permanent, for audit.
2. AI output starts as `draft` and stays unverified until a source checker and a scholar have completed the workflow.
3. AI must never: choose final teachings, assign classifications or rulings without human confirmation, produce or "recall" verse numbers, page numbers, editions or links, write review history entries, or set any status beyond `draft`.
4. Every AI-suggested claim is checked against the actual Tafsir text by a person. Treat AI wording as unverified, even when it looks correct.

## 13. Never write

- Quranic verse text or verse-by-verse translations.
- Hadith text, unless the owner approves a separate policy (none exists now).
- Personal opinions, new interpretations, or "modern lessons" not found in the approved sources.
- Rulings beyond what the sources state.
- Sectarian, political or polemical statements.
- Claims about the virtues of reciting a Surah unless an approved source states them and the scholar approves.
- Placeholder markers (`PLACEHOLDER`, `KU-MEEL-GAAR`, `مؤقت`, `TODO`, `TBD`, `lorem`) in real content. They are rejected in verified and production content (`PLACEHOLDER_TEXT`).

## 14. Changing approved content

Any change to approved text, verses, references, classification, nature, flags, item list or empty sections:

1. increments `contentVersion`,
2. sets the status back to `draft` or `under_review`, and clears `reviewedBy`, `reviewedAt`, `approvedContentVersion` and `approvedContentHash` (the history keeps the old approval),
3. goes through the review again.

The validator detects edits that skipped this (`APPROVAL_INVALIDATED`, `APPROVAL_OUTDATED`, `STALE_APPROVAL`). See CONTENT_VERIFICATION_WORKFLOW.md §9.

## 15. Lessons from the Phase 11 audit (2026-12-18)

The AI-assisted audit of all 114 drafts (CONTENT_VERIFICATION_REPORT.md) found recurring problems. Authors and reviewers check these specifically:

1. **Verse wording in the text.** Many Arabic explanations repeated Quranic wording, sometimes a whole clause, and some English and Somali texts translated the verse word for word. This breaks rule §13 and the app's no-verse-text rule. Explain the meaning in the Tafsir's own words. Check with `dart run tool/research/verse_overlap.dart 4` (a heuristic: it finds 4+ shared consecutive words, not every echo).
2. **Overview statements without a reference.** Overviews often named themes, stories or the place of revelation that no cited entry covered. Every statement in an overview needs a cited entry that states it.
3. **Lost qualifications.** Exceptions and conditions the sources give (an exception in the same verse, the addressee, the occasion, "only during the prayer") were sometimes dropped. Keep them, or say in the notes that they were left out on purpose.
4. **Wrong attribution.** A view of one source was sometimes credited to another, or two different readings were merged into one statement. Attribute each view to the source that states it.
5. **`nature` without a basis.** `obligation` or `recommendation` was set where no cited source gave a ruling. Leave `nature` `null` unless a source settles it (§7).
6. **Commands to the Messenger ﷺ.** Classification was inconsistent ("Say" items were explicit in some Surahs and derived in others). Until the scholar decides, the explanation must say who is addressed, and the item carries a question for the scholar.
7. **No drafting notes in user-facing text.** Sentences such as "the narrative is not turned into a command" are notes for reviewers. They belong in `verification.notes` or the research document, never in `overview.text` or an explanation.
