# Regression Test Report: Phase 22

Date: 2026-12-22. Run after all four fixes, on the final code.

| Command | Result |
|---------|--------|
| `dart format .` | 0 files changed |
| `flutter analyze` | **No issues found** |
| `flutter test` | **1,091 passed, 0 failed** (unit 144, data 771, widget 176) |
| `flutter test tool/screenshots` | 33 passed; goldens unchanged |
| `dart run scripts/validate_content.dart` | 0 errors, 11 warnings: PASSED |
| `dart run scripts/validate_content.dart --production` | 5,222 errors: FAILED, **as intended** (no approved content, B-01) |
| `dart run scripts/validate_l10n.dart --production` | 0 errors: PASSED |
| `content_audit`, `translation_review`, `proofreading`, `content_tracker` `--check` | All up to date |
| `flutter build apk --release` | **Not run.** Gradle cannot open loopback sockets in this shell (PROJECT_SETUP_REPORT.md); run it in your own terminal |
| `integration_test` on a device | **Not run** (INTEGRATION_TEST_REPORT.md) |

Before this phase: 1,085 tests (Phase 21). Added: 6 (3 unit/data, 3 widget).

**Areas re-checked by the suite:**
- data loading;
- search (all 114 × 3 languages);
- navigation, localization and Arabic RTL;
- settings, theme switching and reading text size;
- offline (network blocked);
- responsive layouts (320 dp to landscape) and accessibility guidelines.

None regressed.

**Code-quality review:**
- The analyzer, with strict lints and deprecation checks, is clean.
- `performance_test` found 0 leaks.
- No unused dependencies: the 3 runtime packages are all used.
- The only code changes were the four fixes; nothing unrelated was refactored.
