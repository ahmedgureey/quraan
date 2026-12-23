# Backup and Restore Report: Phase 27

Date: 2026-12-23

## 1. What it does

Optional and started only by the reader. The row in Settings was removed at the owner's request on 2026-12-23: the screen now opens only from My library, when saved data could not be read.

| Included | Not included |
|----------|--------------|
| Favorites, bookmarks, recently viewed, reading positions, last Surah, notes, preferences | Surah content of any kind, unreadable (damaged) data |

- **Save:** one JSON file, `hanuunka-quraanka-YYYY-MM-DD.json`. The reader chooses the place in the system's own file screen. No permission and no new package.
- **Restore:** the file is read and checked first, then a summary is shown (date, counts, how many notes differ). Nothing changes until the reader chooses:

| Choice | Effect |
|--------|--------|
| **Add** | Adds what is missing here. Existing notes, positions and settings stay. Doing it twice changes nothing more |
| **Replace my data** | Asks again, then replaces lists, positions, notes and settings with those in the file |

## 2. Safety

- A file is refused as a whole if it is not a backup, is from a newer version, is incomplete or altered (checksum), is larger than 20 MB, or has any invalid value, unknown field or religious content. The message says that nothing was changed.
- If a value cannot be stored during a restore, the earlier data and settings are put back, and the reader is told.
- The app has no internet permission and uploads nothing. **The file is not encrypted**; the screen and PRIVACY_POLICY.md say so.
- Android's file screen is asked for places on the device only. iOS has no such option: the reader may choose iCloud Drive there.
- The checksum finds damage, not deliberate forgery. A forged file still has to pass every value check.

## 3. Tests

`test/unit/user_backup_test.dart`: round trip, files cut off at many lengths, changed text, invalid values, merge, replace, and a storage failure at seven points of a restore, each ending with the earlier data. `test/widget/backup_screen_test.dart`: save, cancel, errors, summary, add, replace, keyboard, three languages, small screens at 2.0×. `offline_mode_test.dart`: with no network.

These use a **stand-in for the native file screen**.

## 4. Not tested

- The Android code compiles (debug and release builds) but **has never been run**: no phone or emulator.
- The iOS code has **not been compiled**.
- Before release, on both systems: save, cancel, restore, a wrong file, and a file from the other system.
