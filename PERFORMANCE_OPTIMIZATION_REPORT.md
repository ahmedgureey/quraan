# Performance Optimization Report: Phase 20

Date: 2026-12-22. Only the two measured bottlenecks were changed (PERFORMANCE_AUDIT_REPORT.md §4). No religious content, text, layout, typography or accessibility was changed. The Phase 17 and 18 screenshot goldens still match.

## 1. P1: themes built once

`lib/core/theme/app_theme.dart`: `AppTheme.light/dark(language)` caches its `ThemeData` per (brightness, language). There are 6 at most, built once.

| Measurement (debug) | Before | After |
|---------------------|--------|-------|
| `AppTheme.light(so)` identical on second call | no | yes |
| Building light + dark themes | 680 µs | 2.4 µs (cache hit) |
| Widgets rebuilt by one text-size step (16 ms frames until idle) | 11,888 | **475** |
| Same, measured with `pumpAndSettle` (`performance_test.dart`) | 2,207 | **475** |

A real theme change (light/dark) still animates, as designed: 12,342 rebuilds before and after.

## 2. P2: Surah Details built lazily

`lib/features/surah_details/surah_details_screen.dart`:
- the page is now a `ListView` with one child per block: header, notice, section heading, overview, each teaching, dividers, prev/next;
- each block is wrapped in `ReadableWidth` and `ReadingTextScale`, so width and reading size are unchanged;
- `_TeachingSection` became a small builder that returns its blocks;
- `ListView` builds only what is near the screen.

| Measurement (debug, slowest frame after data, 3 runs) | Before | After |
|-------------------------------------------------------|--------|-------|
| Al-Baqarah (2), 20 teachings | 210–240 ms | **40–59 ms** |
| Al-Ahzab (33) | 172–217 ms | **47–60 ms** |
| Al-Ikhlas (112), 4 teachings | 91–103 ms | **46–65 ms** |
| Teachings built on open (Al-Baqarah) | 20 | **0** (built while scrolling) |

The theme cache was in place for both columns, so this isolates P2. Release frames on a phone will be much shorter. The ratio is what matters here.

**Trade-off:** blocks below the screen are built as the reader scrolls, not up front. Tests that looked for content below the fold now scroll to it first (new helper `scrollTo` in `test/helpers/test_app.dart`).

## 3. Tooling

- `SurahSearchIndex` moved to `lib/data/repositories/surah_search_index.dart` (pure Dart) and is re-exported by `surah_repository.dart`. No behaviour change; this lets the AOT benchmark import it without Flutter.
- `tool/perf/benchmark.dart`: data-layer benchmark over the real assets (run instructions in the file).

## 4. Considered and not done

| Idea | Why not |
|------|---------|
| Parse Surah files in an isolate | The largest file takes about 1.3 ms (AOT); an isolate round trip costs more |
| Larger Surah cache or preloading | Loads are about 1 ms; more cache only costs memory |
| Search debounce or a trie | A whole 7-keystroke typing run takes about 0.2 ms |
| `itemExtent` / `prototypeItem` on the list | Row heights vary (Arabic name may wrap to a second line at large text); fixed extents would break that |
| Font subsetting (Inter about 410 KB per weight) | Could cut about 1 MB, but risks missing glyphs (Somali, accented names) and adds a build step. Left for a release phase with a device check |
| Removing animations | Already minimal (200–400 ms fades; reduced-motion respected) |
