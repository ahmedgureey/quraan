# App Reliability Report: Phase 27

Date: 2026-12-23

## 1. Damaged content

| Problem | Before | Now |
|---------|--------|-----|
| One damaged entry in the Surah index | No Surah could be opened | The others are listed; a notice says how many are missing |
| A Surah repeated in the index | The index was refused | Listed once, and reported |
| One damaged Surah file | Error on that Surah (as now), but text search failed for all | Search covers the others and says how many Surahs it could not read |
| Damaged `metadata.json` or educational file | The part was missing without a word | The Surah opens with a notice that part of it could not be read |
| Whole index unreadable | Error with Retry | The same, with clearer advice |
| A widget that fails to build in a release | Grey area | A short message in that place only, in Somali, Arabic and English; the error is still reported to Flutter |

Damage never opens the approval gate: an unverified Surah stays closed in a release build (tested).

The error texts used to advise reinstalling. Reinstalling deletes notes and lists, so they now say so and suggest a backup first.

## 2. Storage

| Problem | Behaviour |
|---------|-----------|
| Storage does not open, or does not answer in 4 seconds | Two attempts, then the app starts with default settings and says that nothing new is kept and that existing data was not deleted. Every failed save is reported |
| A saved value is damaged | The readable part is used. Before the first new write, the original is copied to `recovery.v1.<key>`. If the copy fails, the write is refused |
| Repeated or unknown Surahs in saved lists | Each Surah appears once |
| The copied, unreadable data | Settings → Backup and restore: the reader can copy it as text or delete it. Nothing else deletes it |

## 3. Lifecycle

- The reading position is saved when the app goes to the background (Phase 24, still tested).
- The screen-on request is released in the background, on leaving the page and after 10 idle minutes (BATTERY_OPTIMIZATION_REPORT.md).
- If Android ends the app while the system file screen is open, the result of that save or restore is lost. Restoring changes nothing until a file has been read, checked and confirmed, so the data stays as it was. The file may then be empty or incomplete; opening it later is refused.

## 4. Device compatibility

**Nothing was run on a phone, emulator or simulator.** None is available here. The list below is widget tests on simulated screens.

| Area | Checked in tests |
|------|------------------|
| Android and iPhone sizes | 320×640, 412×915, 375×667, 393×852, 640×320, 915×412, tablets |
| Text | Up to 2.0× system scale |
| Arabic RTL, safe areas, display cutouts, keyboard | Yes |
| Background and foreground | Yes, simulated |
| Android versions | The build supports Android 7.0 (API 24) to API 36. No version was run |
| iOS versions | Minimum 15.0. **The iOS code was not compiled** (no Mac) |

## 5. Accessibility

Automated checks in so, ar and en, light and dark, now also for the backup screen: contrast, 48 dp touch targets, labels, overflow at 2.0×, and keyboard order. **Not done:** TalkBack, VoiceOver or a physical keyboard on a device; the new Somali and Arabic texts have not been read by a native speaker.
