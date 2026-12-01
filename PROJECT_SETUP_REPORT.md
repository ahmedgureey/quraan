# PROJECT_SETUP_REPORT — Phase 2

> Date: 2026-12-01 · Machine: Windows 11 Pro (26H2) · Every result below comes from a command that was actually run, unless it is marked **PENDING**.

## 1. Summary

| Acceptance criterion (Phase 2 §10) | Result |
|-------------------------------------|--------|
| Flutter project correctly initialised | ✅ existing project kept and cleaned (template counter app replaced) |
| Android and iOS project structures exist | ✅ `android/`, `ios/` present (iOS untouched, not built) |
| Approved folder architecture established | ✅ see §4 |
| `flutter analyze` passes | ✅ `No issues found!` |
| Initial automated tests pass | ✅ `All tests passed!` (17 tests) |
| Android debug APK builds | ✅ `√ Built build\app\outputs\flutter-apk\app-debug.apk`, but only from the Terminal panel (see §6.1) |
| App launches on an Android device/emulator | ❌ **PENDING**: no emulator or device available (see §6.2) |
| No backend or database introduced | ✅ |
| Setup documentation complete | ✅ this file, README.md, updated ROADMAP.md / CLAUDE.md |

## 2. Development environment (`flutter doctor -v`)

| Tool | Status | Detail |
|------|--------|--------|
| Flutter SDK | ✅ | 3.47.7 stable, revision abaf9c5237 (2026-10-08), at `C:\Users\hp\development\flutter` |
| Dart SDK | ✅ | 3.13.5 (bundled with Flutter) |
| Android SDK | ✅ | `D:\android-toolchain\sdk`; platform android-37.0; build-tools 36.0.0; all licenses accepted |
| Java JDK | ✅ | OpenJDK 17.0.21 (Microsoft build) at `D:\android-toolchain\jdk\jdk-17.0.21.0.2+1` (set in Flutter config) |
| Git | ✅ | 2.56.0.windows.2 |
| Android Emulator | ❌ | emulator package and system images **not installed**; no AVDs |
| Connected Android device | ❌ | `adb devices`: none |
| Xcode / iOS Simulator | ❌ N/A | needs macOS; not available on Windows |
| Visual Studio (Windows desktop) | ✗ | reported by doctor; **irrelevant** (Windows is not a target) |
| Chrome / Edge | ✅ | irrelevant (web is not a target) |
| Windows Developer Mode | ⚠ | `flutter pub get` warns "Building with plugins requires symlink support. Please enable Developer Mode". The debug APK still built, but enabling it is recommended |

## 3. Versions
- Flutter 3.47.7 · Dart 3.13.5 · DevTools 2.60.0
- `pubspec.yaml`: `sdk: ^3.13.5`, app version `0.1.0+1` (pre-release; the template had `1.0.0+1`)
- Android: compileSdk/targetSdk/minSdk = Flutter defaults; JVM target 17
- iOS: deployment target 15.0 (unchanged)
- Temporary IDs (branding not approved, D-12): `com.example.hanuunkaquraanka`; display name `hanuunkaquraanka` (Android) / `Hanuunkaquraanka` (iOS)

## 4. Project architecture (as built)

```
lib/
├── main.dart                         bootstrap: SharedPreferences → SettingsController → HanuunkaApp
├── app/
│   ├── app.dart                      MaterialApp: locale + delegates, theme mode, clamped text scale, routes
│   ├── app_scope.dart                InheritedWidget: SettingsController, AssetJsonLoader
│   └── routes.dart                   AppRoutes + onGenerateRoute + typed args (SurahRouteArgs, LanguageScreenMode)
├── core/
│   ├── constants/app_constants.dart  AppLanguage (so/ar/en), pref keys, asset paths, text-scale steps
│   ├── theme/app_theme.dart          PLACEHOLDER light/dark theme (Phase 4 replaces it)
│   ├── utils/text_scale.dart         system × user text scale, clamped 0.85–2.0
│   ├── localization/
│   │   ├── arb/app_{en,ar,so}.arb    23 UI strings each
│   │   ├── generated/                gen-l10n output (committed)
│   │   └── somali_fallback_localizations.dart
│   └── widgets/placeholder_scaffold.dart
├── data/
│   ├── models/app_settings.dart
│   ├── repositories/settings_repository.dart
│   └── services/asset_json_loader.dart
└── features/  splash · language · surah_list · surah_details · search · settings (screen + controller) · about
assets/data/setup_check.json          placeholder asset (no religious content)
assets/{fonts,icons,images}/.gitkeep  reserved
test/unit/  test/widget/  test/helpers/
integration_test/app_test.dart
```

**What works now (placeholder UI, real logic):**
- Splash loads a bundled JSON asset offline, then routes to Language Selection on first run or Home after that. If the asset fails to load, it shows an error state with Retry.
- Language Selection previews its own text in the highlighted language and saves the choice.
- Settings (language, theme, text size) persist and apply immediately. Arabic switches the whole app to RTL.
- Navigation: Home → Surah details (placeholder "Surah 1", no content) / Search / Settings → About.
- About runs the offline asset-loading check.

Notable decisions:
- **No state or DI package.** `ChangeNotifier` plus an `InheritedWidget`.
- **Somali fallback delegates.** Verified in the Flutter SDK source: `so` is absent from the Widgets, Material and Cupertino supported languages. The delegates give Somali English framework strings (tooltips etc.) and LTR. App strings are Somali.
- **`AssetJsonLoader` uses `loadString(cache: false)`.** Repositories will cache parsed data, so bundle caching would only double memory use. It also fixed a cross-test hang caused by cached futures.
- **Legacy `SharedPreferences` API** (still supported in 2.5.x) for simple test mocking. Revisit if the package deprecates it.
- **Somali and Arabic UI strings are provisional.** I wrote them; a native speaker must review them before release.

## 5. Dependencies

| Package | Version | Type | Purpose |
|---------|---------|------|---------|
| `flutter` | SDK | runtime | framework |
| `flutter_localizations` | SDK | runtime | framework localizations, RTL |
| `intl` | `any` (pinned by the SDK) | runtime | required by gen-l10n |
| `shared_preferences` | ^2.5.6 | runtime | local settings persistence (no network) |
| `flutter_test` | SDK | dev | unit and widget tests |
| `integration_test` | SDK | dev | on-device tests |
| `flutter_lints` | ^6.0.0 | dev | lint rules |

Removed: `cupertino_icons` (unused). Not introduced: Firebase, Supabase, backend, database, external APIs, auth, analytics, ads or tracking.

## 6. Build status

### 6.1 Android: debug APK ✅ (with workarounds)
- **Inside Claude's own shell, Gradle fails:** `java.io.IOException: Unable to establish loopback connection`. The same happens with `sdkmanager`, with or without the sandbox. The JVM cannot open a Unix-domain loopback socket in that process environment.
- **In the app's Terminal panel (a normal PowerShell)** Gradle works, after two fixes:
  1. That PowerShell's Flutter did not pick up the SDK/JDK config (`No Android SDK found`), so `ANDROID_HOME` and `JAVA_HOME` were set **for that session only**. Permanent fix (manual): `flutter config --android-sdk D:\android-toolchain\sdk --jdk-dir "D:\android-toolchain\jdk\jdk-17.0.21.0.2+1"` from PowerShell.
  2. Kotlin incremental compilation crashed: `this and base files have different roots: C:\Users\hp\AppData\Local\Pub\Cache\... and D:\hanuunka quraanka\...`. Fixed project-locally with `kotlin.incremental=false` in `android/gradle.properties`.
- Result: `√ Built build\app\outputs\flutter-apk\app-debug.apk` (157.6 MB, typical for a multi-ABI debug build; release will be far smaller).
- Release manifest: `android/app/src/main/AndroidManifest.xml` declares **no** `INTERNET` permission (only `src/debug` and `src/profile` do, for Flutter tooling). This was checked by reading the manifests; the merged release manifest has not been inspected because no release build was made.

### 6.2 Android: launch on device/emulator ❌ PENDING
- No AVD, no emulator package, no system image, and no device connected.
- Installing them failed: the `sdkmanager` loopback error in Claude's shell, then `Failed to connect to remote repository` from the Terminal panel, even though `flutter doctor` reports network resources as available. Java's network access to Google's SDK repository appears to be blocked (firewall, proxy or security software).
- **Not verified:** that the app starts without runtime errors on Android, and the integration test (`flutter test integration_test`).

### 6.3 iOS ❌ PENDING (environment)
- `ios/` structure is present and unchanged (Runner, deployment target 15.0, bundle ID `com.example.hanuunkaquraanka`).
- **No iOS build or simulator test was performed or claimed.** It needs macOS with Xcode and CocoaPods.

## 7. Analysis and tests (actual output)
- `dart format .` → `Formatted 31 files (0 changed)`
- `flutter analyze` → `No issues found!` (lints: flutter_lints + 13 stricter rules, `strict-casts`, `strict-raw-types`)
- `flutter test` → `All tests passed!` (17 tests):
  - unit: settings repository (defaults, invalid values, round-trip, controller), text-scale clamping, asset loading (success and missing file), ARB parity (keys, placeholders, descriptions)
  - widget: first-launch flow, returning Arabic user → RTL home, Somali fallback localizations, navigation through all screens, live language switch to RTL, no overflow at 2.0× system scale combined with the largest in-app size
- `flutter test integration_test` → **not run** (no device)

## 8. Outstanding issues and blockers

| # | Issue | Impact | Owner action |
|---|-------|--------|--------------|
| 1 | No emulator or device | Phase 2 "launches on device" criterion pending | Install an emulator via Android Studio → Device Manager, **or** connect an Android phone with USB debugging |
| 2 | Java cannot reach Google's SDK repository (`Failed to connect to remote repository`) | Can't install SDK packages from the command line | Check firewall/proxy/antivirus rules for `java.exe` / `D:\android-toolchain\jdk`, or use Android Studio's SDK Manager |
| 3 | Java loopback sockets fail inside Claude's shell | Claude must run Gradle builds via the Terminal panel | None required. Known limitation, documented in CLAUDE.md |
| 4 | Developer Mode off | Plugin symlink warning; may break future plugin builds | Settings → System → For developers → Developer Mode **On** |
| 5 | PowerShell Flutter has no SDK/JDK config | `flutter build` fails in a plain terminal | Run the `flutter config` command in §6.1 |
| 6 | No macOS | iOS unbuilt | Arrange a Mac or macOS CI before Phase 6 (R-06) |
| 7 | Branding/IDs (D-01, D-12), web/windows removal (D-02) | Temporary values in use | Decide before Phase 7 |
| 8 | Somali/Arabic UI strings unreviewed | Language quality | Native-speaker review |
| 9 | No commits yet | Work not yet saved in history | Approve a baseline commit |

## 9. Manual configuration required
1. Enable **Windows Developer Mode**.
2. Run once in PowerShell: `flutter config --android-sdk D:\android-toolchain\sdk --jdk-dir "D:\android-toolchain\jdk\jdk-17.0.21.0.2+1"`.
3. Provide an Android target: an AVD (Android Studio → Device Manager → API 36, x86_64, Google APIs) or a USB-debugging phone. Then run `flutter run` and `flutter test integration_test`.
4. (Later) a macOS machine with Xcode for iOS.
