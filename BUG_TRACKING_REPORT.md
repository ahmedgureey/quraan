# Bug Tracking Report: Phase 22

Date: 2026-12-22. Found by exploratory probes (temporary widget tests, removed after use) and by reviewing the search and data-loading code.

**Summary:** 4 bugs found and fixed: 0 critical, 0 high, 1 medium, 3 low. **No open bugs from this phase.** BUG-05 (Phase 25) and BUG-06 to BUG-10 (Phase 27) were added later and are fixed. Known limitations that are not code bugs are listed in §3.

## 1. Bugs

### BUG-01: "Surah …" queries find nothing (Medium, fixed)

| Field | Detail |
|-------|--------|
| Feature | Search |
| Steps | Open Search; type `Surah Yasin`, `سورة البقرة` or `Suuradda Yaasiin` |
| Expected | Surah 36 / 2 / 36 |
| Actual | "No results" |
| Root cause | `normalizeForSearch` removes spaces, so the query became `surahyasin`. No index name contains the word "Surah", so nothing matched. Users often type the word |
| Fix | `SurahSearchIndex._withoutSurahWord` drops a leading en/so/ar spelling of "Surah" when more words follow (`lib/data/repositories/surah_search_index.dart`). "Sura" alone is still searched as typed. No index name starts with that word (checked) |
| Retest | `surah_search_test.dart` "a leading Surah word…" (7 cases, en/so/ar, with diacritics, `Surah 36`); `user_journeys_test.dart` Journey 3 (`Surah Maryam`). Pass |

### BUG-02: "2.5" and "-1" are read as Surah numbers (Low, fixed)

| Field | Detail |
|-------|--------|
| Feature | Search |
| Steps | Type `2.5` or `-1` |
| Expected | No result (not a Surah number) |
| Actual | Surah 25 / Surah 1 |
| Root cause | Punctuation was removed before `int.tryParse`, so `2.5` became `25` |
| Fix | A query counts as a number only if it is digits alone (ASCII, ٠–٩ or ۰–۹) after the "Surah" word is removed |
| Retest | `surah_search_test.dart` "only digits are a Surah number". Pass |

### BUG-03: the app accepted a damaged index (Low, fixed)

| Field | Detail |
|-------|--------|
| Feature | Data loading |
| Steps | Bundle a `surah_index.json` with a repeated or out-of-order Surah |
| Expected | A clear content error |
| Actual | The list showed the Surah twice; `byNumber` silently used the first entry |
| Root cause | Only the build-time validator checked order and duplicates (`DUPLICATE_SURAH_NUMBER`, `SURAH_ORDER`) |
| Fix | `LocalJsonService.loadIndex` throws `ContentFormatException` unless numbers strictly increase. The check is in the service, not the model, so the validator still reports its detailed codes |
| Retest | `local_json_service_test.dart` "duplicate or out-of-order index entries are rejected"; validator tests unchanged. Pass |
| Impact before fix | None for shipped builds: the bundled index is valid, and the release gate runs the validator |

### BUG-04: Persian/Urdu digits not recognised (Low, fixed)

| Field | Detail |
|-------|--------|
| Feature | Search |
| Steps | Type `۳۶` (Extended Arabic-Indic digits) |
| Expected | Surah 36 |
| Actual | No result |
| Root cause | `normalizeForSearch` folded only ٠–٩ (U+0660–0669) |
| Fix | U+06F0–06F9 are also folded to 0–9 (`lib/core/utils/text_normalizer.dart`) |
| Retest | `surah_search_test.dart`. Pass |

### BUG-05: rebuild requested during layout on Surah Details (Medium, fixed in Phase 25 before release)

| | |
|---|---|
| Steps | Open every Surah and scroll through it (`data_journeys_test.dart`); in some, the list's length is corrected while it is laid out |
| Expected | No error |
| Actual | "Build scheduled during frame" |
| Root cause | `ReadingFrame` called `setState` from a scroll notification that Flutter also sends during layout |
| Fix | During layout the rebuild waits for the end of the frame (`lib/features/surah_details/reading_frame.dart`) |
| Retest | All 114 Surahs in so, ar and en. Pass |

### BUG-06: damaged saved data was lost on the next save (High, fixed in Phase 27)

| Field | Detail |
|-------|--------|
| Feature | Favorites, bookmarks, notes, positions |
| Steps | Have a partly unreadable saved value; add a favorite |
| Expected | The unreadable part is kept somewhere |
| Actual | It was overwritten without a word |
| Root cause | Reading skipped bad entries, and writing stored only what had been read |
| Fix | The original is copied to `recovery.v1.<key>` before the first write; the reader can copy or delete it |
| Retest | `user_data_test.dart` "damaged values are never lost". Pass |

### BUG-07: one damaged index entry closed the whole app (Medium, fixed in Phase 27)

| Field | Detail |
|-------|--------|
| Feature | Surah list |
| Steps | Damage one entry of `surah_index.json` |
| Expected | The other Surahs open |
| Actual | Error screen, no Surah could be opened |
| Root cause | The index was parsed all or nothing |
| Fix | `SurahIndex.tolerant` and a notice |
| Retest | `crash_recovery_test.dart` "damaged index entries". Pass |

### BUG-08: one damaged Surah file stopped text search (Medium, fixed in Phase 27)

| Field | Detail |
|-------|--------|
| Feature | Search |
| Steps | Damage one Surah file; search for a word |
| Expected | Results from the others |
| Actual | Error for every search |
| Root cause | The search index needed every file |
| Fix | Unreadable Surahs are left out and counted in a notice |
| Retest | `repository_test.dart`, `crash_recovery_test.dart`. Pass |

### BUG-09: a missing part of a Surah was not mentioned (Low, fixed in Phase 27)

| Field | Detail |
|-------|--------|
| Feature | Surah details |
| Steps | Damage `metadata.json` or an educational file; open the Surah |
| Expected | The Surah opens and says that something is missing |
| Actual | It opened without the part and said nothing |
| Root cause | The error was swallowed |
| Fix | Notice `content-incomplete-notice` |
| Retest | `crash_recovery_test.dart` "damaged metadata.json". Pass |

### BUG-10: the app did not start if the storage could not be opened (Medium, fixed in Phase 27)

| Field | Detail |
|-------|--------|
| Feature | Start |
| Steps | Make `SharedPreferences.getInstance` fail or hang |
| Expected | The app opens and says that nothing is kept |
| Actual | No screen |
| Root cause | `main` waited for the storage without a fallback |
| Fix | `openPreferences`: two attempts, then a store that refuses every write |
| Retest | `user_backup_test.dart` "opening the storage", `crash_recovery_test.dart`. Pass |

## 2. Probed and found correct (no bug)

- **Search input:** `٣٦`, `036`, `0`, `115`, `(`, `\`, `[a-z]*`, emoji, 500 characters, `ي`/`ى`, tatweel (`البقـرة`), `al baqara`, `ya sin` all behave correctly, with no exception.
- **Navigation edges:**
  - Surah 1 has no Previous and Surah 114 has no Next.
  - A double tap on Next opens one Surah, not two.
  - Back from a prev/next Surah returns to the list.
  - A missing route argument or an unknown route goes to the list.
  - Surah 0 or 999 shows the error view, not a crash.
- **Repository:** `surah(0)`, `surah(115)` and `surah(-1)` throw `ContentNotFoundException`.
- **Text size:** at the minimum, "−" is disabled; at the maximum, "+" is disabled.
- **Other:**
  - Expanded references do not carry over to the next Surah.
  - Switching language while a Surah is open keeps that Surah.

## 3. Known limitations (not code bugs, still open)

| ID | Limitation | Impact |
|----|-----------|--------|
| B-01 | No religious content is human-approved | Release builds show no teachings (`validate_content --production`: 5,222 errors, by design) |
| B-02 | Debug signing key; `com.example` package ID | Blocks store release |
| T-01 | Not run on a phone, emulator or iOS | Real-device rendering, fonts and TalkBack/VoiceOver unverified |
