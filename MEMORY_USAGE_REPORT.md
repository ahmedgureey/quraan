# Memory Usage Report: Phase 20

Date: 2026-12-22. **No device memory profile was taken** (no device; DevTools needs one). Findings come from code review, data sizes and the leak tracker.

## 1. What the app keeps in memory

| Data | Kept | Size |
|------|------|------|
| Surah index (114 entries, names in 3 languages) | Once, for the app's life; shared by the list and search | 34 KB JSON |
| Search index | One per Search screen, released when it closes | 114 × about 6 short strings |
| Parsed Surahs | LRU cache of **8** (`JsonSurahRepository.cacheSize`) | Largest file 76 KB JSON; the 8 largest together about 0.5 MB JSON |
| Themes | At most 6 `ThemeData` (new in Phase 20) | Small; they replace 2 new ones per settings change |
| Fonts | Loaded by the engine on first use | 2.5 MB on disk in total |

The cache never holds all 114 Surahs. Re-opening a recently read Surah comes from the cache; others load in about 1 ms (PERFORMANCE_AUDIT_REPORT.md §3).

## 2. Leaks and disposal

- `leak_tracker` (with flutter_test) ran over a full journey: open 3 Surahs and back, search, settings, theme change, close the app. Result: **0 not-disposed, 0 not-GCed**.
- The tracker was proved to work: a deliberately undisposed `TextEditingController` makes it fail.
- This is now a test (`test/widget/performance_test.dart`).
- The only disposable object in `lib/` is the search field's `TextEditingController`, and it is disposed. `TextPainter` in `SurahListItem` is disposed after measuring.
- Lazy Details (Phase 20) also means fewer widgets and render objects alive at once on long Surahs.

## 3. Not measured

- Real RSS, heap and GPU memory on Android and iOS.
- Behaviour under low-memory pressure.
- An attempt to measure memory growth from the AOT benchmark (RSS before and after parsing all 114 files) gave ±0.5 MB, which is noise, so it was removed from the tool rather than reported.
