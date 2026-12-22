# Privacy Audit Report: Phase 21

Date: 2026-12-22.

## 1. Verified

| Question | Answer | Evidence |
|----------|--------|----------|
| Personal data collected? | None found. The app has no accounts, forms, contacts, location or identifiers | Source review of `lib/`; no permission requested (PERMISSIONS_AUDIT_REPORT.md) |
| Data stored | 3 display preferences: language (`so`/`ar`/`en`), theme (`system`/`light`/`dark`), reading text size (a number) | `PrefKeys` in `lib/core/constants/app_constants.dart`; `security_guard_test.dart` checks these are the only keys written |
| Where | `shared_preferences`: Android SharedPreferences XML in the app's private storage; iOS `NSUserDefaults` | `settings_repository.dart` |
| Transmitted? | No code that transmits; no network permission in release | Phase 19 reports; `offline_mode_test.dart` |
| Analytics, ads, tracking, crash reporting | None: no such package, SDK or code | `pubspec.lock` (57 packages reviewed), `offline_guard_test.dart` |
| Third-party services | None at runtime | DEPENDENCY_SECURITY_REPORT.md |
| Logs | The app writes no logs | `security_guard_test.dart` |
| Search queries | Kept in memory while the Search screen is open; never stored or sent | `search_screen.dart` |

## 2. Fixed

- **Android backup (S1):** preferences are no longer copied to cloud backup or device transfer, so "Your settings stay on your device" is true on Android.

## 3. Potential risks and limitations

- **iOS backup:** preferences are part of the user's own device backup (S4).
- **Flutter engine and OS:** the operating system may keep its own crash or usage reports (for example Google Play vitals, Apple crash reports when the user allows them). The app cannot see or control these.
- **Web build** (not a supported target) loads the Flutter engine and a font from Google's CDN (Phase 19, W1). Those requests reveal the visitor's IP address to Google. Not used on Android or iOS.
- **Content links:** some content JSON holds research URLs (`digitalReference`); the app never opens them.

## 4. Not performed

- Network capture on a real device.
- Review of compiled store builds.
- Any legal review. PRIVACY_POLICY.md describes behaviour and is not legal advice.
