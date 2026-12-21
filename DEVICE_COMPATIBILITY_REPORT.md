# Device Compatibility Report: Phase 18

Date: 2026-12-21. **No physical device or emulator was used.** Nothing here claims compatibility with a real device.

## 1. What was possible here

| Environment | Status |
|-------------|--------|
| Flutter widget tests (Windows, test renderer) | ✅ Used: all sizes in RESPONSIVE_DESIGN_REPORT.md §3 |
| Screenshot tool with real bundled fonts | ✅ Used: 393×852, 320×640 at 2.0×, 852×393, 800×1280 |
| Browser (web release build) | ✅ Used in Phase 17 at 375×812; web is not a supported target |
| Android emulator | ❌ None installed |
| Android device | ❌ None connected |
| iOS simulator / device | ❌ Needs macOS (R-06) |
| Windows desktop `integration_test` | ❌ Needs Developer Mode (plugin symlinks) |

## 2. Configurations simulated (logical sizes)

- **Phones:** 320×640, 375×667, 393×852, 412×915.
- **Landscape:** 640×320, 852×393, 915×412.
- **Tablets:** 800×1280, 1280×800.
- **Text:** OS 1.0× and 2.0×, combined with the in-app reading size up to 160%.
- **Insets:** notch with home indicator (47/34), landscape cutouts (47/47), keyboard (300).

## 3. Still to test on real devices

1. A small Android phone (~360 dp) and a large one, Android 8+: Arabic line height and fonts (R-04), TalkBack, keyboard over search, gesture navigation insets.
2. An iPhone SE-class and a Pro-class iPhone, iOS 15+: VoiceOver, Dynamic Type at its largest, rotation, notch and Dynamic Island.
3. Rotation while on a screen: position kept, no overflow.
4. Android display-size setting together with font size.
5. Real keyboards: Arabic and Somali input, IME composing.

The device journeys already exist in `integration_test/app_test.dart`:

```
flutter test integration_test -d <device>
```
