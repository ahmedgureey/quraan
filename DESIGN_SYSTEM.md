# DESIGN_SYSTEM — Hanunka Quranka

> Status: **Phase 3: implemented; refined in Phase 17 (DESIGN_SYSTEM_REFINEMENT_REPORT.md).** Last updated: 2026-12-21.
> Source of truth in code: `lib/core/theme/` (tokens and themes) and `lib/core/widgets/` (components).
> Live preview: **Settings → "Design system (DEV ONLY)"** in debug/profile builds.

## 1. Visual identity principles

1. **Content first.** The teachings are the interface. Chrome is quiet: flat surfaces, no shadows, no gradients.
2. **Calm and timeless.** Deep emerald, sage and warm off-white, with gold used sparingly as a highlight. No trend effects.
3. **One restrained motif.** A thin eight-pointed star outline (two overlapping squares) frames the Surah number, and shows faintly in the corner of the emerald `HeroPanel`. It is the only Islamic ornament. There are no background patterns.
4. **Separate items on cards, long text on the page** (redesign of 2026-12-23). A Surah row, a teaching or a group of settings sits on one `AppCard`: white surface, 16 px corners, hairline edge, no shadow. Overview paragraphs stay on the page background. Sections are separated by headings with an icon tile and by whitespace.
5. **One emerald panel per screen at most** (`HeroPanel`): the Surah's header, or "Continue reading" on the list.
6. **Meaning never by colour alone.** Every semantic distinction (explicit vs derived, section type, selected state) also has an icon and/or text.
7. **Readable by everyone.** Generous sizes and line heights, AA contrast, adjustable text up to 2× without broken layouts, full RTL.

## 2. Colour palette

All values are defined once in `lib/core/theme/app_colors.dart` (`AppPalette` raw values → `AppColors` semantic `ThemeExtension` and the `ColorScheme`). **Screens never use hex values or `AppPalette` directly.** They use `Theme.of(context).colorScheme` or `context.colors`.

### 2.1 Semantic tokens

| Token | Light | Dark | Use |
|-------|-------|------|-----|
| `primary` | `#0E5A48` deep emerald | `#7DD3B4` | Primary actions, active icons, links |
| `onPrimary` | `#FFFFFF` | `#00382A` | Text/icons on primary |
| `primaryContainer` / `selected` | `#D6E9E0` | `#134A3C` | Selected rows, explicit badge, search highlight |
| `onPrimaryContainer` / `onSelected` | `#073D30` | `#C2ECDC` | Text on selected |
| `secondary` | `#55705F` muted sage | `#A3BEAE` | Secondary emphasis |
| `secondaryContainer` | `#E2EAE4` | `#26372E` | Reserved |
| `accent` | `#7F5F18` warm gold | `#D8B565` | Small gold **text/icons** (teaching numbers, showcase labels) |
| `accentDecorative` | `#A3802F` | `#C9A653` | Ornament **only**: star outline |
| `hero` | `#0E5A48` | `#143C31` | Emerald panel (`HeroPanel`) |
| `onHero` / `onHeroMuted` | `#FFFFFF` / `#CFE5DC` | `#E9F3EE` / `#B4CDC2` | Main / secondary text on `hero` |
| `heroAccent` | `#E3C67C` | `#D8B565` | Gold on `hero` |
| `background` | `#F8F6F0` warm off-white | `#0E1512` deep charcoal green | Page background |
| `surface` | `#FFFFFF` | `#141D19` | Cards, inputs, dialogs, menus |
| `surfaceMuted` | `#EFECE3` | `#1B2621` | Disabled icon tiles, search highlight |
| `textPrimary` | `#1B2420` | `#E6EBE8` | Body text, titles |
| `textSecondary` | `#4F5B55` | `#A9B4AE` | Metadata, references, hints |
| `border` (`outline`) | `#7F8A83` | `#6E7C75` | Outlines of interactive controls |
| `divider` (`outlineVariant`) | `#E3DED2` | `#26322C` | Decorative separators |
| `icon` | `#3A4741` | `#C3CCC7` | Default icon colour |
| `disabled` | `#8C948F` | `#68736D` | Disabled text/icons (exempt from contrast rules per WCAG) |
| `success` | `#26703F` | `#7FD4A0` | Positive status |
| `warning` | `#8A5A00` | `#E6B85C` | Dev "in preparation" notes, placeholder notices |
| `error` | `#B3261E` | `#F2B8B5` | Errors, destructive actions |

### 2.2 Verified contrast (automated: `test/unit/color_contrast_test.dart`)
- `textPrimary`, `textSecondary`, `primary`, `secondary`, `accent`, `icon`, `success`, `warning` and `error` each reach **≥ 4.5:1** on `background`, `surface` and `surfaceMuted` in both themes.
- `border` reaches **≥ 3:1** on `background` and `surface` (non-text UI, WCAG 1.4.11).
- `onPrimary`/`primary` and `onSelected`/`selected` reach ≥ 4.5:1. `primary`/`selected` reaches ≥ 3:1. `onHero`, `onHeroMuted` and `heroAccent` reach ≥ 4.5:1 on `hero`.
- `accentDecorative` is ornament only and is tested at ≥ 2.5:1. It never carries information.

Measured examples (light): textPrimary/background 14.7:1 · textSecondary/background 6.6:1 · primary/background 7.6:1. The palette was tuned in this phase. Border, decorative gold, gold text and success were darkened after the first measurement fell short.

## 3. Typography

### 3.1 Fonts (bundled in `assets/fonts/`, loaded offline)

| Family (code name) | Files | Use | Licence |
|--------------------|-------|-----|---------|
| **Inter** (`AppFonts.latin`) | Regular 400, Medium 500, SemiBold 600 | All Somali and English UI and reading text | SIL OFL 1.1, © The Inter Project Authors, `rsms/inter` v4.1 |
| **Noto Sans Arabic** (`AppFonts.arabicUi`) | Regular, Medium, SemiBold | Arabic UI: titles, labels, buttons | SIL OFL 1.1, © The Noto Project Authors, `notofonts` (hinted TTF) |
| **Noto Naskh Arabic** (`AppFonts.arabicReading`) | Regular, SemiBold | Arabic long-form reading, Arabic Surah names in every language | SIL OFL 1.1, © The Noto Project Authors |

- The reader may choose **Amiri** or **Scheherazade New** (or Noto Sans Arabic) for Arabic reading text (Phase 25, ARABIC_FONT_AUDIT.md).
- License texts: one `*-OFL.txt` per project in `assets/fonts/licenses/`. They are registered with `LicenseRegistry` (`lib/core/theme/font_licenses.dart`) and stay bundled with the app; the About button that opened Flutter's license page was removed at the owner's request (2026-12-23).
- Total size is about 4.3 MB (12 static TTFs). Static files are used rather than variable fonts so weights render predictably on all engines. **Subsetting** (e.g. Latin + Arabic ranges only) is a Phase 7 size optimisation.
- `google_fonts` (runtime download) is forbidden. A test asserts it is absent.

**Why these fonts.** Inter is designed for screen legibility at UI sizes, covers the Somali Latin alphabet and has tabular figures for numbers. Noto Sans Arabic pairs with it in UI. Noto Naskh is the conventional, highly legible book style for longer Arabic reading and gives Arabic Surah names a dignified, traditional look without decorative calligraphy.

**Fallback.** Latin themes fall back to Noto Sans Arabic, so Arabic names inside Somali/English text render correctly. Arabic themes fall back to Inter for Latin.

### 3.2 Type scale (`AppTypography`, a `ThemeExtension`)

Sizes are logical px before the user's text scale. **Arabic** adds +1 size and +0.25 line height in UI styles, and +2 size / +0.3 line height in reading styles.

| Style | Latin (size / weight / line height) | Arabic family | Material slot |
|-------|---------------------------------|---------------|---------------|
| `pageTitle` | 24 / 600 / 1.25 | Noto Sans Arabic | headlineSmall, titleLarge |
| `sectionHeading` | 19 / 600 / 1.30 | Noto Sans Arabic | titleMedium |
| `surahName` | 17 / 600 / 1.30 | Noto Sans Arabic | titleSmall |
| `surahNameArabic` | 20 / 600 / 1.40 (Naskh, always) | Noto Naskh | — |
| `surahTitleArabic` | 26 / 600 / 1.40 (Naskh, always): Details header | Noto Naskh | — |
| `rowTitle` | 17 / 500 / 1.30: settings rows, app-bar titles | Noto Sans Arabic | — |
| `body` (reading) | 17 / 400 / 1.60 | **Noto Naskh** 19 / 1.90 | bodyLarge |
| `teaching` | 17 / 400 / 1.55 | **Noto Naskh** 19 / 1.85 | — |
| `teachingTitle` | `teaching` at 600 | **Noto Naskh** 600 | — |
| `supporting` | 14 / 400 / 1.45, textSecondary | Noto Sans Arabic | bodySmall |
| `reference` | 13 / 500 / 1.35, textSecondary | Noto Sans Arabic | labelSmall |
| `label` | 13 / 500 / 1.30 | Noto Sans Arabic | labelMedium |
| `button` | 15 / 600 / 1.20 | Noto Sans Arabic | labelLarge |
| `number` | 14 / 600, Inter tabular figures | Inter | — |

Usage: `context.typography.body`, never ad-hoc `TextStyle(fontSize: …)`.

### 3.3 Text scaling
- The effective scale is OS scale × in-app step (0.85–1.6), clamped to **0.85–2.0** (`core/utils/text_scale.dart`).
- Components wrap rather than clip. No fixed heights on text containers, only `minHeight`.
- Two deliberate exceptions: the Surah number badge scales with the badge itself (so 3 digits always fit), and teaching indices clamp at 1.5×. Both are short numerals, so readability is unaffected.

## 4. Spacing and layout (`lib/core/theme/app_spacing.dart`)

| Token | Value |
|-------|-------|
| `AppSpacing.xxs / xs / sm / md / lg / xl / xxl` | 4 / 8 / 12 / 16 / 24 / 32 / 48 |
| `AppSpacing.pageGutter` | 16 (horizontal page padding) |
| `AppSpacing.sectionGap` | 32 (between Overview / Commands / Prohibitions) |
| `AppRadius.sm / md / lg / xl` | 8 / 12 / 16 / 24 (icon tiles / buttons, inputs / cards / hero panel, sheet) |
| `AppIconSize.sm / md / lg / xl` | 16 / 20 / 24 / 40 |
| `AppBorderWidth.hairline / focus` | 1 / 2 |
| `AppElevation.none / overlay` | 0 / 3 (overlays only: dialogs, menus) |
| `AppLayout.maxContentWidth` | 640 (≈ 65–75 characters per line) |
| `AppLayout.minTouchTarget` | 48 (Android 48dp, exceeds iOS 44pt) |
| `AppLayout.minSupportedWidth` | 320 (overflow tests run at this width) |
| `AppLayout.surahBadgeSize` | 44 |
| `AppLayout.surahHeaderBadgeSize` | 56 (Surah Details header) |
| `AppLayout.teachingIndexWidth` | 28 (teaching number column) |
| `AppLayout.iconTileSize` | 36 (tinted square behind an icon) |
| `AppLayout.stateIconSize` | 80 (circle behind the icon of an empty or error state) |

Rules:
- Align elements next to text on the **alphabetic baseline**, never with pixel offsets: Arabic Naskh lines are much taller than Latin ones (Phase 17).
- **One selected style** for every pick-one control: `selected` fill, `onSelected` text and a check icon (language tiles, theme options).
- Screen-reader structure (Phase 18): one node per reading block and per teaching; buttons inside text are their own nodes; pick-one options use radio (`checked`) semantics.
- A screen shows its title once; Surah Details brings it into the app bar only after the header scrolls away.
- Only directional geometry: `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start/end`.
- Wrap scrollable page content in `ReadableWidth` (centred, max 640, gutter included).
- Respect safe areas (`SafeArea`) on every screen.
- Rows of one group share a card (`RowGroup`) with hairlines between them; separate items get a card each, 8 px apart. Nesting cards inside cards is never allowed.

## 5. Iconography (`lib/core/theme/app_icons.dart`)

There is a single style, the **Material outlined** set, bundled with Flutter (no extra package). Screens use semantic names only:

| Purpose | Token | Icon |
|---------|-------|------|
| Surah list | `surahList` | `menu_book_outlined` |
| Search / clear | `search` / `clear` | `search` / `close` |
| Language | `language` | `translate` |
| Settings | `settings` | `settings_outlined` |
| Information | `info` | `info_outline` |
| General overview | `overview` | `article_outlined` |
| Commands and guidance | `commands` | `check_circle_outline` |
| Prohibitions and warnings | `prohibitions` | `do_not_disturb_on_outlined` |
| References / sources | `references` | `library_books_outlined` |
| Explicit teaching | `explicit` | `description_outlined` |
| Derived teaching | `derived` | `lightbulb_outline` |
| Theme system / light / dark | `themeSystem` / `themeLight` / `themeDark` | `brightness_auto_outlined` / `light_mode_outlined` / `dark_mode_outlined` |
| Text size | `textSize`, `textSmaller`, `textLarger` | `format_size`, `text_decrease`, `text_increase` |
| Reset settings | `reset` | `restart_alt` |
| Back | Flutter `BackButton` (platform-adaptive) / `back` | `arrow_back` |
| Row chevron | `chevron` | `chevron_right` |

`arrow_back` and `chevron_right` have `matchTextDirection: true` (checked in the Flutter source), so they mirror automatically in RTL. Illustrations are never used in place of functional icons.

## 6. Components (`lib/core/widgets/`)

| Component | File | States and notes |
|-----------|------|------------------|
| `AppPrimaryButton`, `AppSecondaryButton` | `app_buttons.dart` | filled / outlined. Disabled when `onPressed == null`. Pressed (ink ripple), focused (theme focus colour). Optional icon. `expand` for full width. Labels wrap. |
| `AppIconButton` | `app_buttons.dart` | Tooltip **required** (it is also the screen-reader label). `isSelected`. 48dp. |
| `AppTopBar` | `app_top_bar.dart` | Flat, on the background. Title marked as header, single line with ellipsis. Platform `BackButton` when the route can pop. Optional hairline. |
| `AppSearchField` | `app_search_field.dart` | Surface fill, outlined, rounded. Clear button appears only with text. Localized hint (2 lines max). Focus border in primary. |
| `ReadableWidth` | `readable_width.dart` | Max width 640, centred, gutter. |
| `SurahNumberBadge` | `surah_number_badge.dart` | Star with a soft emerald fill, gold outline and number. `onHero` for the emerald panel. Semantics "Surah N". Fits 1–3 digits at any scale. |
| `SurahListItem` | `surah_list_item.dart` | Badge, localized name, metadata, optional dev note, Arabic name (Naskh, end side, hidden when the UI is Arabic), chevron. Min height 72. Merged semantics. On its own card, gutter and gap included. `overline` draws it on the emerald panel ("Continue reading"); `trailing` puts a separate button after it, in place of the chevron. |
| `AppCard`, `RowGroup`, `HeroPanel`, `IconTile` | `app_card.dart` | The card, a card of rows with hairlines, the emerald panel, and the tinted icon square. |
| `SectionHeader` | `section_header.dart` | Icon tile + title + optional count. `Semantics(header: true)`. |
| `ReadingBlock` | `reading_block.dart` | Paragraphs in `body` style on the page background, optional footer (sources). |
| `TeachingItem` + `TeachingKindBadge` | `teaching_item.dart` | On its own card. Gold index, `teaching` text, kind badge (explicit = filled + document icon; derived = outlined + lightbulb icon; text in both), verse numbers, collapsible sources. `highlighted` state for search jumps. |
| `VerseRange`, `VerseReferenceLabel`, `SourcesDisclosure` | `reference_label.dart` | **Numbers only** ("Āyah 4 · Āyāt 10–12"). Sources collapsed by default, 48dp toggle, `expanded` semantics. |
| `ChoiceSegments`, `LanguageSelector` | `choice_segments.dart`, `language_selector.dart` | The one "pick one" control: equal options side by side, 48dp high; under each other when narrow or with large text. Selected: fill + 2px primary border + heavier label, plus radio semantics. Language names in their own script. |
| `SettingsGroupLabel`, `SettingsRow` | `settings_row.dart` | Group label is a header. Row: icon tile, title, wrapped value, chevron or custom trailing. A row without an action is an information row; disabled styling only with `enabled: false`. |
| `ThemeModeSelector` | `theme_mode_selector.dart` | System / Light / Dark in `ChoiceSegments` (icon + label). |
| `TextSizeControl`, `SteppedControl` | `text_size_control.dart`, `stepped_control.dart` | Name, smaller button, percentage (live region), larger button on one line; buttons disabled at the limits. Text size adds a live preview. |
| Dividers | theme `DividerThemeData` | `divider` colour, 1px. Use `Divider()`. |
| `showAppConfirmDialog` | `app_dialog.dart` | Localized Cancel/Confirm. Returns `true` only on confirm. `destructive` styling. Scrollable content. |
| `LoadingView`, `EmptyView`, `ErrorView` | `state_views.dart` | Centred, max width 420, title marked as header. Error has an optional retry. No stack traces. |
| `PlaceholderScaffold` | `placeholder_scaffold.dart` | Temporary, for screens not yet built. Uses `AppTopBar` + `ReadableWidth` + a warning-coloured notice. |

### 6.1 Usage examples

```dart
// Section with teachings (data comes from the content layer in a later phase)
SectionHeader(
  icon: AppIcons.commands,
  title: l10n.sectionCommands,
  countLabel: l10n.itemCount(items.length),
),
for (final (i, t) in items.indexed)
  TeachingItem(
    index: i + 1,
    text: t.text,
    kind: t.isDerived ? TeachingKind.derived : TeachingKind.explicit,
    verses: [VerseRange(4), VerseRange(10, 12)],
    sources: t.sourceNames,
  ),

// Surah row
SurahListItem(
  number: 2,
  name: localizedName,
  arabicName: arabicName,
  metadata: '${l10n.revelationMadani} · ${l10n.ayahCount(286)}',
  onTap: () => Navigator.of(context).pushNamed(AppRoutes.surah, arguments: SurahRouteArgs(number: 2)),
),

// Tokens
Padding(padding: const EdgeInsetsDirectional.all(AppSpacing.md),
  child: Text(label, style: context.typography.supporting));
```

## 7. Surah reading experience

Order and hierarchy on the details screen (assembled in the screens phase):

1. **Header**: on `HeroPanel`: `SurahNumberBadge`, `pageTitle` name, `surahNameArabic`, `supporting` metadata.
2. **General overview**: `SectionHeader(overview)` → `ReadingBlock` (plain paragraphs) → `SourcesDisclosure`.
3. *(32px `sectionGap`)*
4. **Commands and guidance**: `SectionHeader(commands, count)` → up to 10 `TeachingItem` cards.
5. *(32px)*
6. **Prohibitions and warnings**: `SectionHeader(prohibitions, count)` → items, or an empty-section note in `supporting` style.

Sections differ by **icon + heading text**. They do not differ by background colour. References are low-emphasis `reference` text under each item, and source names are one tap away (collapsed), so long Surahs stay easy to scan. The content column is capped at 640 for line length.

## 8. Accessibility standards

- Contrast meets WCAG 2.1 AA, verified by an automated test (§2.2).
- Touch targets are ≥ 48×48 (buttons, icon buttons, rows, source toggle, radio rows).
- Text scale works up to 2.0×. Every component is tested at **320dp width × 2.0× × 3 languages × 2 themes** with zero overflow.
- Screen readers: section titles, app-bar titles, group labels and state titles are headers. Rows merge semantics. The badge has a label. Selection, expansion and slider values are announced. Icon buttons require tooltips.
- Colour is never the only signal (explicit vs derived uses icon + text + fill style).
- Animations are short (≤ 300 ms) and non-essential. `MediaQuery.disableAnimations` is honoured by Material widgets. Screens must keep that in mind when adding motion.

## 9. Light and dark theme guidelines

- Both themes are built by `AppTheme.light(language)` / `AppTheme.dark(language)` from the same tokens. Only colours differ.
- Dark mode is a **deep charcoal green**, not pure black, to reduce halation with long reading. Primary lightens to `#7DD3B4` to keep contrast.
- Surfaces are flat (`surfaceTint` transparent, elevation 0). In dark mode, layering uses `surface` / `surfaceMuted` steps rather than shadows.
- Never test a design in only one theme. The showcase toggles both.

## 10. Arabic RTL requirements

- Direction comes from the locale (`Localizations` → `Directionality`). Never hard-code `TextDirection` except for intrinsically directional content: the Arabic Surah name (always RTL), native language names, and Latin numerals/hex.
- Directional APIs only (see §4). Icons with direction mirror automatically.
- The Arabic theme switches font families and increases size/line height (§3.2).
- Mixed text: Arabic names inside Latin rows render in their own `Text` with `TextDirection.rtl`. User queries will be bidi-isolated in the search phase.
- Verified by tests: section-header icon on the start side in LTR and RTL, the app switching to RTL immediately, and the showcase content RTL in Arabic.
- Phase 7: Arabic text inside LTR screens (Surah names, the "العربية" option) is wrapped in `LocaleTagged` (`core/widgets/locale_tagged.dart`) so screen readers use an Arabic voice. Item numbers are forced LTR ("1."). Opposite-direction text aligns to the interface's start/end (the only `TextAlign.left/right` uses in `lib/`). Full audit in LOCALIZATION_REPORT.md §5.

## 11. Development-only showcase

- `lib/features/dev_showcase/design_showcase_screen.dart`, route `/dev/design-system`.
- It shows colours (with HEX), the type scale, buttons, icons, badges, list items, reading components, language/settings components, the search field and states, with toggles for **light/dark**, **so/ar/en (LTR/RTL)** and **1.0×/1.3×/2.0×**.
- All sample copy is fictional, labelled `PLACEHOLDER` / `KU-MEEL-GAAR` / `نص مؤقت`, and contains **no religious content**. Showcase strings are intentionally not localized (developer tool).
- **Release exclusion:** `kDesignShowcaseEnabled = !kReleaseMode` (compile-time constant) guards both the route and the Settings entry, so release builds tree-shake the screen. See PHASE report for the release-binary check.

## 12. Design decisions and rationale

| Decision | Rationale |
|----------|-----------|
| Material 3 foundation with custom tokens and component themes | Accessibility, RTL and platform behaviour come for free. The identity comes from palette, type, motif and flat styling rather than default Material look. |
| No UI packages | Offline, minimal dependencies. Everything is done with Flutter's own theming. |
| Language-specific `ThemeData` | Arabic needs different families and metrics. Switching theme per language is simpler and more reliable than per-widget overrides. |
| Static TTFs, not variable fonts | Predictable weight rendering across Skia/Impeller and Android/iOS. |
| Gold split into `accent` (text-safe) and `accentDecorative` | Keeps the warm gold feel while guaranteeing readable text. |
| Radio rows for theme mode instead of segmented buttons | Long Somali labels ("Nidaamka", etc.) and 2× text never truncate. |
| Sources collapsed by default | References stay one tap away without interrupting reading. |
| Cards for teachings, none for paragraphs | Up to ten teachings in a row are easier to tell apart on cards; long paragraphs read best without a box. Replaces the earlier card-less layout, at the owner's request for a more professional design (2026-12-23). |
| Eight-pointed star only on the badge, logo and hero panel | A single, recognisable Islamic cue, not wallpaper patterns. |

## 13. Open items
- Native-speaker review of Somali and Arabic UI strings (provisional).
- Font subsetting to reduce app size (Phase 7).
- Real-device visual check of Arabic line heights on Android and iOS (R-04). Not yet done: no device is available.
- App icon and native splash use the palette (Phase 7).
- Logo (chosen by the owner, 2026-12-23): `docs/branding/logos/logo-kitaabka.svg`, a straight path from an open book to a star in a mihrab arch. `BrandMark` draws it in the app with fixed colours in both themes; the launcher icons (Android legacy, adaptive and themed; iOS; web) come from the same drawing. Change them together.
