# Hanuunka Quraanka

Offline Android/iOS app summarising the key teachings (overview, commands, prohibitions) of the 114 Surahs of the Holy Quran in **Somali, Arabic and English**.

> Status: **Phase 5 (offline data architecture)**. Screens read bundled JSON sample data (placeholder text). No religious content is included yet.
> Project documents: [REQUIREMENTS](REQUIREMENTS.md) · [SCREEN_FLOW](SCREEN_FLOW.md) · [DATA_MODEL](DATA_MODEL.md) · [ROADMAP](ROADMAP.md) · [CLAUDE](CLAUDE.md) · [PROJECT_SETUP_REPORT](PROJECT_SETUP_REPORT.md)

## Principles
- Fully offline: no backend, database, Firebase/Supabase, external APIs, accounts, ads, analytics or tracking.
- Content comes from bundled JSON. Settings are stored with `shared_preferences`.
- No Quranic verse text is displayed (verse numbers only). Religious content ships only after scholarly verification.

## Requirements
- Flutter **3.47.7** (stable), Dart **3.13.5**
- Android SDK (platform 36+, build-tools 36), JDK 17
- iOS builds: macOS with Xcode and CocoaPods (not possible on Windows)

## Setup
```powershell
flutter pub get
```
`flutter pub get` also generates the localization classes from `lib/core/localization/arb/` (`generate: true` in `pubspec.yaml`).

### Windows notes
- **Enable Developer Mode** (Settings → System → For developers). Flutter needs symlink support for plugins.
- If `flutter` reports "No Android SDK found" in PowerShell, either point Flutter at the SDK once:
  ```powershell
  flutter config --android-sdk D:\android-toolchain\sdk --jdk-dir "D:\android-toolchain\jdk\jdk-17.0.21.0.2+1"
  ```
  or set `ANDROID_HOME` / `JAVA_HOME` for the session.
- `android/gradle.properties` sets `kotlin.incremental=false`. This works around a Kotlin bug when the pub cache and the project are on different drives.

## Run
```powershell
flutter run
```

## Quality checks
```powershell
dart format .
```
```powershell
flutter analyze
```
```powershell
flutter test
```
```powershell
dart run scripts/validate_content.dart
```
```powershell
dart run scripts/validate_content.dart --production
```
(Content validation: development mode allows labelled placeholder data; production mode is the release gate. See DATA_MODEL.md §7.)

```powershell
flutter test integration_test
```
(The integration test needs a running emulator or device.)

## Build
```powershell
flutter build apk --debug
```
Release signing is not configured yet (Phase 7). Never commit keystores, `key.properties` or other credentials.

## Project structure
```
lib/
  main.dart          bootstrap (prefs → controller → app)
  app/               root widget, routes, AppScope (dependency access)
  core/              constants, theme (placeholder), utils, localization (ARB + Somali fallback), shared widgets
  data/              pure-Dart models + validator, LocalJsonService, repositories
  features/          splash, language, surah_list, surah_details, search, settings, about
assets/data/         bundled content: metadata.json, surah_index.json, surahs/NNN.json (4 sample Surahs)
assets/fonts/        bundled Inter + Noto Arabic fonts and OFL licenses
assets/icons|images/ reserved
test/                unit + widget tests
integration_test/    on-device launch test
```
