# Offline Audit Report: Phase 19

Date: 2026-12-21. Companion reports: NETWORK_DEPENDENCY_REPORT.md, DEPENDENCY_AUDIT_REPORT.md, OFFLINE_TEST_REPORT.md.

**Conclusion:** on Android and iOS, everything the app needs is bundled with it, and no app code opens a network connection. This is shown by code inspection, static guards and an automated run with the network blocked. **It has not been confirmed on a real device or emulator** (none available), so this report does not claim 100% offline compatibility.

## 1. Resources: where each one comes from

| Resource | Source | Bundled |
|----------|--------|---------|
| Surah metadata | `assets/data/metadata.json`, `assets/data/surah_index.json` | ✅ |
| Surah content (ar/so/en) | `assets/data/surahs/001.json`…`114.json` (114 files) | ✅ |
| UI text (so/ar/en) | gen-l10n, compiled into the app (`lib/core/localization/generated/`) | ✅ |
| Somali Material/Cupertino strings | `somali_fallback_localizations.dart` (in code) | ✅ |
| Fonts | Inter, Noto Sans Arabic, Noto Naskh Arabic in `assets/fonts/`, plus OFL licences | ✅ |
| Icons | Material Icons font (`uses-material-design: true`, bundled by Flutter) | ✅ |
| Images | None loaded at runtime: the brand mark is drawn in code (`BrandMark`, `CustomPaint`). Launcher icons are native resources | n/a |
| Settings | `shared_preferences` (on-device storage) | ✅ local |

Not used at all: remote config, authentication, `google_fonts`, network images, CDN content and update checks.

Startup path (`lib/main.dart`): `SharedPreferences.getInstance()` → `SettingsController` → `HanuunkaApp`. The index then loads from `rootBundle` (`LocalJsonService`). None of these steps touches the network.

## 2. Checks performed

1. A search of `lib/`, `pubspec.yaml`, `pubspec.lock`, `android/` and `ios/` (NETWORK_DEPENDENCY_REPORT.md).
2. Every package in the lock file reviewed (DEPENDENCY_AUDIT_REPORT.md).
3. The Android manifests and the iOS `Info.plist` and entitlements reviewed.
4. Static guards in `test/unit/offline_guard_test.dart`, run with every `flutter test`.
5. An app run with HTTP, sockets and DNS blocked (`test/widget/offline_mode_test.dart`).
6. The web build in a browser, with every request logged (finding W1).

## 3. Findings

| # | Finding | Affects | Action |
|---|---------|---------|--------|
| F1 | `INTERNET` permission in `android/app/src/debug` and `profile` manifests | Debug and profile only (hot reload, DevTools). Not in the main manifest; the last merged **release** manifest (build of 2026-12-01) has no INTERNET permission | Kept: needed for development. Guarded: a test fails if any other manifest asks for it, or adds cleartext or network-security config |
| F2 | Content JSON holds `digitalReference` URLs (quranenc.com) | Data only: the app never shows, opens or fetches them (no URL launcher) | None. They are research provenance for reviewers |
| W1 | The **web** build loads CanvasKit (`www.gstatic.com`) and a Roboto font (`fonts.gstatic.com`) at startup | Web only, which is **not a supported target** (D-02). Android and iOS bundle the engine and use local and system fonts | Documented. If web ever becomes a target: build with `--no-web-resources-cdn` and bundle a fallback font |
| — | iOS: no ATS exceptions, local-network keys, background modes or entitlements | — | Guarded by a new test |

No change to app code was needed. Phase 19 adds tests and guards only.

## 4. Remaining risks

- Platform code (the Flutter engine, `shared_preferences_android`/`_foundation`) was inspected but not traced on a device. Neither declares network use.
- The release manifest was not rebuilt in this phase. Android builds must run in the owner's terminal (CLAUDE.md §2). Command to rebuild and check:

  ```
  flutter build apk --release
  ```

  Then confirm `build/app/intermediates/merged_manifest/release/processReleaseMainManifest/AndroidManifest.xml` has no `android.permission.INTERNET`.
