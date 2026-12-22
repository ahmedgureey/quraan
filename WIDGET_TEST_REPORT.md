# Widget Test Report: Phase 22

Date: 2026-12-22. `flutter test test/widget`: **176 passed**, 0 failed. Real bundled JSON and fonts from the asset bundle; network blocked in `offline_mode_test.dart`.

| Screen | Checks | Files |
|--------|--------|-------|
| Splash | Renders, goes to language (first run) or list (saved), error view with Retry | `app_smoke_test`, `content_states_test` |
| Language selection | 3 languages, selection, confirm opens list | `navigation_test`, `user_journeys_test` J1/J2 |
| Surah list | 114 rows, numbers and names, scrolling, the last row opens 114, Back keeps scroll | `full_index_navigation_test`, `offline_mode_test` |
| Surah details | Overview, commands, prohibitions, references, long content (Al-Baqarah), no overflow, prev/next | `data_journeys_test` (all 114 × 3 languages), `pilot_reading_test`, `content_states_test` |
| Search | Input, live results, empty state, clear, result opens the right Surah, query kept on Back | `search_navigation_test`, `data_journeys_test` (all 114 × 3 languages) |
| Settings | Language, light/dark/system, text size, reset | `settings_reading_test`, `offline_mode_test` |
| About | Content, sections, navigation | `navigation_test`, `screens_matrix_test` |

**Cross-cutting:**
- All screens × so/ar/en × light/dark × text 1.0/2.0 with no overflow: `screens_matrix_test`, `components_test`.
- RTL: `localization_test`, J2.
- Responsive and a11y: `responsive_a11y_test` (13), covering 320×640 to large phones, landscape 640×320, Android/iOS tap-target, label and contrast guidelines, semantics.
- Performance and leaks: `performance_test`.

**New:** `user_journeys_test.dart` (3 tests). Visual goldens: `flutter test tool/screenshots`, 33 passed, images unchanged.
