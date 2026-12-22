# Dependency Security Report: Phase 21

Date: 2026-12-22.

## 1. Tools run

| Tool | Result |
|------|--------|
| `flutter pub outdated` | Direct and dev dependencies: **all up to date**. 8 transitive packages are locked below the latest (§3) |
| OSV vulnerability database (`api.osv.dev/v1/querybatch`, ecosystem Pub) | **0 known vulnerabilities** in all 47 hosted packages at their locked versions |
| OSV sanity check | The same query for `http 0.13.2` returns GHSA-4rgh-jx4f-qfcq, which shows the lookup works |
| `flutter pub deps` | Dependency tree reviewed (Phase 19) |
| Gradle / CocoaPods scans | **Not run**: Gradle cannot run in this shell, and there is no macOS |

The OSV query sent only package names and versions (public information).

## 2. Direct dependencies

| Package | Version | Purpose | Network | Maintained |
|---------|---------|---------|---------|------------|
| `flutter`, `flutter_localizations` (SDK) | 3.47.7 | Framework, RTL, localized widgets | No | Google |
| `intl` | SDK-pinned | gen-l10n, plurals | No | Dart team |
| `shared_preferences` | ^2.5.6 | 3 display preferences | No | flutter.dev (official plugin) |
| `flutter_test`, `integration_test` (SDK, dev) | — | Tests | Test driver only | Google |
| `flutter_lints` (dev) | ^6.0.0 | Lints | No | Dart team |

10 SDK packages + 47 hosted = 57 in `pubspec.lock`. No package from git, a path or an unknown publisher.

## 3. Locked-behind transitive packages

| Package | Locked | Latest | Note |
|---------|--------|--------|------|
| `shared_preferences_foundation` | 2.5.7 | 2.6.2 | iOS storage; OSV clean |
| `jni` / `jni_util` | 1.2.1 / 1.0.0 | 1.3.0 / 1.0.1 | Android storage bridge; OSV clean |
| `meta`, `vector_math`, `path_provider_linux/windows` | minor | minor | Not shipped on Android/iOS, or annotation-only |
| `sync_http` (dev) | 0.3.1 | 0.3.2 | Test driver only |

**Not upgraded:** there is no known vulnerability, and upgrading would change the tested build. Recommended later step: run `flutter pub upgrade` before the release build, then the full test suite.

## 4. Android build tools

- AGP 9.1.0, Kotlin 2.4.0, Gradle 9.3.1 (`android/settings.gradle.kts`, wrapper). These are the Flutter template's versions; they were not scanned.
