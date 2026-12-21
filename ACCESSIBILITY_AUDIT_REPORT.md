# Accessibility Audit Report: Phase 18

Date: 2026-12-21.

## 1. Method

1. **Flutter's accessibility guidelines** were run on every screen in so/ar/en × light/dark:
   - Android 48 dp tap targets;
   - iOS 44 pt tap targets;
   - labelled tap targets;
   - text contrast (WCAG).
   
   Before trusting a clean result, the check was proved to work: it fails on a deliberately bad 20 px unlabelled target.
2. **The screen-reader tree** (what TalkBack/VoiceOver receive) was printed for each screen and read through.
3. **Keyboard focus:** Tab order and Enter were checked.

## 2. Results before changes

- Guidelines: **168/168 checks passed**. Tap targets, labels and contrast were already right from Phases 3–17.
- The semantics tree had real problems that the guidelines do not detect.

## 3. Problems found and fixed

| # | Problem (what a screen-reader user got) | Fix |
|---|----------------------------------------|-----|
| A1 | Details: the whole header and the overview were merged into one page node, read before the Surah title and headings | `ReadingBlock` and the draft notice are their own nodes; the header is one `MergeSemantics` heading ("Surah 1, Al-Fatihah, الفاتحة, Makki · 7 āyāt") |
| A2 | The overview paragraph became a "button", because "Show references" merged into it | `SourcesDisclosure` is its own button node (`container: true`) |
| A3 | Teachings were not separate nodes | `TeachingItem` is one node per teaching (number, title, text, kind, verses), with the references button inside |
| A4 | The Settings preview sentence was read first, before the whole screen | The preview is its own node, in place |
| A5 | The slider was read as only "100%", with no name | The slider is labelled "Text size" (value 100%). Its value bubble is off, so the label is spoken but not drawn |
| A6 | Language options used "selected" plus an extra "Selected" hint, which was read twice; theme options used "selected" too | Both are radio options: `checked` in a mutually exclusive group, announced as "checked / not checked". The `selectedLabel` string was removed (now unused) |
| A7 | Settings rows and Surah rows were tappable but not announced as buttons | `button: true` on `SettingsRow` and `SurahListItem` |
| A8 | Screen titles had two nested header nodes (AppBar adds one, and AppTopBar added another) | AppTopBar no longer adds its own; one header per title |

No visual change: the Phase 17 screenshot goldens still match.

## 4. Already correct (kept)

- Icon buttons have tooltips, which are also their labels: Back, Search, Settings, Clear, text size −/+.
- Section headings are `header`; Surah number badges and teaching-kind badges have text, not colour alone.
- The search field is a text field with a hint; the result count is announced.
- Selection is never colour-only: the check icon, the border and the radio state.
- Contrast: `color_contrast_test.dart` plus `textContrastGuideline` pass on every screen in both themes.
- Arabic inside LTR text is tagged with the `ar` locale (`LocaleTagged`), so screen readers switch voice.

## 5. Keyboard focus

Tab goes Search → Settings → first Surah row, and Enter opens the Surah (tested). Focus order follows reading order in RTL too, because Flutter orders it by layout.

## 6. Not verified

- **Real TalkBack and VoiceOver were not used** (no device). The tree above is what Flutter sends; pronunciation, voice switching for Arabic and gesture navigation need a device check.
- Switch Access, external keyboards on a phone, and iOS Full Keyboard Access were not tested.
