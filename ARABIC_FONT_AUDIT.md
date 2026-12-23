# Arabic Font Audit (Phase 25)

Date: 2026-12-23. Automated checks: `test/unit/arabic_fonts_test.dart`, `test/unit/font_assets_test.dart`. Visual check: `docs/screenshots/phase25/fonts_*.png`.

## 1. Fonts offered

| Font | Style | Files (weights) | Licence | Source |
|------|-------|-----------------|---------|--------|
| **Noto Naskh Arabic** (default) | Modern Naskh | Regular 400, SemiBold 600 | SIL OFL 1.1 | Already bundled (Phase 3) |
| **Amiri** | Classical book Naskh | Regular 400, Bold 700 | SIL OFL 1.1, © The Amiri Project Authors | `google/fonts`, `ofl/amiri` (upstream 1.002) |
| **Scheherazade New** | Traditional Naskh with open vowel marks | Regular 400, SemiBold 600 | SIL OFL 1.1, © SIL Global, Reserved Font Names "Scheherazade" and "SIL" | `google/fonts`, `ofl/scheherazadenew` (upstream 4.500) |
| **Noto Sans Arabic** | Modern, plain strokes | Regular, Medium, SemiBold | SIL OFL 1.1 | Already bundled (Phase 3) |

The owner approved downloading the two new families on 2026-12-22. They were fetched once from `google/fonts` at commit `ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9`; each file's git hash matched the repository. They are bundled unmodified (the OFL forbids modified versions from using the reserved names, so do not subset Scheherazade New and keep its name).

| New file | Bytes | SHA-256 |
|----------|-------|---------|
| Amiri-Regular.ttf | 431,116 | `ab391c4147d054c48976e98322ad0eefe1427aa0e0502a12a4c75d80a70cfcd7` |
| Amiri-Bold.ttf | 413,480 | `cfccb794268e7d573d857e6d6a67f89cf8a053e8ffd85dfa0c8ec1bb36fc4827` |
| ScheherazadeNew-Regular.ttf | 331,504 | `794bac8dc9e83d1d620bc471ea694f5f31d0965ce8006490a79dfc51a2d283b3` |
| ScheherazadeNew-SemiBold.ttf | 589,896 | `155056d27ea5a34ab739170abeff8d45b44a494e39be329f0a4d1e6cbd173390` |

This adds about 1.77 MB of uncompressed font files. Licence texts are in `assets/fonts/licenses/` and registered with Flutter's `LicenseRegistry` (the button that showed them was removed on 2026-12-23; the texts must stay bundled).

## 2. Automated checks (every weight of all four fonts)

| Check | Result |
|-------|--------|
| Has a glyph for every Arabic character (U+0600–06FF) in the bundled content and Arabic UI | Pass |
| Has all letters, tatweel, the marks U+064B–0652, dagger alef, alef wasla, ، ؛ ؟ and the digits ٠–٩ | Pass |
| Contains joining features (`init`, `medi`, `fina`, `rlig`) and mark placement (`mark`, `mkmk`) | Pass |
| Letters join when laid out; lam-alef forms one shape | Pass |
| Vowel marks, and shadda with a vowel, add no width of their own | Pass |
| Embedding permission in the file (`OS/2 fsType`) is 0, unrestricted | Pass |
| Loads from the local asset bundle; declared in `pubspec.yaml`; no `google_fonts` | Pass |

## 3. Visual check

A neutral sentence with full vowel marks (not a verse) was rendered in the four fonts, in regular and title weight, light and dark, at 90% and 100% line spacing. Letters join, stacked marks are placed correctly, and no line touches the next at the tightest spacing. This was reviewed by AI from test-renderer images, not on a phone.

The same nominal size looks different in each font, so `ArabicFont.sizeFactor` evens it out (Amiri 1.08, Scheherazade New 1.12, Noto Sans Arabic 0.94).

## 4. Where the font applies

Arabic reading text (overview and teachings) and the Arabic Surah name under a Somali or English title. Buttons, labels and lists keep Noto Sans Arabic. A character missing from a chosen font would come from Noto Naskh Arabic.

## 5. Not checked

- Rendering on a real Android or iOS device.
- Review by a native Arabic reader or typographer.
- Quranic annotation signs (U+06D6–06ED): the app never shows verse text, so they are not required.
