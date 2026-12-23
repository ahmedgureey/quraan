# User Features Report: Phase 24

Date: 2026-12-22. Phase 24 was authorized directly by the owner; Phase 23 was not done.

## What was added

| Feature | How it works |
|---------|--------------|
| Favorites | Heart in the app bar of a Surah. Listed in **My library** in Surah order. Remove in either place, with Undo in the library. |
| Bookmarks | Bookmark icon in the app bar of a Surah. Listed newest first; a tap opens the Surah. Same removal and Undo. |
| Recently viewed | Every opened Surah goes to the top of the list, once. Limit: 20. "Clear history" asks first. |
| Reading progress | "Continue reading" (existing) remembers the last Surah. New: each Surah reopens at the place where reading stopped. |
| Reset | Settings → "Reset reading progress" clears both, after confirmation. Favorites, bookmarks and notes stay. |
| Personal notes | One plain-text note per Surah, up to 5,000 characters, in any language; direction follows the text. Opened from a button after the content; its text is shown on the note's page and in My library (until 2026-12-23 also on the Surah page). Deleting and leaving with unsaved text both ask first. |
| Share Surah | Menu on a Surah. The reader picks overview, commands or prohibitions, then the device's share screen opens. |
| Previous / next | The buttons now show number and name ("113. Al-Falaq"). None before 1 or after 114. The language is kept. |
| Random Surah | Button on the Surah list. All 114 are equally likely; a repeat is possible. |

Screenshots: `docs/screenshots/phase24/`.

## Reading position

The app stores which block of the page (section, overview text or teaching) is at the top of the screen and how far into it, not a pixel offset. It therefore survives a change of text size or screen width. The page opens at the start if the Surah was read to the very end, and a teaching opened from Search takes priority.

## Sharing: currently blocked for every Surah

Sharing requires a `verified` Surah **and** an `approved` translation in the current language. This holds in every build, including development builds that display drafts. **No Surah meets this today** (all 114 are AI-assisted drafts), so the menu item explains that the summary cannot be shared yet. It will work per Surah and language once a qualified reviewer approves them.

Shared text is the app's text word for word, with Surah number and name, verse numbers, the explicit/derived label, the sources and the app's disclaimer. Notes are never included.

No package was added. Android uses `ACTION_SEND` (`MainActivity.kt`), iOS uses `UIActivityViewController` (`AppDelegate.swift`). Where there is no share screen, the text is copied and the reader is told.

## Code

- `lib/data/repositories/user_data_repository.dart`, `lib/features/library/` (controller, library, note editor, messages)
- `lib/features/surah_details/surah_share.dart`, `lib/data/services/share_service.dart`
- Position, actions and note block in `surah_details_screen.dart`; random button in `surah_list_screen.dart`

No file in `assets/` or `content/` changed.

## Open points

1. Not tried on a phone. The Android code compiles (debug APK built); the share screen itself has not been seen.
2. The iOS code has **not been compiled** (no Mac).
3. The new Somali and Arabic interface texts were written by AI and need a native reader.
