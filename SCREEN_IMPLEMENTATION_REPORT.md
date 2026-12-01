# SCREEN_IMPLEMENTATION_REPORT — Phase 4

> Date: 2026-12-01 · Status: **Phase 4 implemented, awaiting owner approval.**
> Every result below comes from a command that was actually run. Anything not run is marked **PENDING**.

## 1. Implemented screens (7)

| # | Screen | File | Highlights |
|---|--------|------|------------|
| 1 | Splash | `features/splash/splash_screen.dart` | Temporary brand mark (star outline + book icon), app name, tagline. 400 ms fade-in (skipped if the OS asks to reduce motion). **No artificial delay**: navigates as soon as the offline asset check finishes. Cross-fades to the next screen. Error state with Retry. |
| 2 | Language Selection | `features/language/language_screen.dart` | Welcome heading and short description. Af-Soomaali / العربية / English each in its own script. Clear selected state (fill + 2px border + check icon + screen-reader "selected"). The whole screen previews the highlighted language live (strings, direction, fonts). Continue saves the choice. First run only, with no login or extra onboarding. |
| 3 | Surah List (home) | `features/surah_list/surah_list_screen.dart` | Flat app bar with Search and Settings. A sample-data notice. Compact rows: star number badge, localized name, Arabic name (Naskh), "Makki · 7 āyāt", chevron. Inset hairline dividers. No banners, statistics or cards. Lazy `ListView`, ready for 114 rows. |
| 4 | Surah Details | `features/surah_details/surah_details_screen.dart` | Back, header (badge, localized name, Arabic name, metadata), **SAMPLE CONTENT** notice, then **1 General overview → 2 Commands and guidance → 3 Prohibitions and warnings**, separated by subtle dividers and icons. Numbered items with explicit/derived badge (icon + text), verse **numbers only**, sources collapsed. Empty-section text. Previous/next Surah (replaces the page, so Back returns to the list). 640px reading column. |
| 5 | Search | `features/search/search_screen.dart` | Auto-focused field with clear button. Initial, results (with a live-region count) and no-results states. Keyboard hides on scroll. Matches Surah **number** and **Somali/Arabic/English names** (case-, diacritic- and punctuation-insensitive; Eastern Arabic digits). Results open the details. |
| 6 | Settings | `features/settings/settings_screen.dart` | **Language** (three inline options, applied instantly), **Appearance** (System default / Light / Dark), **Reading** (text-size control with live preview, current %), **App information** (About, Tafsir sources, Privacy, Version). All changes are saved locally (`shared_preferences`). The dev-only design showcase entry exists in debug builds only. |
| 7 | About | `features/about/about_screen.dart` | Purpose, what each Surah contains (the three sections), explicit vs derived, Tafsir methodology (the four intended sources), **verification policy stating no religious content has been reviewed yet**, offline and privacy, disclaimer ("not a replacement for the Quran or complete Tafsir"), version, open-source licenses. Settings rows deep-link to the Sources or Privacy section. |

## 2. Navigation structure

```
Splash ──fade──► Language (first run only) ──replace──► Surah List (root)
        └──fade────────────────────────────────────────► Surah List (returning user)

Surah List ─push─► Surah Details ─replace─► (previous / next Surah)
           ├push─► Search ─push─► Surah Details
           └push─► Settings ─push─► About (optionally scrolled to Sources / Privacy)
                             └push─► Design showcase (debug/profile only)
```

- **A single flat stack** with the Surah List as root. There is no bottom navigation bar and no tabs.
- Splash and Language are *replaced*, so Back from home exits the app rather than returning to them (tested).
- Prev/next *replace* the details page, so the stack never grows while browsing Surahs (tested).
- **Android system back** is verified with `handlePopRoute`. **iOS edge-swipe** and Android predictive back come from `MaterialPageRoute`'s platform transitions (not verified on a device; see §7).
- Each route has one entry in `app/routes.dart` (no duplicates). The old "change language" mode of the language screen was removed: language changes now happen inline in Settings.

## 3. Reusable components used
From `lib/core/widgets/` (Phase 3): `AppTopBar`, `AppIconButton`, `AppPrimaryButton`, `AppSecondaryButton`, `AppSearchField`, `ReadableWidth`, `SurahListItem`, `SurahNumberBadge`, `SectionHeader`, `ReadingBlock`, `TeachingItem`/`TeachingKindBadge`, `VerseReferenceLabel`/`SourcesDisclosure`, `LanguageOptionTile`, `SettingsGroupLabel`/`SettingsRow`, `ThemeModeSelector`, `TextSizeControl`, `LoadingView`/`EmptyView`/`ErrorView`.

**New in Phase 4:**
- `BrandMark` (temporary logo; reuses the now-public `EightPointStarPainter`)
- `ContentNotice` (status notice: icon + text + warning hairline; also intended for the future "unverified content" banner, FR-V3)

Removed: `PlaceholderScaffold` (no longer needed).

## 4. Sample data structure
- `lib/data/models/surah.dart`: temporary in-memory models `LocalizedText`, `SurahSummary`, `SurahDetail`, `Teaching`, `VerseRef`, `TeachingType`, `RevelationType`. They mirror DATA_MODEL.md and will be replaced by the JSON-backed models in the data-layer phase.
- `lib/data/repositories/surah_repository.dart`: the `SurahRepository` interface (`listSurahs`, `surah(n)`), the in-memory `SampleSurahRepository`, and `searchSurahs()`. Screens depend only on the interface (via `AppScope`), so the JSON implementation can be swapped in without UI changes.
- `lib/data/sample/sample_surahs.dart`: four Surahs with **real numbers, names, revelation type and ayah counts**:

| # | Somali | Arabic | English | Type | Āyāt | Overview | Commands | Prohibitions |
|---|--------|--------|---------|------|------|----------|----------|--------------|
| 1 | Al-Faatixa | الفاتحة | Al-Fatihah | Makki | 7 | 1 paragraph | 3 | 1 |
| 2 | Al-Baqara | البقرة | Al-Baqarah | Madani | 286 | 3 long paragraphs | 10 | 10 |
| 103 | Al-Casr | العصر | Al-Asr | Makki | 3 | 1 sentence | 2 | **0** (empty state) |
| 112 | Al-Ikhlaas | الإخلاص | Al-Ikhlas | Makki | 4 | 2 sentences | **0** (empty state) | 1 |

- **Every** overview, command, prohibition and source is labelled `PLACEHOLDER` / `KU-MEEL-GAAR` / `نص مؤقت` and is not religious content. A unit test fails if any unlabelled sample text appears. Sources are "Sample source A/B (placeholder)", so none of the real Tafsir works is attributed to placeholder text.
- Verse references stay within each Surah's ayah count (tested).

## 5. Design decisions
| Decision | Reason |
|----------|--------|
| Language change inline in Settings; the language screen is first-run only | One purpose per screen, no duplicate route, instant feedback |
| Sample notices on the list and the details screen | No placeholder can be mistaken for authentic teaching |
| Prev/next replace the route | Back always returns to the list, the stack stays shallow |
| Details is one continuous scroll (no tabs) | Calm long-form reading; three sections separated by dividers + icons |
| Arabic name shown under the localized name (hidden when the UI is Arabic) | Avoids duplicating the same text |
| Settings deep-links to About sections instead of separate screens | Avoids new screens outside the approved seven |
| Repository interface + `FutureBuilder` loading/error states now | The JSON loader drops in later without touching screens |
| Release web build for previews | A debug web build loses its debug connection on reload |
| Visual review via screenshots | Six visual issues found and fixed (see §7) |

## 6. Screenshots
Captured from the **web build in a 375×812 mobile viewport** (the browser pane), because no Android device or emulator is available. They show the real Flutter UI, but web text rendering can differ slightly from Android/iOS. Files are in `docs/screenshots/phase4/`.

### 6.1 Captured screens (375×812)

| File | Screen |
|------|--------|
| `01-language-en.jpg` | Language selection (first run, English preselected from the browser locale) |
| `02-language-so.jpg` | Same screen after tapping Af-Soomaali: live Somali preview |
| `03-list-so.jpg` | Surah list (home), Somali, light |
| `04-details-header-so.jpg` | Al-Baqara: header, sample notice, overview |
| `05-details-commands-so.jpg` | Commands: numbered items, explicit badge, verse number, expanded source, derived badge |
| `06-search-so.jpg` | Search results for "al" (4 results) |
| `07-details-empty-prevnext-dark-so.jpg` | Al-Casr in **dark mode**: empty Prohibitions section and previous/next buttons |
| `08-settings-info-so.jpg` | Settings: appearance, reading size with preview, app information |
| `09-about-sources-so.jpg` | About, opened from Settings → Tafsir sources (deep link) |
| `10-list-ar-dark.jpg` | Surah list in **Arabic RTL, dark** |
| `11-details-ar.jpg` | Al-Baqarah details in Arabic RTL (Naskh reading font) |
| `12-details-ar-commands.jpg` | Arabic commands section ("1." numbering correct in RTL) |

The splash screen isn't captured: it disappears as soon as start-up finishes (no artificial delay). `08` and `10` were taken before the last two small fixes (the version icon, and the Arabic-name position in Somali/English rows, which doesn't affect Arabic UI).

## 7. Testing results

| Check | Result |
|-------|--------|
| `dart format .` | ✅ all files formatted |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ **146/146 passed** |
| Widget tests: all 7 screens | ✅ splash, language, list, details (long and short), search (initial, results, no results), settings, about |
| Navigation tests | ✅ splash routing (first run / returning), list↔details with **Android system back**, prev/next replacement, search → details, Settings → About deep link, no return to the language screen from home |
| Light/Dark | ✅ every screen in both themes; dark switch applies instantly |
| RTL (Arabic) | ✅ every screen in Arabic; direction asserted; first-run screen RTL at 320dp |
| Responsive matrix | ✅ every screen at **320×640, 2.0× text, so/ar/en × light/dark** (6 runs), plus 412×915 (large Android), 375×667 (iPhone SE size) and 393×852 (iPhone Pro size). Zero overflow and zero exceptions. |
| Sample data and search unit tests | ✅ labels, ≤ 10 items, verse ranges, unique IDs, normaliser, number/name matching |
| `flutter build apk --debug` | ✅ built (`build/app/outputs/flutter-apk/app-debug.apk`) |
| Visual check (screenshots) | ✅ web build, mobile viewport: one alignment bug found and fixed |
| **Launch on an Android device/emulator** | ❌ **PENDING**: still no emulator or device (see PROJECT_SETUP_REPORT.md §6.2) |
| **iOS simulator / iPhone** | ❌ **PENDING**: requires macOS + Xcode. Not performed, not claimed. |
| TalkBack / VoiceOver manual pass | ❌ **PENDING** (semantics are covered by widget tests only) |

Issues found and fixed during testing:
1. **Splash overflow** at 320dp with 2× text: the content is now scrollable.
2. **Arabic language name alignment** in LTR: "العربية" sat next to the radio icon. Fixed.
3. **Settings information rows looked disabled** (grey) because a row without an action was styled as disabled. `SettingsRow` now has an explicit `enabled` flag.
4. **Surah row layout**: metadata wrapped and chevrons didn't line up because the Arabic name took width. The Arabic name now shares the title line at the end side.
5. **Short content centred** inside `ReadableWidth` (e.g. the search result count). It now fills the column.
6. **Teaching number in RTL** rendered as ".1". It is now forced LTR ("1.").
7. "Version" used the same icon as "About". It now has its own icon.
8. Test-only issues: lazily built rows needed scrolling; `pageBack()` only finds the English "Back" tooltip, so the tests now tap `BackButton` directly.

Items 2–7 were found by reviewing the screenshots. Automated tests check layout errors, not visual polish.

## 8. Known limitations
- The data is sample data (4 of 114 Surahs) with placeholder text, by design.
- Search matches Surah number and names only. Teaching-text search and the `focusItemId` jump come in the search phase.
- Somali and Arabic UI strings are provisional and need native-speaker review (including the About text).
- The brand mark and app name are temporary (D-01). The native Android/iOS launch screens are still template defaults.
- The app version is shown from a constant (`kAppVersion`) that a test keeps in sync with `pubspec.yaml`. There is no package-info dependency.
- The "Reset settings" option (D-09) is not included. It wasn't in this phase's scope.

## 9. Pending functionality (later phases)
- Final offline JSON data architecture, content index, validator and the 114-Surah metadata (data-layer phase).
- Full search (teaching text, highlighting, jump to item).
- The "unverified content" banner tied to verification status (FR-V3), using `ContentNotice`.
- Real content through the verification workflow (Content Track).
- On-device QA: Android, iOS, screen readers, performance.

## 10. Readiness for the next phase
All acceptance criteria that can be checked in this environment are met. The UI depends only on the `SurahRepository` interface, so the data layer can be built next without screen changes. **Blocker that remains:** device verification (Android emulator/phone, iOS on macOS).
