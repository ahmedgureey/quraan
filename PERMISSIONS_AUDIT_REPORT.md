# Permissions Audit Report: Phase 21

Date: 2026-12-22.

## 1. Android

Files: `android/app/src/main/AndroidManifest.xml` (all builds), `src/debug/` and `src/profile/` (development only).

| Permission | Release | Debug/profile | Needed? |
|------------|---------|---------------|---------|
| INTERNET | ❌ | ✅ | Debug/profile only, for hot reload and DevTools (Flutter tooling) |
| Location, camera, microphone, contacts, photos/media, storage, Bluetooth, notifications, network state | ❌ | ❌ | No feature uses them |
| `<app id>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | Added by AndroidX at build time (seen in the merged manifest) | Same | A signature-level permission that protects the app's own internal receivers; it grants no access to user data |

Other manifest items:
- `<queries>` `PROCESS_TEXT`: lets the Flutter engine show "process text" actions (for example a translate app) in the text-selection menu. It is visibility only, not a permission. Kept, as in the Flutter template.
- `MainActivity` `exported="true"`: required for the launcher icon. Its only intent filter is MAIN/LAUNCHER.

## 2. iOS

File: `ios/Runner/Info.plist`.
- No `NS…UsageDescription` keys, so the app never shows a permission prompt (camera, photos, location, tracking and others).
- No URL schemes, queried schemes, background modes, ATS exceptions or entitlements files.

## 3. Changes

- No permission had to be removed: none was requested in release.
- Backup was turned off (SECURITY_REPORT.md S1). This is not a permission, but it concerns where data goes.

## 4. Guards

- `security_guard_test.dart`: no `<uses-permission>` in the main manifest; one exported component; no deep links; no iOS usage descriptions or URL schemes.
- `offline_guard_test.dart`: INTERNET only in debug and profile.

## 5. Not checked

- The merged release manifest of a fresh build. The last one checked is from 2026-12-01; the AndroidX permission above comes from it.
- The compiled iOS app (no macOS).
