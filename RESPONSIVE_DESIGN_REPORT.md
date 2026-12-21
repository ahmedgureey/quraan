# Responsive Design Report: Phase 18

Date: 2026-12-21. Companion reports: ACCESSIBILITY_AUDIT_REPORT.md, DEVICE_COMPATIBILITY_REPORT.md, PHASE_18_TEST_REPORT.md.

## 1. Starting point (review before changes)

The layout was already built responsively in Phases 3–17:
- every screen is a scrolling list, with no fixed heights on text;
- content is centred with a maximum reading width (`AppLayout.maxContentWidth`, 640 dp), so it does not stretch on tablets;
- `SafeArea` comes from `Scaffold`/`AppBar` and the list padding;
- directional padding is used everywhere;
- there was already an automated overflow matrix: all screens × so/ar/en × light/dark at 320 dp with 2.0× text, plus 3 phone sizes.

Missing: **landscape** (allowed by both `AndroidManifest.xml` and `Info.plist`), tablets, the keyboard, notch/cutout insets and the dialog at extreme sizes. These were tested in Phase 18.

## 2. Problems found

| # | Problem | Where | Fix |
|---|---------|-------|-----|
| R1 | The "Reset settings" dialog overflowed by 3 px on a landscape phone (640×320) at 2.0× OS text and Somali | `app_dialog.dart` | `AlertDialog(scrollable: true)`: title, message and buttons scroll together. Before, only the message scrolled, so the title and buttons could not fit |

No other overflow was found in any of the configurations below.

## 3. Sizes and settings tested (automated, widget tests)

| Configuration | Logical size | Text | Languages | Result |
|---------------|-------------|------|-----------|--------|
| Small Android | 320×640 | OS 2.0× + reading 160% | so/ar/en, light/dark | No overflow (existing matrix) |
| iPhone SE | 375×667 | 1.0× | so | No overflow |
| iPhone Pro | 393×852 | 1.0× | so/ar/en | No overflow; guidelines pass |
| Large Android | 412×915 | 1.0× | so | No overflow |
| Landscape phone | 640×320 | OS 2.0× + 160% | so/ar/en | No overflow after R1 (list, details to the Next button, search, settings, dialog, first-run) |
| Landscape phone | 915×412 | 1.0× + 160% | so/ar/en | No overflow |
| Tablet portrait | 800×1280 | 1.0× + 160% | so/ar/en | No overflow |
| Tablet landscape | 1280×800 | OS 2.0× + 160% | so/ar/en | No overflow; rows and teachings ≤ 640 dp wide |
| Notch + home indicator | 393×852, insets 47/34 | 1.0× | so | App bar under the status bar; last button above the indicator |
| Landscape cutouts | 852×393, insets 47 left/right | 1.0× | ar | Rows and the search field inside the safe area |
| Keyboard open | 320×640, inset 300 | 1.0× | so/ar | The search field stays visible; results and the empty state fit above the keyboard |

Screen density: the layout is in logical pixels. Screenshots were made at 1.5× and widget tests run at the test default of 3.0×. Density does not change layout.

## 4. Visual review (real fonts)

`tool/screenshots/capture_responsive_test.dart` → 33 PNGs in `docs/screenshots/phase18/`:
- **small 320×640 at 2.0×**, **landscape 852×393** and **tablet 800×1280**;
- so and ar: list, details, search (Arabic with diacritics «النّاس»), settings, reset dialog; plus the first-run language screen.

Checked by eye:
- tablet: the content column stays 640 dp, centred;
- landscape Arabic details: RTL layout and the number on the title baseline;
- small at 2.0×: the dialog is readable and its buttons stack.

## 5. Not changed, on purpose

- No breakpoints or two-pane layout for tablets. Tablets are not a target (REQUIREMENTS), and the centred 640 dp column reads well.
- No custom text scaling or clamps beyond the existing OS clamp (0.85–2.0, Phase 16).
