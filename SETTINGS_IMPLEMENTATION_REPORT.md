# Settings Implementation Report: Phase 16

Date: 2026-12-21. Settings and reading experience.

## 1. Starting point (audit)

Most of Phase 16 already existed from Phases 4 and 7:
- **Language:** three options (Af-Soomaali, العربية, English). The whole UI switches at once, and Arabic is RTL.
- **Theme:** System default, Light, Dark. Light and dark themes come from the design system, with AA contrast tested in `color_contrast_test.dart`.
- **Text size:** six steps (85–160 %), − and + buttons, a slider and a preview sentence.
- **Storage:** `SettingsRepository` uses `shared_preferences`. Settings load in `main()` before `runApp`, so the first frame already uses them.

These were kept. The audit found four gaps:

| Gap | Effect |
|-----|--------|
| The reading size multiplied **all** UI text | Titles, buttons, list rows and navigation grew with it, against the Phase 16 rule "do not enlarge navigation labels … or unrelated interface elements" |
| A stored value of the wrong type (e.g. text size saved as a string) | `getString`/`getDouble` throw, so the app could not start |
| "Reset settings" (D-09, REQUIREMENTS FR-T5, SCREEN_FLOW §2.6) was never built | A requirement was missing |
| A test tapped a row at the very bottom edge of the screen | It broke when the new row was added (test-only fix) |

## 2. What changed

**Reading size applies to reading content only** (`lib/core/widgets/reading_text_scale.dart`):
- The app-wide text scale follows **only the OS setting**, clamped to [0.85, 2.0].
- The reading size is passed down through a `ReadingScale` InheritedWidget.
- `ReadingTextScale` applies OS scale × reading size, clamped to 2.0. It is used in two places:
  - **Surah Details:** the Surah header, status notice, overview, commands and prohibitions;
  - **Settings:** the preview sentence, rendered at the chosen size.
- The app bar, the previous/next links, the Surah list, search and Settings keep the OS size.
- Icons are not affected.

**Type-safe preference reads** (`SettingsRepository._read<T>`): a value of another type is treated as missing and falls back to the default. A whole-number text size (`1`) is read as `1.0`.

**Reset settings:**
- New row at the end of the Reading section, with the icon `AppIcons.reset` (`restart_alt`).
- A confirmation dialog (`showAppConfirmDialog`) with Cancel and Reset.
- Reset restores **theme and text size**. The **language is kept**: resetting it would send the user back to the first-run language screen, and the prompt asks that changing one setting must not reset the others. If the owner wants the language reset too, this is a one-line change.
- New strings in all three ARB files: `settingsReset`, `resetSettingsTitle`, `resetSettingsMessage`, `resetAction`.

## 3. Settings screen

The sections were already in place:
1. Language
2. Appearance
3. Reading: text size row with the current %, the control, the preview, and now Reset
4. App information

No new decorations. Spacing, typography and components come from the design system.

## 4. Requirement check

| # | Criterion | Status |
|---|-----------|--------|
| 1 | All three languages selectable | Yes (tests) |
| 2 | Language persists after restart | Yes (restart test) |
| 3 | Light, Dark, System default work | Yes (tests, System follows the device brightness) |
| 4 | Theme persists | Yes (restart test) |
| 5 | Reading size adjustable | Yes (buttons, slider, preview) |
| 6 | Size persists | Yes (restart test) |
| 7 | Arabic RTL | Yes (Settings, list and details tested) |
| 8 | Local storage only | Yes (`shared_preferences`; no database, backend or API) |
| 9 | Existing functionality intact | Yes (whole suite passes) |
| 10 | Tests pass | Yes (see SETTINGS_TEST_REPORT.md) |

## 5. Not done / open

- No on-device run (no Android device or emulator; Windows desktop needs Developer Mode).
- The settings UI was not checked with a real screen reader (TalkBack or VoiceOver). Semantics (`selected`, `inMutuallyExclusiveGroup`, tooltips, the slider value) were already in place and are covered by component tests.
- Whether Reset should also reset the language is an owner decision (see §2).
