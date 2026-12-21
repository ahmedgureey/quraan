# Dependency Audit Report: Phase 19

Date: 2026-12-21. Source: `pubspec.yaml`, `pubspec.lock`, `flutter pub deps`.

## 1. Direct dependencies

| Package | Purpose | Used where | Network? | Removable? |
|---------|---------|-----------|----------|------------|
| `flutter` (SDK) | Framework | Everywhere | No | No |
| `flutter_localizations` (SDK) | Material/Cupertino localizations, RTL | `app.dart` delegates | No | No: Arabic RTL and localized widgets need it |
| `intl` | Required by gen-l10n; number and plural formatting | Generated l10n | No (locale data is compiled in) | No |
| `shared_preferences` | Saves language, theme and text size | `SettingsRepository` | No: Android DataStore/SharedPreferences, iOS NSUserDefaults | No: settings would not persist |

## 2. Dev dependencies (not in release builds)

| Package | Purpose | Network? |
|---------|---------|----------|
| `flutter_test` | Unit and widget tests | No |
| `integration_test` | Device journeys (`integration_test/app_test.dart`) | Pulls in `flutter_driver` → `webdriver`/`sync_http` (test driver only) |
| `flutter_lints` | Lints | No |

## 3. Notable transitive packages

| Package | From | Notes |
|---------|------|-------|
| `shared_preferences_android`, `jni`, `jni_util` | `shared_preferences` | Local storage via JNI; no network |
| `shared_preferences_foundation` | `shared_preferences` | iOS/macOS NSUserDefaults |
| `shared_preferences_web`, `_windows`, `_linux`, `path_provider_*` | `shared_preferences` | Unsupported platforms; not built for Android/iOS |
| `webdriver`, `sync_http`, `vm_service` | `flutter_driver` (dev) | Test tooling only |

## 4. Result

- 4 direct dependencies, all used and all needed. None makes network calls in the app.
- Nothing was removed. `cupertino_icons` was already removed in Phase 2.
- No new dependency was added in Phase 19.
