# Integration Test Report: Phase 22

Date: 2026-12-22.

## Not run on a device

`flutter devices` lists only Windows desktop, Chrome and Edge:
- No Android phone or emulator, and no iOS (no macOS).
- `integration_test/` on Windows desktop needs a newly built `.exe`, which Smart App Control blocks on this machine (Phase 20).

**`integration_test/app_test.dart` was not executed in this phase.**

## What ran instead (same steps, flutter_tester)

| Journey (Phase 22 brief) | Test | Result |
|--------------------------|------|--------|
| 1. First-time user, Somali: language → list → Surah → read → back | `user_journeys_test.dart` Journey 1 (Surah 103) | Pass |
| 2. Arabic user: RTL, search Arabic name, content alignment, back | Journey 2 (`الْكَهْف`): RTL list, search at the left edge, overview `RenderParagraph` is RTL and start-aligned, Back → search → list | Pass |
| 3. English user: English name, English content only, back | Journey 3 (`Surah Maryam`): no Somali overview on screen; system Back | Pass |
| 4. Settings: language, dark, text size, restart, saved | `offline_mode_test.dart` "first run → every feature → restart" | Pass |
| 5. Offline: launch, list, search in 3 languages, details, settings, restart | Same test, with HTTP, sockets and DNS blocked; plus "all 114 listed in all three languages, offline" | Pass |
| Data journeys (shared with `integration_test/`) | `data_journeys_test.dart`: every Surah opens in so/ar/en; every Surah found by number and name in each language; language switch on an open Surah | Pass (7 tests) |

flutter_tester does not exercise the real platform: GPU text shaping, system fonts, the back gesture and screen readers. These still need a device run:

```powershell
flutter test integration_test -d <device-id>
```
