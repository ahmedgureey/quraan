# Reading Experience Report (Phase 25)

Date: 2026-12-23. No religious content changed. No package was added.

## Features

| Feature | Behaviour |
|---------|-----------|
| **Reading options** | One set of controls in Settings → Reading and in a sheet on every Surah (menu → Reading options, or the text icon in focus mode). The sheet leaves the text above it visible and undimmed, so each change is seen at once. |
| **Focus mode** | Turned on in the Surah menu (its switch in the options was removed on 2026-12-23). Hides the app bar (favorite, bookmark, menu) and the personal note. Keeps the Surah, its references, previous/next and the "not approved" notice, which is never hidden (that notice was removed from the app at the owner's request, 2026-12-23). A bar with Back, reading options and Exit goes away while scrolling down and returns on scrolling up or tapping. Escape exits. Switching does not move the text. |
| **Line spacing** | 90, 100 (default), 115, 130, 150% of the designed line height. Applies to reading text only. |
| **Arabic font** | Noto Naskh Arabic (default), Amiri, Scheherazade New, Noto Sans Arabic. All bundled (ARABIC_FONT_AUDIT.md). |
| **Text width** | Removed at the owner's request on 2026-12-23. It was: Narrow 520, Standard 640 (default), Wide 720 dp at most. On phones, where no limit is reached, the side margin changes instead: 32, 16, 8 dp. |
| **Keep screen on** | Removed at the owner's request on 2026-12-23. |
| **Back to top** | Appears after more than one screen, when the reader scrolls up or reaches the end. A short smooth movement; a direct jump when the device asks for less motion. |

Changing size, spacing, font or width, or turning the phone, keeps the reader's place on the page.

## Screen lifecycle (removed)

Keeping the screen on was removed with its switch on 2026-12-23. What follows describes how it worked.

`KeepScreenAwake` (`lib/features/surah_details/keep_screen_awake.dart`) asks the device to stay on only while the option is on, the Surah page is not covered by another page, and the app is in the foreground. It lets go when the page closes, when the note editor covers it and when the app goes to the background, and asks again on return. A menu or the options sheet does not interrupt it. If the device cannot do it, the reader is told.

The native side is our own channel `hanuunkaquraanka/screen`: Android `FLAG_KEEP_SCREEN_ON` (no permission, no wake lock), iOS `isIdleTimerDisabled`.

## Storage

Five new `shared_preferences` keys: `pref.v1.arabicFont`, `lineHeight`, `readingWidth` (no longer used since 2026-12-23), `focusMode`, `keepAwake` (also no longer used) (DATA_MODEL.md §10). A damaged value falls back to its default without affecting the others. "Reset settings" restores them too. PRIVACY_POLICY.md lists them.

## Decisions

- The system status bar stays visible in focus mode, so the clock and battery remain in reach and no system setting needs restoring.
- Back in focus mode leaves the Surah as usual; focus mode is a saved preference and stays on for the next one.
- `ThemeData` is still cached per language and brightness. Reading styles come from a small inherited widget (`ReadingTypography`), so changing them does not animate or rebuild the theme.

## Limits

See READING_TEST_REPORT.md. The new Somali and Arabic interface texts were written by AI and need a native speaker's review. Web is not a supported target.
