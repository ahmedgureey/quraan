# Permissions Audit Report: Phase 21

Date: 2026-12-22. Updated 2026-12-23 for the daily reminder.

## 1. Android

Files: `android/app/src/main/AndroidManifest.xml` (all builds), `src/debug/` and `src/profile/` (development only).

| Permission | Release | Debug/profile | Needed? |
|------------|---------|---------------|---------|
| INTERNET | ❌ | ✅ | Debug/profile only, for hot reload and DevTools (Flutter tooling) |
| Location, camera, microphone, contacts, photos/media, storage, Bluetooth, network state | ❌ | ❌ | No feature uses them |
| `POST_NOTIFICATIONS` | ✅ | ✅ | Daily reminder. Android 13+ asks the reader, and only when they turn it on |
| `RECEIVE_BOOT_COMPLETED` | ✅ | ✅ | Sets the daily reminder again after a restart. No prompt; gives no access to data |
| `<app id>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | Added by AndroidX at build time (seen in the merged manifest) | Same | A signature-level permission that protects the app's own internal receivers; it grants no access to user data |

Other manifest items:
- `<queries>` `PROCESS_TEXT`: lets the Flutter engine show "process text" actions (for example a translate app) in the text-selection menu. It is visibility only, not a permission. Kept, as in the Flutter template.
- `ReminderReceiver` `exported="false"`: our own alarm and four system broadcasts (restart, app update, clock and time zone changes). It shows or sets the daily reminder, nothing else.
- `MainActivity` `exported="true"`: required for the launcher icon. Its only intent filter is MAIN/LAUNCHER.

## 2. iOS

File: `ios/Runner/Info.plist`.
- No `NS…UsageDescription` keys, so the app never shows a prompt for camera, photos, location, tracking and others. The daily reminder asks to allow notifications, which needs no key, and only when the reader turns it on.
- No URL schemes, queried schemes, background modes, ATS exceptions or entitlements files.

## 3. Changes

- No permission had to be removed: none was requested in release.
- Backup was turned off (SECURITY_REPORT.md S1). This is not a permission, but it concerns where data goes.

## 4. Guards

- `security_guard_test.dart`: exactly the two permissions above in the main manifest; one exported component; one receiver, not exported; no deep links; no iOS usage descriptions or URL schemes.
- `offline_guard_test.dart`: INTERNET only in debug and profile.

## 5. Not checked

- The merged release manifest of a fresh build. The last one checked is from 2026-12-01; the AndroidX permission above comes from it.
- The compiled iOS app (no macOS).
