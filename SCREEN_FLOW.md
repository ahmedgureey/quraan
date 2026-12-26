# SCREEN_FLOW — Hanuun Quraan

> Status: **Phase 1 draft — awaiting owner approval.** Visual design is **not** final. This document defines structure, behaviour and states only.

## 1. Navigation map

```
                ┌──────────────┐
  App launch ──►│    Splash    │
                └──────┬───────┘
          first launch │            returning user
          (no language │  (language saved)
           saved)      ▼                 │
         ┌──────────────────┐            │
         │ Language Select  │            │
         └────────┬─────────┘            │
                  │ confirm              │
                  ▼                      ▼
         ┌──────────────────────────────────┐
         │          Surah List (home)        │◄───────────────┐
         └───┬───────────────┬──────────┬───┘                │
             │ tap row       │ search   │ settings           │ back
             ▼               ▼          ▼                    │
     ┌───────────────┐ ┌──────────┐ ┌──────────┐             │
     │ Surah Details │◄┤  Search  │ │ Settings ├──► Language Select (change mode)
     │  (n ⇄ n±1)    │ └──────────┘ └────┬─────┘             │
     └───────────────┘                   │ about             │
                                         ▼                   │
                                    ┌──────────┐             │
                                    │  About   ├─────────────┘
                                    └──────────┘
```

- **Navigation approach:** Flutter `Navigator` with a central `onGenerateRoute` (no routing package). Routes are typed through a small `AppRoute` sealed class or route-name constants with typed arguments.
- **Home** is the Surah List. Splash is replaced (`pushReplacement`) so the user can't navigate back to it. (The first-run Language Selection was removed at the owner's request, 2026-12-23.)
- **Back behaviour:** the Android system back and the iOS edge swipe both follow the stack. In RTL the iOS back swipe comes from the right edge (handled automatically by `Directionality`).
- **Deep links:** none (out of scope).

### Route table

| Route | Arguments | Entry from | Replace? |
|-------|-----------|------------|----------|
| `/splash` | — | app start | — |
| `/surahs` | — | Splash | — |
| `/surah` | `number: int`, `focusItemId: String?` | List, Search, prev/next | prev/next: replace current |
| `/search` | — | List | — |
| `/settings` | — | List | — |
| `/about` | — | Settings | — |
| `/topic` | `id: String` | Search | — |
| `/library` | — | List | — |
| `/note` | `number: int` | Details, Library (Notes) | — |
| `/backup` | — | Library (when data could not be read) | — |

## 2. Screens

### 2.1 Splash
**Responsibility:** start the app and decide where to go. No content is shown.
- A native launch screen (Android `launch_background` / Android 12 SplashScreen API, iOS `LaunchScreen.storyboard`) shows the app mark on the theme background. Set up manually, with no splash package.
- In Flutter: initialise `SharedPreferences`, load settings, and load `assets/data/index.json` (small). Start building the search index in the background, but don't wait for it.
- Shows the logo, the app name and one line. Minimum display: 3 s on the first run so it can be read, none later. Maximum: if init takes more than 5 s, show an error state.
- **Routing:** always `/surahs`. On the first run the device's language (Somali if unsupported) is saved first; Settings changes it.
- **Error state:** "The app content could not be loaded. Please reinstall the app." with a Retry button. This covers a corrupt or missing asset, which should be impossible after a validated build. The error is localized using the device locale or English.

### 2.2 Language Selection (removed)
> Removed at the owner's request on 2026-12-23; the language is chosen in Settings. The text below is the original design.

**Responsibility:** choose the interface and content language.
- Three large, equally weighted options, each written **in its own language and script**: "Af-Soomaali", "العربية", "English".
- Preselection follows FR-L2. Selecting an option previews the screen's own texts and direction in that language immediately.
- "Continue" (firstRun) or "Save" (change mode) saves the choice and navigates on.
- **Accessibility:** each option is a radio item with `Semantics(selected:)` and its language tag, so the screen reader pronounces it in the correct language where the platform supports that.
- **Error state:** if preferences fail to save, continue with the choice in memory and show a non-blocking notice that it may not be remembered.

### 2.3 Surah List (Home)
**Responsibility:** browse all 114 Surahs and act as the main hub.
- App bar: title, Reminder (a bell that shows one short reminder at once), My library, Search and Settings actions. Header: "Continue reading" and the heading "Open a Surah" (text only).
- A `ListView.builder` (lazy) with 114 rows. Each row shows the number badge, localized name, Arabic name (always shown, in the Arabic font), and a secondary line with revelation type and ayah count (D-07).
- Tap → `/surah?number=n`.
- Scroll position is kept when returning from details.
- When the app opens, and when the reader comes back to this screen after 10 minutes or more, a dialog shows one short reminder with its Surah and verse numbers. It closes with the X at the top; it can also turn on the daily reminder (owner's request, 2026-12-23).
- **Loading state:** a skeleton list while `index.json` parses (usually instant).
- **Empty state:** not reachable in a valid build. Defensively it shows "No Surahs available", logged in debug only.
- **Dev-build state:** rows whose content isn't loaded or approved show a "In preparation" chip (the UNVERIFIED banner was removed, D-18).

### 2.4 Surah Details
**Responsibility:** present one Surah's teachings clearly, in this order.
1. **Header**: number, localized name, Arabic name, metadata (revelation type, ayah count).
2. **Overview** section: paragraph(s) of summary text, with an optional "Sources" expander listing Tafsir references.
   - **Introduction** and **Key themes** (Phase 26) follow the overview.
3. **Commands** section: a heading with a count ("Commands · 6"), then a numbered list of items.
4. **Prohibitions** section: same structure as Commands.
   - **Lessons**, **Revelation context** (with a grade, or a sentence that none is available) and **Related Surahs** (a button opens the Surah) follow (Phase 26).
5. **Sources & review** footer: the Tafsir sources used for this Surah and its review status. In production that is always "Reviewed"; the review date is optional (decision).
6. **My note** (Phase 24): a button that opens the reader's own note ("Add a note" or "Edit note"). The note's text is no longer shown on the Surah page (owner's request, 2026-12-23); it is read on its own page and in My library.
7. **Prev / Next** Surah controls (D-08) with number and name. At Surah 1 and 114 the missing direction is hidden.

**Focus mode** (Phase 25, called "Full screen" in the UI) hides the app bar and My note; a bar with Back, reading options and Exit returns on scrolling up or tapping. "Back to top" appears after more than a screen.

App bar: favorite, bookmark, and a menu with Reading options, Full screen, Share and the three languages (the one in use has a tick; the page changes in place). The note opens from the button at the end of the page (its menu entry was removed at the owner's request, 2026-12-23). The page opens where the reader stopped, unless a search result asks for a teaching.

**Item anatomy (command or prohibition):**
```
[ 1 ]  Item text (localized, 1–3 sentences)
       ◉ Explicit  |  ◇ Derived from Tafsir        ← badge: icon + text, not colour alone
       Āyah 4 · Āyāt 10–12                         ← verse numbers only, never verse text
       ▸ Sources: Tafsir al-Sa'di; Ibn Kathir      ← expandable
```

- A short legend or info sheet (an "i" button) explains "Explicit" vs "Derived".
- The section navigator (sticky chips or tabs: Overview · Commands · Prohibitions) is a UI decision for Phase 4. Either way the content stays one continuous scroll for easy reading.
- `focusItemId` (from search) scrolls to that item and briefly highlights it.
- **Empty section:** localized text, e.g. "This Surah does not contain explicit prohibitions among its key teachings." The exact wording comes from the content team, not invented in code. It's stored per Surah as `emptyNote` or as a generic l10n string.
- **Loading state:** a header skeleton plus section placeholders.
- **Error state** (file fails to parse, or language missing in a dev build): "This Surah's content could not be displayed." with Back. Never partial or garbled text.
- **Unapproved (dev only):** a red banner at the top showing the status value.

### 2.5 Search
**Responsibility:** find Surahs and teachings.
- A search field with a clear button. It takes no focus by itself (2026-12-26), so the keyboard does not cover the topics. Input is debounced (~200 ms).
- **Empty query:** the 25 topics as tiles, two in a row on a phone (one at very large text). A tap opens §2.11. When the build may not show topics: a hint. No history (it would need storage, and it isn't in scope).
- **Index not ready:** a small progress indicator. Typing is still allowed, and name/number matches work right away because `index.json` is already loaded.
- **Results:** two sections.
  - *Surahs*: number, names, and which field matched.
  - *Teachings*: item text with the match highlighted, the Surah name, and the section (Overview, Command or Prohibition).
- **No results:** "No results for “…”" plus tips. The query is shown inside a bidi isolate.
- Tapping a Surah result → `/surah?number=n`. Tapping a teaching → `/surah?number=n&focusItemId=…`.

### 2.6 Settings
**Responsibility:** user preferences.
- Language: the three options, applied at once.
- Theme: System, Light, Dark side by side.
- Text size: smaller/larger buttons with fixed steps and a live preview line rendered in the current language.
- Reset to defaults (with confirmation dialog) (D-09): theme, text size and reading options; the language is kept.
- Reading options (Phase 25): line spacing, Arabic font. The same controls open over a Surah. Focus mode is in the Surah menu.
- Reset reading progress (with confirmation): last opened Surah and place in every Surah.
- Contact: the owner's WhatsApp number and email; a tap opens WhatsApp or the email app, or copies the text if there is none (owner's request, 2026-12-23).
- Daily reminder: off, or the chosen time. A tap opens the time picker; when it is on, it offers another time or turning it off.
- About → `/about`, with the app version.
- The whole page fits a 360x800 phone without scrolling at normal text size (in Arabic, 412x915).
- **Error state:** if saving fails, keep the in-memory value and show a SnackBar warning.

### 2.7 About
**Responsibility:** transparency and trust.
- App purpose and short usage guide.
- **Sources**: the four Tafsir works with edition details (from `sources.json`).
- Review policy: removed at the owner's request (2026-12-23).
- **Disclaimer.**
- **Privacy**: "This app works entirely offline and collects no data."
- Versions: app `x.y.z+b`, content `contentVersion`, schema `schemaVersion`.
- ~~Open-source licenses → `showLicensePage`~~ (removed at the owner's request, 2026-12-23).

### 2.8 My library (Phase 24)
Four tabs: Favorites (Surah order), Bookmarks and Recently viewed (newest first), Notes. A row opens the Surah (a note row opens the note). Remove buttons offer Undo; clearing the history asks first. Every tab has an empty state.

### 2.9 Note editor (Phase 24)
Plain text, any language, direction follows the text, up to 5,000 characters. Save, delete (confirmed), and a warning before leaving with unsaved text. If saving fails the text stays on screen.

### 2.10 Backup and restore (Phase 27)
Save a backup file, or open one: the file is checked, a summary is shown, then the reader adds it to the present data or replaces the data (confirmed). If saved data could not be read, a notice lets the reader copy or delete it. Errors say that nothing was changed.

### 2.11 Topic (2026-12-26)
The teachings of one topic from all Surahs, in Surah order: title, Surah and verse numbers. A tap opens the teaching in its Surah; Back returns to the same place. If a Surah file could not be read, a notice says that part is missing.

## 3. User journeys

### J1 — First launch (Somali user)
1. Install → open → native splash → Flutter splash initialises (< 1 s).
2. No saved language → the logo, name and one line for 3 s; Somali is saved (device locale `so`, or the fallback).
3. Surah List in Somali, LTR.

### J2 — Read a Surah
1. Surah List → scroll → tap "Al-Baqarah".
2. Details: read the Overview → scroll to Commands → expand Sources on item 3 → see Ibn Kathir reference.
3. Tap Next → Āl ʿImrān (replaces the route, so Back returns to the list).

### J3 — Search for a topic (Arabic user)
1. Surah List (RTL) → Search → type "الربا" (with or without diacritics).
2. Teachings results appear across Surahs → tap one → Details scrolls to that prohibition, highlighted.

### J4 — Change language and text size
1. Settings → Language → English → Save → the whole app switches to LTR English immediately.
2. Text size slider → 140 % → the preview updates → go back → the list and details reflow with no overflow.

### J5 — Returning user, offline
1. Airplane mode on → open app → splash → directly to the Surah List in the saved language and theme. Everything works.

### J6 — Accessibility (screen reader)
1. TalkBack/VoiceOver reads the language options in their own languages → select → list rows read "Surah 2, Al-Baqarah, البقرة, Madani, 286 ayāt" → details headings are marked as headers for rotor/heading navigation → badges read "Explicit command" or "Derived from Tafsir".

## 4. Cross-cutting accessibility requirements
- All section titles use `Semantics(header: true)`.
- Badges and icons have text labels. Decorative images are excluded from semantics.
- Focus order follows reading order and mirrors in RTL.
- Minimum 48 dp targets. Visible focus indicators for keyboard/switch access.
- Text scale: UI text follows the system `TextScaler`, clamped to [0.85, 2.0]. Reading content (Surah Details content, the Settings preview) multiplies it by the user's in-app factor, clamped to 2.0 overall (Phase 16). Layouts must be tested at the clamp limits.
- Contrast: AA (4.5:1 body, 3:1 large text and UI components) in both themes.
- No information is conveyed by colour alone. No auto-playing motion. Animations respect `MediaQuery.disableAnimations`.

## 5. Global states summary

| State | Where | Behaviour |
|-------|-------|-----------|
| Loading | Splash, List (first frame), Details, Search index | Skeleton or small indicator. Never block the UI for more than 300 ms without feedback. |
| Empty | Search (no query / no results), Details section with 0 items | Localized explanatory text |
| Error | Splash (content load), Details (parse/missing), preference save | Localized message plus a recovery action (Retry/Back). No stack traces in release. |
| Unverified (dev only) | Every content screen | Persistent red banner. Impossible in release (FR-V2/V4). |
