# Design System Refinement Report: Phase 17

Date: 2026-12-21. Follows UI_UX_AUDIT_REPORT.md.

**No change to:** colours, fonts, the type scale, the data model or religious content. No new dependency.

## 1. New tokens

| Token | Value | Replaces |
|-------|-------|----------|
| `AppTypography.rowTitle` | UI font 17 / 500 / 1.3 | `surahName.copyWith(fontWeight: w500)` in the app-bar theme and settings rows |
| `AppTypography.surahTitleArabic` | Naskh 26 / 600 / 1.4 | `surahNameArabic.copyWith(fontSize: 26)` in the Details header |
| `AppTypography.teachingTitle` | `teaching` at 600 | `teaching.copyWith(fontWeight: w600)` |
| `AppLayout.surahHeaderBadgeSize` | 56 | Literal `56` (Details badge, tests) |
| `AppLayout.teachingIndexWidth` | 28 | Literal `28` |
| `AppLayout.headingRule` | 32 × 2 | Literal sizes of the gold rule under section headings |

Rule start offset is now `AppIconSize.lg + AppSpacing.sm` (was `36`). Other literal `2`/`4` gaps now use `AppSpacing.xxs`.

There are still no hard-coded colours in screens or components.

## 2. Component changes

| Component | Change | Why |
|-----------|--------|-----|
| `TeachingItem` | Index and text aligned on the **alphabetic baseline** (was a fixed 3 px top offset) | A1: the number now sits on the title's first line in Arabic, Somali and English |
| `AppSecondaryButton` | New `iconAtEnd` option | A5: Previous and Next use one component; the Next arrow is on the end side and mirrors in RTL |
| `ThemeModeSelector` | The selected option gets the same filled `selected` background and `onSelected` text as `LanguageOptionTile`; padding matches | A4: one selected style for every pick-one control |
| `AppTopBar` | With an empty title it builds no title or header node | Needed for A2; avoids an empty heading for screen readers |
| Surah Details | The app-bar title and its hairline appear only after the header (which shows the name) scrolls away | A2: the name is never shown twice |
| Search hint (Somali) | "Magaca ama lambarka suuradda" (was "Ku raadi magaca ama lambarka suuradda"). `hintMaxLines: 2` kept for large text | A3: one line on a normal phone |

## 3. Design decisions

- **Baseline over offsets.** Mixed scripts have very different line heights, so any element sitting next to text aligns on the baseline, not with pixel nudges.
- **One selected style.** Filled `selected` background, `onSelected` text and a check icon. This covers language tiles, theme options and the explicit-teaching badge fill.
- **Title once.** A screen shows its main title once. Long screens bring it back in the app bar only when the header is out of view, with no animation.
- **Tokens before overrides.** A weight or size that is needed in more than one place becomes a token. A `copyWith` is used only for state, such as colour when selected or disabled.

## 4. Screenshots

`tool/screenshots/capture_screens_test.dart` renders the main screens with the real bundled fonts:

```
flutter test tool/screenshots/capture_screens_test.dart --update-goldens
```

The output is 36 PNGs in `docs/screenshots/phase17/`:
- Somali: all screens, light and dark;
- Arabic and English: list, details (top and teachings) and search, light and dark;
- the first-run language screen, light and dark.

The tool is not part of `flutter test`. Shadows are off in Flutter's test renderer; the design is flat, so this has no visible effect.

## 5. DESIGN_SYSTEM.md

Updated: type-scale rows for the new styles, layout tokens, and the "one selected style" and baseline rules.
