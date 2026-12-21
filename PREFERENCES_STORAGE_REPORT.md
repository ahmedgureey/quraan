# Preferences Storage Report: Phase 16

## 1. Approach

- **Storage:** `shared_preferences`, the key-value store already approved in CLAUDE.md §4. It uses SharedPreferences on Android and NSUserDefaults on iOS.
- **No database:** no SQLite, Hive or Isar.
- **No backend:** no Firebase, Supabase, network or API.
- **Layers:**
  - `SettingsRepository` (`lib/data/repositories/settings_repository.dart`) reads and writes;
  - `SettingsController` (`lib/features/settings/settings_controller.dart`) holds the state (`ChangeNotifier`);
  - `AppSettings` is the immutable snapshot.
- **Startup:** `main()` awaits `SharedPreferences.getInstance()`, builds the controller (which loads the settings synchronously), then calls `runApp`. The first frame already has the saved language, theme and text size; nothing flickers.

## 2. Stored preferences

| Key | Type | Default | Valid values |
|-----|------|---------|--------------|
| `pref.v1.languageCode` | String | none (the first-run language screen chooses, starting from the device locale) | `so`, `ar`, `en` |
| `pref.v1.themeMode` | String | `system` | `system`, `light`, `dark` |
| `pref.v1.textScale` | double | `1.0` | 0.85, 1.0, 1.15, 1.3, 1.45, 1.6 |

The keys carry a version (`v1`), so a future format can migrate without reading old values the wrong way (DATA_MODEL.md §10).

## 3. Missing or invalid values

| Case | Result |
|------|--------|
| Key missing (first run) | Default |
| Unknown value (`fr`, `neon`, `9.0`) | Default |
| Text size between steps (`1.2`) | Default (1.0) |
| Wrong type (number for language, bool for theme, string for size) | Default. **Fixed in Phase 16**: before, the app threw while starting |
| Whole number for size (`1`) | Read as 1.0 |

## 4. Writes

- A change applies in memory immediately (UI updates), then is saved.
- If saving fails, the value is kept for this session and Settings shows the "could not be saved" message (`lastSaveFailed`).
- Each setting is saved separately, so changing the language never touches theme or size, and the other way round.
- **Reset** removes the theme and size keys and keeps the language.

## 5. Privacy

Only these three values are stored, on the device. Nothing is sent anywhere. `offline_guard_test.dart` checks that there is no network code, no network packages and no INTERNET permission in release Android builds.
