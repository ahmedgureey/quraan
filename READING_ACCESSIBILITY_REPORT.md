# Reading Accessibility Report (Phase 25)

Date: 2026-12-23. Tests: `test/widget/reading_experience_test.dart`. These are automated checks; no screen reader or phone was used.

| Area | What the app does | Checked by |
|------|-------------------|-----------|
| Touch targets | Every new control is at least 48 dp | Flutter's Android and iOS target guidelines, focus mode and options sheet, 4 language/theme pairs |
| Labels | Icon buttons have a localized tooltip, which is also the spoken name | Labelled-target guideline |
| Contrast | Text in the sheet and in focus mode | Text-contrast guideline, light and dark |
| Sliders | Line spacing is read as "Line spacing, 100%, slider"; the − and + buttons are an alternative to dragging | Semantics test |
| Pick-one lists | Fonts and widths are radio options with a checked state, never colour alone | Semantics test |
| Switches | The whole row is one switch: name, explanation, on/off | Semantics test |
| Focus mode with a screen reader | The bar with Back and Exit never hides (`accessibleNavigation`) | Widget test |
| Focus mode, hidden bar | Hidden buttons cannot be tapped, focused or read | Widget test |
| Focus mode, keyboard | Escape always exits | Widget test |
| Reduced motion | "Back to top" jumps, and the bar appears without sliding | Widget test (jump); the bar by code |
| Large text | OS text at 2.0× with in-app 1.6× and line spacing 150% fits 320×640, 640×320 and 1280×800, in and out of focus mode | Widget tests |
| Narrow width with large text | "Narrow" adds no margin when lines would become too short | Widget tests |
| Direction | Arabic is mirrored: buttons, sheet, "Back to top" at the end side | Directional layout; screenshots |

## Limits

- At 90%, Latin line spacing is about 1.4–1.44, below the 1.5 that WCAG's optional AAA criterion 1.4.8 recommends. The default (1.55–1.6) and every larger step meet it. 90% is only ever the reader's own choice.
- "Wide" can reach about 90 characters a line on a tablet; the default stays near 75.
- In focus mode without a screen reader, the exit is hidden while reading down. The switch's description says how to bring it back (scroll up or tap the text), and the bar is always shown at the start and the end of a Surah.
- TalkBack, VoiceOver, switch access and real reduced-motion settings still need a device test.
