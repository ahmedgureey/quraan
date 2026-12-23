# Battery Optimization Report: Phase 27

Date: 2026-12-23

**No battery use was measured.** That needs a real phone. This is a review of the code, with tests of its behaviour.

## 1. Review

| Area | Finding |
|------|---------|
| Background work | None: no service, scheduled job, receiver or wake lock on Android; no background mode on iOS (guarded by tests) |
| Network, location, sensors | None |
| Timers | One, single-shot, added in this phase (below). No repeating timer and no stream |
| Animations | Only page transitions, short state changes and the loading circle, which stops when loading ends. No controller that repeats |
| Files | Content is read on demand and cached (up to 8 Surahs). The text search index is built once per language, when search is opened |
| Rebuilds | Themes are cached and long pages build lazily (Phase 20) |

## 2. Change: keep screen on (removed)

The option and its timer were removed at the owner's request on 2026-12-23, so nothing in the app keeps the screen on. What follows is the record from before.

This option (off by default) was the one real cost: a phone left on a Surah stayed lit until the battery was empty.

- After **10 minutes without a touch, scroll or key**, the app releases the screen and the phone's own time-out applies.
- Any touch, scroll or key, or returning to the app, starts it again.
- As before, it is released on leaving the Surah and in the background.
- The setting's description says this in all three languages.

Tests: `test/widget/reading_experience_test.dart`.

## 3. Resources

The reviewed controllers, focus nodes, observers and the idle timer are released with their screens. The tests fail if a timer is left running, and `performance_test.dart` checks for leaks.
