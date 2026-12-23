# UI/UX Audit Report: Phase 17

Date: 2026-12-21.

**What was checked:**
- every screen (splash, language, Surah list, Surah details, search, settings, about);
- light and dark themes;
- Somali, Arabic and English;
- at 375 dp in the browser (web release build) and at 393 dp with the real fonts (`tool/screenshots/`).

**Approach.** Only problems that were actually seen were fixed. Nothing was redesigned for its own sake.

## 1. Overall finding

The design system from Phase 3 (DESIGN_SYSTEM.md) is already applied consistently:
- semantic colour tokens, with AA contrast tested in both themes;
- one type scale per language;
- spacing, radius and icon tokens;
- flat surfaces with no gradients or heavy shadows;
- one ornament (the eight-pointed star around Surah numbers).

The dark theme uses a deep charcoal-green (`#0E1512`), not pure black.

A scan of `lib/features` and `lib/core/widgets` found no hard-coded colours. It found only a handful of literal sizes, listed in §2.

## 2. Problems found

| # | Screen | Problem | Severity |
|---|--------|---------|----------|
| A1 | Surah Details (Arabic) | The teaching number «1.» floated above the first line of the title. The number was placed with a fixed 3 px top offset, but Naskh lines are much taller than Latin ones | High: looks broken in Arabic |
| A2 | Surah Details | The Surah name appeared twice at the top: in the app bar and in the page header directly under it | Medium: clutter |
| A3 | Search (Somali) | The hint "Ku raadi magaca ama lambarka suuradda" wrapped onto two lines in the search field on a 375 dp phone | Medium: looks unfinished |
| A4 | Settings | Two styles for the same "pick one" control: language options were tiles with a filled selected state, while theme options were plain rows where only the radio icon changed | Medium: inconsistent selected state |
| A5 | Surah Details | The "Next Surah" button was built by hand (`OutlinedButton` + `Row`), while "Previous" used the shared `AppSecondaryButton` | Low: duplicated component |
| A6 | Several | Typography overridden in place instead of tokens: `fontSize: 26` (Details Arabic name), `copyWith(fontWeight: w500/w600)` in the app bar, settings rows, teaching titles and About, and literal sizes (`56`, `28`, `32×2`, `36`, `2`, `4`) | Low: drift risk |

## 3. Checked and left as is

| Area | Why unchanged |
|------|---------------|
| Splash | Centred mark, name and tagline, a 400 ms fade-in, no delay. Already minimal |
| Language screen | Clear tiles in each language's own script, a filled selected state, one primary button |
| Surah list | Badge, name, Arabic name, metadata and chevron with hairline dividers; easy to scan. No cards (design rule; changed in the redesign, §5) |
| Content notices | The gold-bordered draft notice is required while content is unreviewed (removed at the owner's request, 2026-12-23) |
| Reading text | Already within readable limits: 17 px Latin at line height 1.6, 19 px Naskh at 1.9, maximum width 640 |
| Explicit/derived badges | Icon, text and fill style, so meaning never depends on colour alone |
| About | Clean sections with headings and icons; no decoration |
| "Show references" under every teaching | Needed per item: each teaching has its own sources |

A watermark seemed to sit over the Surah list in the browser. It was the splash cross-fade caught mid-animation: the browser pane was hidden, which slows animations. It is not a bug.

## 4. Fixes

See DESIGN_SYSTEM_REFINEMENT_REPORT.md: A1–A6 are fixed.

## 5. Redesign (2026-12-23)

The owner asked for a more professional look on every screen. The palette, fonts, texts and navigation are unchanged.

| Screen | Change |
|--------|--------|
| Splash, language, about | Brand mark filled in emerald; language options and the feature list on white cards |
| Surah list | "Continue reading" on an emerald panel; "Open a random Surah" as a tonal button; each Surah on its own card with a filled star |
| Surah page | Header on an emerald panel; section headings with an icon tile; teachings, introduction, related Surahs and the reader's note on cards; overview text still on the page |
| Reading options, settings | One card per setting or group, icon tiles, hairlines between rows |
| Search, library | Result cards; outlined search field; the selected tab is a pill |
| Backup, note, menus, empty and error states | Same cards, outlined inputs, rounded menus, icon in a circle |

Reviewed in screenshots (docs/screenshots/phase17, 18, 24, 25, 26): three languages, light and dark, phone, 320 dp at 2.0× text, landscape and tablet. Not reviewed on a real device.
