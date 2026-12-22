# Performance Audit Report: Phase 20

Date: 2026-12-22. Companion reports: PERFORMANCE_OPTIMIZATION_REPORT.md, MEMORY_USAGE_REPORT.md, PERFORMANCE_TEST_REPORT.md.

## 1. Environment and its limits

- Windows 11 Pro, Flutter 3.47.7, Dart 3.13.5. The CPU and RAM model were not recorded.
- **No Android or iOS device or emulator** (Phase 19). **Flutter DevTools on a profile build was not possible**: it needs a device, and Windows desktop builds need Developer Mode.

What was used instead:

| Tool | What it measures | Mode |
|------|------------------|------|
| `tool/perf/benchmark.dart` (new) | JSON decode and parse, search, over the real assets | AOT (compiled, like release) on the PC |
| Widget-test probes | Frame build time, rebuild counts (`debugOnRebuildDirtyWidget`), how many list items are built | **Debug**, flutter_tester |
| `leak_tracker` (ships with flutter_test) | Undisposed objects over a full journey | Debug |
| File sizes | Assets; the last release APK (2026-12-01) | — |

Debug numbers are much slower than release and are used **only to compare before and after on the same machine**. None of these numbers is a phone measurement.

## 2. Architecture review

| Area | What the code does | Verdict |
|------|--------------------|---------|
| Startup (`main.dart`, splash) | Loads preferences, then the 34 KB index only; Surah files load on demand | Already minimal: no change |
| JSON loading (`LocalJsonService`) | `bundle.load` + `utf8.decode` + `jsonDecode`, on the main isolate | Fast enough (§3): no isolate needed |
| Repository cache | Index cached once; Surahs in an LRU of 8; a failed load is not cached | Good: no change |
| Search (`SurahSearchIndex`) | Built once per Search screen from the cached index; names normalised once; each keystroke compares 114 × ~6 short keys | Fast enough: no change |
| Surah list | `ListView.separated`, lazy | Good (8 of 114 rows built) |
| **Surah Details** | One `ListView` whose single child was a `Column` holding the whole page | **P2: everything built at once** |
| **Theme** | `AppTheme.light/dark(language)` built a new `ThemeData` on every settings change | **P1: whole-app rebuild animation** |
| Controllers | One `TextEditingController` (search field), disposed | Good |
| Fonts | 8 files, 2.5 MB; every weight is used (400/500/600 UI, 400/600 Naskh) | Kept: needed for Arabic typography |
| Unused assets | `assets/icons`, `assets/images` hold only `.gitkeep` and are not declared in `pubspec.yaml` | Nothing bundled |
| Dependencies | 4 direct, all used (DEPENDENCY_AUDIT_REPORT.md, Phase 19) | No change |

## 3. Baseline measurements

**Data layer (AOT, median):**

| Measurement | Result |
|-------------|--------|
| Index: decode + parse (34 KB, 114 entries) | 0.57–0.60 ms |
| One Surah file, median of 114 | 0.35–0.40 ms |
| Slowest file | 1.1–1.4 ms |
| Largest file `002.json` (75.7 KB), `jsonDecode` only | 0.73–0.76 ms |
| All 114 files once | 47.6–47.8 ms (never done by the app) |
| Search index build | 0.45–0.48 ms |
| 7 keystrokes "al-baqarah", all searches | 0.20–0.22 ms in total |
| One search (Arabic, Somali, English, no match) | 0.02–0.04 ms |

Three runs with the compiled `.exe`. Every data operation is far below one 16 ms frame, so it is **not a bottleneck**.

**UI (debug, flutter_tester):**

| Measurement | Result |
|-------------|--------|
| Opening Al-Baqarah: slowest frame after its data arrives | **210–240 ms** (3 runs) |
| Opening Al-Ahzab (33) / Al-Ikhlas (112) | 172–217 ms / 91–103 ms |
| Teachings built when Al-Baqarah opens | **20 of 20** (only about 2 are on screen) |
| Widgets rebuilt by one text-size step (16 ms frames until idle) | **11,888** over 40 frames |
| Widgets rebuilt by a theme change (light → dark) | 12,342 (an animated change, expected) |
| `AppTheme.light(so) == AppTheme.light(so)` | `false` (a new object each time) |
| Widgets rebuilt per search keystroke | 281–453, 2–3 frames |
| Surah list rows built at start | 8 of 114 |
| Leak tracker over a full journey | 0 leaks |

## 4. Bottlenecks found

- **P1: theme rebuilt on every settings change.**
  - A new, unequal `ThemeData` makes `MaterialApp`'s `AnimatedTheme` animate.
  - That rebuilds the whole app for about 40 frames, even for a text-size step or a language change that does not change colours.
- **P2: Surah Details built every block at once.**
  - The whole page was one `Column` inside a one-item `ListView`.
  - The longest Surahs build, lay out and paint all 20 teachings (Arabic text shaping included) in the first frame.
