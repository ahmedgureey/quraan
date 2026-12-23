# Security Report: Phase 21

Date: 2026-12-22. Companion reports: PRIVACY_AUDIT_REPORT.md, PERMISSIONS_AUDIT_REPORT.md, DEPENDENCY_SECURITY_REPORT.md, PRIVACY_POLICY.md.

**Summary:** the app has a small attack surface:
- no network code;
- no permissions in release (two since 2026-12-23, for the daily reminder: PERMISSIONS_AUDIT_REPORT.md);
- one exported component (the launcher);
- no deep links;
- no secrets in the repository;
- no known vulnerable dependencies.

One issue was fixed: Android backup. Two release blockers remain open: the debug signing key and the example package ID. **This report does not claim the app is completely secure.** No device, penetration test or binary analysis of a release build was done.

## 1. Verified findings (with evidence)

| Area | Finding | Evidence |
|------|---------|----------|
| Network | No HTTP, socket, WebSocket, `dart:io` or web-request code in `lib/` | `offline_guard_test.dart`; `offline_mode_test.dart` (0 attempts with the network blocked), Phase 19 |
| Exported components | Only `MainActivity` (needed to start the app); no services, providers, deep links or URL schemes | `android/app/src/main/AndroidManifest.xml`; `security_guard_test.dart` |
| Cleartext traffic | No `usesCleartextTraffic` and no network-security config; release has no INTERNET permission | `offline_guard_test.dart` |
| Debuggable | No `debuggable=true` in any manifest or Gradle file; release builds are non-debuggable by default | `security_guard_test.dart` |
| Secrets | 0 API keys, private keys, tokens or signing passwords in 1,330+ tracked files and 0 signing files in git history | `security_guard_test.dart`; `git log --all --name-only` |
| Signing files | `key.properties`, `*.jks`, `*.keystore`, `.env` are git-ignored | `.gitignore`, `android/.gitignore` |
| Logging | No `print`, `debugPrint` or logging package in `lib/` | `security_guard_test.dart` |
| Error details | Technical error text is shown only when `kDebugMode`; users see a translated message and Retry | `splash_screen.dart:64`, `surah_list_screen.dart:71`, `surah_details_screen.dart:92` |
| Development features | Design showcase and unverified content are off in release (`kDesignShowcaseEnabled = !kReleaseMode`; `kAllowUnverifiedContent` defaults off in release) | `lib/core/constants/build_flags.dart` |
| Content gate | `validate_content.dart --production` **fails** (5,222 errors: nothing is approved yet), so no store build can pass the release gate | Run on 2026-12-22 |
| Preferences | Wrong-type, unknown and out-of-range values fall back to defaults and never throw | `settings_repository.dart` `_read<T>`; `preferences_storage_test.dart` |

## 2. Fixed

| # | Issue | Fix |
|---|-------|-----|
| S1 | Android backup was on by default (`allowBackup` unset), so preferences could be copied to Google cloud backup or another device. This contradicts the About screen ("Your settings stay on your device") | `android:allowBackup="false"` plus `res/xml/data_extraction_rules.xml` excluding every domain from cloud backup and device transfer (Android 12+). Guarded by a test |

## 3. Not fixed (need the owner)

| # | Issue | Risk | Action |
|---|-------|------|--------|
| S2 | Release builds are signed with the **debug key** (Flutter template, `android/app/build.gradle.kts`) | A store upload would be rejected, or anyone with the public debug key could sign an "update" | Owner creates an upload keystore outside the repository (`key.properties`, git-ignored) before any store build |
| S3 | Package ID `com.example.hanuunkaquraanka` and label `hanuunkaquraanka` (B-02 / D-12) | Not a vulnerability; blocks store release | Decide the ID and name |
| S4 | iOS: `NSUserDefaults` is included in the user's own iCloud/iTunes device backup | Low: three display settings, encrypted in the user's backup | Documented in PRIVACY_POLICY.md. Excluding would need native code |

## 4. Checks not performed

- A release APK or IPA was not built or inspected (merged manifest, R8 output, `apkanalyzer`). Android builds must run in the owner's terminal. The last merged release manifest (2026-12-01) had no permissions.
- No Gradle dependency vulnerability scan: Gradle cannot run in this shell.
- No dynamic analysis on a device (MobSF, Frida, network capture).
- iOS was not built (no macOS): entitlements, signing and the compiled `Info.plist` were not checked.

## 5. Recommended future actions

1. Before release: fix S2 and S3, then rebuild and inspect the release APK's merged manifest.
2. Run a mobile scanner (for example MobSF) on the release APK and IPA.
3. Re-run the OSV query (DEPENDENCY_SECURITY_REPORT.md) when dependencies change.
