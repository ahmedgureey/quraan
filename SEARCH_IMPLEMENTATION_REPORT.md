# Search Implementation Report: Phase 15

Date: 2026-12-21. Offline Surah search and navigation.

## 1. Starting point (audit)

The basic search from Phase 4 already worked:
- a search screen with an auto-focused field, a clear button and empty and no-result states;
- matching by number, or by any name as a substring after normalisation;
- tapping a result opened the Surah.

The Phase 15 audit found these gaps:

| Gap | Effect |
|-----|--------|
| The hint said "Search by Surah name, number **or topic**" in all three languages | Promised a teaching-text search that does not exist |
| Somali and English spellings of a name did not meet | "Cimraan" found Surah 3 only through the Somali name, and "Faatixa" only through the Somali name; "fatixa" (Somali x for h) found nothing |
| Hamza seats ؤ ئ and a lone ء were not normalised; ʼ ʿ ' and accents (ā, ḥ) were kept | "النسا" did not find النساء; "Aʿrāf" did not find Al-A'raf |
| No ranking: results came in Quran order only | A Surah that starts with the query could be listed after one that only contains it |
| Every keystroke normalised all 342 names again | Small but avoidable cost |
| A load error showed an endless spinner | No message, no Retry |

Everything else (list → details, prev/next, Back, language persistence, RTL) already worked and was not rebuilt.

## 2. What was implemented

**`SurahSearchIndex`** (`lib/data/repositories/surah_repository.dart`):
- Built **once** from `surah_index.json`, which the repository has already cached, when the search screen opens.
- Each entry stores the normalised names (so, ar, en) and a loose Latin key. A keystroke compares the query with these short strings only; no JSON file is read while searching.

**Matching:**
1. **Number:** exact (`2`, ` 114 `, `١١٢`). Out of range (0, 115) gives no result.
2. **Name, partial (substring), after `normalizeForSearch`:**
   - case, spaces, hyphens, apostrophes (' ʼ ʿ ’) and Latin accents are ignored;
   - Arabic: tashkeel, superscript alif and tatweel are ignored; أ إ آ ٱ → ا, ؤ → و, ئ → ي, a lone ء is ignored, ة → ه, ى → ي;
   - Eastern digits become 0–9.
3. **Loose Latin key (`looseLatinKey`):** doubled vowels collapse, Somali x → h, Somali c (ʿayn) is dropped. So "Aali-Cimraan", "Ali 'Imran", "imraan" and "cimraan" all find Surah 3; "fatixa" and "Faatixah" find Surah 1. Arabic text is not affected.

**Ranking:**
1. exact number;
2. names that start with the query, also after the article (al-, ال, and the assimilated an-, at-, as-, … forms);
3. other matches.

Ties keep Quran order. Example: "nas" lists An-Nasr (110) and An-Nas (114) first.

**Screen** (`lib/features/search/search_screen.dart`):
- Results update on every keystroke. No debounce is needed: one search over 114 entries is far below a frame.
- The result count is announced to screen readers (live region).
- A load error now shows the standard error view with Retry.
- The query and results stay when the user returns from a Surah.
- Each result shows the number badge, the name in the app language, the Arabic name and the revelation and ayah count. No verse text.

**Hint text** in all three ARB files, now without "topic":
- English: "Search by Surah name or number"
- Somali: "Ku raadi magaca ama lambarka suuradda"
- Arabic: "ابحث باسم السورة أو رقمها"

**Navigation helper:** `openSurah(context, number)` in `lib/app/routes.dart` is used by the list and search results. It does nothing when the calling screen is no longer on top. Flutter's `Navigator` already cancels pointers during a push, so a double tap does not stack two Surahs even without this check (verified: the test passes either way); the check also covers keyboard and accessibility activation.

## 3. Behaviour in the three languages

| UI language | Results show | Queries that work |
|-------------|--------------|-------------------|
| Somali | Somali name + Arabic name | Number; Somali, English or Arabic name, partial |
| Arabic (RTL) | Arabic name | Number (0–9 or ٠–٩); Arabic with or without diacritics or article; Latin names too |
| English | English name + Arabic name | Number; English, Somali or Arabic name, partial |

A name in any language finds the Surah, whatever the UI language. The result is always shown in the UI language.

## 4. Performance

- Index built once per search screen: 114 entries × up to 6 keys.
- A search is a linear scan with `String.contains`, well under 1 ms. The data journey test runs 684 searches (114 Surahs × 2 queries × 3 languages) as part of `flutter test`.
- Only the results area rebuilds on a keystroke; the list is a lazy `ListView.separated`.
- No new dependency. No network. Search data is the bundled `surah_index.json`.

## 5. Not in scope / remaining

- **Teaching-text search** (SCREEN_FLOW.md §2.5 "Teachings" section, `focusItemId`) is not part of the Phase 15 prompt and was not built. The hint no longer promises it. ROADMAP's "Phase 5b — Full Search" stays open for a later, approved phase.
- The loose key is a heuristic for Latin spellings. It can widen results slightly (dropping "c" and folding "x"), but it never hides an exact match, because exact substring matches are always included.
- On-device run of the integration test: not done (no device; Windows desktop needs Developer Mode).
