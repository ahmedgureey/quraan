# TRANSLATION_REVIEW_GUIDELINES — for translators and language reviewers

For the people who will translate, check and approve the Somali, Arabic and English content of Hanuunka Quraanka. Written 2026-12-18 at the end of Phase 12. Read with: MULTILINGUAL_GLOSSARY.md, CONTENT_GUIDELINES.md (§5 classification, §9 flags, §13–§15), CONTENT_VERIFICATION_WORKFLOW.md (§14) and DATA_MODEL.md (§5.3, §7.2).

> **Current state.** All three languages of all 114 Surahs are AI-assisted drafts:
> - The Arabic master text has not been approved by a scholar (B-01).
> - The Somali and English have been compared with the Arabic by AI only.
> - No translation is `language_reviewed`, `meaning_reviewed` or `approved`.
>
> Your review is the first human one.

## 1. Principles

1. **Arabic is the master text.**
   - Somali and English translate the Arabic.
   - Never translate Somali into English or English into Somali.
   - When the Arabic changes, every translation is checked again.
2. **Same meaning, natural language.** A translation must say exactly what the Arabic says:
   - the same teaching, addressee and scope;
   - the same conditions, exceptions and attributions;
   - the same strength.

   It must read as if written in that language, not as a word-for-word copy.
3. **Translation does not change religion.**
   - A translator never adds an explanation, ruling, example or interpretation, and never drops one.
   - If the Arabic seems wrong, unclear or one-sided, raise it with the scholar. Do not fix it in the translation.
4. **Unresolved questions stay unresolved.**
   - Some items carry an open scholar question (reports/audit/OPEN_QUESTIONS.md) or the `disputed` flag; the review records mark them `unresolvedReligious`.
   - Translate them exactly as cautiously as the Arabic. "The Tafsir works differ" must stay "differ"; it must never become "scholars agree" or a plain statement of one view.
5. **No Quranic verse text in any language.**
   - Content paraphrases the teaching, as the Arabic does.
   - An English or Somali sentence that reads like a verse translation must be rewritten.
6. **Terminology from the glossary.**
   - Use MULTILINGUAL_GLOSSARY.md, and choose the term by the Arabic word actually used (رسول / نبي; النار / جهنم; يوم القيامة / يوم الدين).
   - Propose new terms in the glossary first.
7. **Honesty about review.**
   - Record only reviews you actually did, under your own pseudonymous ID.
   - Never mark something reviewed on someone else's behalf, and never because the AI review found no issue.

## 2. What to check (per item: overview, or title + explanation)

| Check | Somali | Arabic | English |
|-------|:-:|:-:|:-:|
| Same meaning as the Arabic (nothing added, nothing missing) | ✓ | — | ✓ |
| Conditions (إن، إذا), exceptions (إلا), limits, context, attribution ("according to al-Saʿdi", "some Tafsir works") kept | ✓ | ✓ | ✓ |
| Strength unchanged: obligation / recommendation / permission; forbidden / disliked / warned against (glossary §5) | ✓ | ✓ | ✓ |
| Classification respected: an *explicit* item is not presented as merely derived; a *derived* lesson is not presented as a direct command of the verse | ✓ | ✓ | ✓ |
| Faith vs belief, tawheed, the Hereafter, accountability, conditional and context-specific teachings rendered precisely | ✓ | ✓ | ✓ |
| Glossary terms | ✓ | ✓ | ✓ |
| Grammar, spelling, punctuation (Arabic: ، ؟ ؛) | ✓ | ✓ | ✓ |
| Diacritics only where needed to avoid ambiguity; never full vocalisation | — | ✓ | — |
| Natural, clear, respectful, for ordinary readers; no unnecessary English words in Somali; no academic jargon in English | ✓ | ✓ | ✓ |
| No verse text, no Tafsir quotation | ✓ | ✓ | ✓ |

Do not assume that two similar-looking sentences mean the same thing. Read each one against the Arabic.

## 3. Roles and statuses

| Status | Who sets it | What it means |
|--------|-------------|---------------|
| `not_translated` | translator tool | some text in this language is missing |
| `translated` | translator (or AI-assisted drafting) via `scripts/translation_link.dart` | complete and linked to the current Arabic; nobody has reviewed it |
| `language_reviewed` | **language reviewer** (native speaker, history entry) | grammar, spelling, terminology and readability checked |
| `meaning_reviewed` | **language reviewer qualified in religious content, or the scholar** (history entry) | the religious meaning matches the Arabic exactly |
| `approved` | **language reviewer or scholar** (history entry), after both reviews of the same `contentVersion` | release-ready for this content version |

- Grammar correction and meaning review are separate steps, and they may be done by different people.
- A language reviewer who is not qualified to judge religious meaning records only `language_reviewed`.
- For Arabic, the same statuses describe the review of the master text's language. The scholar's approval of the content (§6 of DATA_MODEL) is separate and always required.

## 4. How to record a review

1. Read `reports/translation/NNN.md` (the AI's findings, with the exact before/after of every correction) and `reports/audit/NNN.md` (the source audit). Treat them as pointers, never as proof.
2. Review the language in `assets/data/surahs/NNN.json` against the Arabic.
3. Make corrections in the JSON:
   - One change raises `contentVersion` by 1, once per review round.
   - Somali or English edits keep the Arabic link valid. Arabic edits go through the scholar (CONTENT_VERIFICATION_WORKFLOW.md).
4. Append a history entry, for example:
   `{"date": "YYYY-MM-DD", "status": "language_reviewed", "reviewerId": "R-NN", "role": "language_reviewer", "contentVersion": <current>, "language": "so", "notes": "…"}`
   Then set the language's `status` to the same value.
5. Run `dart run scripts/validate_content.dart`. It checks that:
   - the status matches the history;
   - the role is allowed for that status;
   - the link to the Arabic is current;
   - approval follows both reviews of the current version.

## 5. When the Arabic changes

- `TRANSLATION_SOURCE_CHANGED` tells you which languages were made from older Arabic. `dart run scripts/translation_link.dart --list` lists them.
- **Translated (not yet reviewed):**
  1. Re-check the changed items against the new Arabic and update the text.
  2. Then run `dart run scripts/translation_link.dart --languages so,en <surah>` to link the text to the new Arabic.
  3. Never run the tool without re-checking: that would hide the change.
- **Reviewed or approved:** the reviewer must review again and append a new history entry. The tool refuses to touch reviewed languages.
- Old entries stay in the history. Nothing is deleted.

## 6. Somali style notes

- Use the official Latin orthography: `c` (ع), `x` (ح), `q`, `dh`, doubled long vowels, `'` for hamza (Qur'aan, mu'miniin, malaa'ig).
- Write *Alle* for الله, *Nebiga ﷺ* / *Rasuulka ﷺ* by the Arabic word, *Qur'aanka*, *sakada*, *Ahlul-Kitaabka*.
- Prefer clear everyday Somali. Arabic loanwords commonly used in Somali Islamic teaching are fine (salaad, toobad, samir, cibaado). Add a short Somali gloss where an ordinary reader may not know the loanword (open question TQ-05).
- Avoid English words and word-for-word calques of Arabic syntax.

## 7. English style notes

- Write plain professional English with British spelling ("Judgement", "honour").
- Write *Allah*, never "God", for الله. Use *the Messenger ﷺ* / *the Prophet ﷺ* by the Arabic word, *zakah*, *the Day of Resurrection* (يوم القيامة), *the Day of Judgement* (يوم الدين), and *mindfulness of Allah (taqwa)* for التقوى (open question TQ-03).
- Use transliterated terms sparingly: at most once per item, in parentheses.

## 8. Arabic style notes

- Write Modern Standard Arabic in the register of the four Tafsir works, but in short, clear sentences.
- Use Arabic punctuation (، ؛ ؟).
- Add no Latin words. Never insert direction-control characters: the app sets right-to-left layout from the locale.
- Do not reproduce verse wording. Before committing Arabic changes, run `dart run tool/research/verse_overlap.dart 4` (it needs the local Tafsir cache).

## 9. Checks before you hand back

```
dart run scripts/validate_content.dart          # structure, statuses, links, script integrity
dart run scripts/translation_review.dart --check
dart run scripts/translation_link.dart --list
flutter test
```

Passing these checks means the data is consistent. It does not mean the translation is correct; only your review establishes that.
