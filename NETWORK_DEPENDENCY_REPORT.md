# Network Dependency Report: Phase 19

Date: 2026-12-21.

## 1. Searches run (`lib/` = app code)

| Looked for | Where | Found |
|------------|-------|-------|
| `HttpClient`, `WebSocket`, `Socket.connect`, `Uri.https`, `NetworkImage`, `Image.network`, `package:http`, `package:dio` | `lib/` | None |
| `dart:io`, `dart:html`, `dart:js_interop`, `package:web` imports | `lib/` | None |
| `http://` / `https://` strings | `lib/` | None |
| URL launching (`url_launcher`, `launchUrl`), platform channels | `lib/` | None |
| Firebase, Supabase, GraphQL, analytics, crash reporting, remote config | `pubspec.yaml`, `pubspec.lock`, `android/`, `ios/` | None |
| Databases (sqflite, drift, hive, isar, objectbox) | `pubspec.yaml` | None |
| `google_fonts` | `pubspec.yaml` | None |
| URLs in assets | `assets/data/` | `digitalReference` provenance links (quranenc.com) in content JSON: not shown, opened or fetched by the app |
| Network permissions and config | Android manifests | `INTERNET` in debug and profile only; no cleartext, no network-security config, no `ACCESS_NETWORK_STATE` |
| ATS, local network, Bonjour, background modes, entitlements | `ios/` | None |

## 2. Network use outside the app (development only)

| Item | Purpose | In the app? |
|------|---------|-------------|
| `tool/research/fetch_tafsir.dart` | Downloads Tafsir texts for content research (Phase 10) | No: `tool/` is not compiled into the app; a test fails if `lib/` references it |
| `scripts/build_surah_index.dart` | Reads Tanzil and Quran.com data files when rebuilding the index | No: development script |
| `integration_test` → `flutter_driver` → `webdriver`, `sync_http` | Flutter's test driver | No: dev dependency, not in release builds |
| Debug/profile `INTERNET` permission | Hot reload, DevTools | No: not in release |
| Web build CDN (CanvasKit, Roboto) | Flutter web defaults | Web only, not a supported target (OFFLINE_AUDIT_REPORT.md W1) |

## 3. Changes

- No dependency or permission was removed: none was unnecessary.
- New guards in `test/unit/offline_guard_test.dart`: no I/O or web-request imports in `lib/`; only debug/profile manifests may use INTERNET; no cleartext, network-state or network-security config; no iOS network keys or entitlements.
