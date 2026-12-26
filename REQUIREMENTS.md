# REQUIREMENTS — Hanuun Quraan

> Status: **Phase 1 draft — awaiting owner approval.**
> Last updated: 2026-12-01

## 1. Purpose

Hanuun Quraan ("Guidance of the Quran") is an offline mobile app for Android and iOS. It helps users understand the key teachings of all 114 Surahs of the Holy Quran. For each Surah it shows:

1. **General Overview**: the Surah's main subject and teachings.
2. **Commands**: up to 10 of the most important commands and guidance.
3. **Prohibitions**: up to 10 of the most important prohibitions and warnings.

All content is available in **Somali (Af-Soomaali)**, **Arabic (العربية)** and **English**.

## 2. Scope

### 2.1 In scope
- An Android and iOS app built with Flutter/Dart.
- 114 Surah entries, each with an overview, commands, prohibitions, verse-number references and Tafsir source references.
- Nine screens: Splash, Surah List, Surah Details, Search, Topic (2026-12-26), Settings, About, and (Phase 24) My library and the note editor.
- Reading experience (Phase 25): full-screen reading (focus mode), language choice in the Surah menu, line spacing, four bundled Arabic fonts, back to top.
- Educational content per Surah (Phase 26): introduction, key themes, lessons, revelation context and related Surahs, each with sources and behind the same approval gates.
- Personal features stored on the device only (Phase 24): favorites, bookmarks, recently viewed, reading position and notes; sharing of approved Surah content through the system share sheet. (The random Surah was removed at the owner's request, 2026-12-24.)
- Reminders (owner's request, 2026-12-23): a very short teaching from any of the 114 Surahs, a new one each time the app opens, and an optional daily notification at a time the reader chooses, made by the device itself.
- A three-language interface and content, with full Arabic RTL.
- Light, Dark and System themes, plus adjustable text size.
- Local search over Surah names, numbers and teaching text.
- An automated content validator (a build-time tool, not shipped in the app).
- A content verification workflow and a release gate.

### 2.2 Out of scope (not to be added without explicit approval)
- Quranic verse text (Arabic or translated), recitation or audio.
- Full Tafsir text and direct quotations from Tafsir works.
- Accounts, login, registration, sync or cloud backup.
- A backend, remote config, push notifications or content download.
- Any database (SQLite, Hive, Isar, ObjectBox and similar).
- Firebase, Supabase or any third-party SDK that makes network calls.
- Ads, analytics, crash reporting that sends data off-device, or tracking.
- Prayer times, Qibla direction, a Hijri calendar.
- Web, Windows, macOS and Linux as supported targets. The template generated web/windows folders; whether to remove them is decision D-02.

## 3. Constraints

| ID | Constraint |
|----|-----------|
| C-01 | Framework: Flutter (stable channel; currently 3.47.7), language: Dart (SDK `^3.13.5`). |
| C-02 | Fully offline. The app must request **no** network permission it does not need, and must make **zero** network calls at runtime. |
| C-03 | Religious content is stored only in bundled local JSON assets. |
| C-04 | User settings are stored only in local key-value preferences (`shared_preferences`). |
| C-05 | No database of any kind, including SQLite. |
| C-06 | Minimal dependencies. Every new package needs a written justification in `CLAUDE.md` §Dependencies. |
| C-07 | Never display Quranic verse text. Verse **numbers** may be shown as references. |
| C-08 | No content may be fabricated. Unverified content must not ship in production. |
| C-09 | No personal data is collected, stored off-device or transmitted. |

## 4. Functional requirements

### 4.1 Language
- **FR-L1** Supports Somali (`so`), Arabic (`ar`) and English (`en`).
- **FR-L2** On first launch the app uses the device locale if it is supported, otherwise Somali (see decision D-05). The user changes it in Settings. (The first-run Language Selection screen was removed at the owner's request, 2026-12-23.)
- **FR-L3** The chosen language is stored and restored on every launch.
- **FR-L4** The user can change language at any time from Settings. The change applies immediately, without a restart.
- **FR-L5** In Arabic the whole layout is mirrored to RTL (navigation, icons with direction, lists, padding, back gestures).
- **FR-L6** One setting controls both interface language and content language.
- **FR-L7** Mixed-direction text, such as Arabic Surah names inside English or Somali text and Latin numerals in Arabic text, renders correctly through bidi isolation.
- **FR-L8** Material and Cupertino widgets have localized strings for all three languages. Flutter ships no Somali Material localizations, so a fallback delegate is required (risk R-03).

### 4.2 Surah list
- **FR-S1** Shows all 114 Surahs in canonical (mushaf) order, numbered 1–114.
- **FR-S2** Each row shows the Surah number, its name in the current language, its Arabic name, and its revelation type and ayah count (if included per decision D-07).
- **FR-S3** Tapping a row opens Surah Details.
- **FR-S4** Gives access to Search and Settings.
- **FR-S5** A Surah whose content is not available in the current build (dev builds only, see FR-V3) appears with a clear "content in preparation" indicator and opens a placeholder state, never empty content.

### 4.3 Surah details
- **FR-D1** Shows the Surah header: number, localized name, Arabic name, and metadata.
- **FR-D2** Shows three clearly separated sections: Overview, Commands, Prohibitions.
- **FR-D3** Commands and Prohibitions each show **0–10** items. Short Surahs show only the items they genuinely contain, with no padding to 10.
- **FR-D4** Each item visibly shows whether it is **explicit** (stated directly in the Surah) or **derived** (a lesson drawn from trusted Tafsir).
- **FR-D5** Each item shows its verse reference(s) as numbers only, for example "Āyah 4" or "Āyāt 4–6".
- **FR-D6** Each item, and the overview, can show its Tafsir source reference(s): source name, plus edition, volume and page when recorded.
- **FR-D7** If a section has no items, it shows a localized explanation instead of an empty box, for example "No explicit prohibitions are highlighted for this Surah."
- **FR-D8** Next and previous Surah navigation (decision D-08, recommended yes).

### 4.4 Search
- **FR-Q1** Searches by Surah number, by Surah name in any of the three languages, and by teaching text (overview, commands, prohibitions) in the current language.
- **FR-Q2** Matching ignores case and diacritics. For Arabic it normalizes tashkeel, tatweel, alif/hamza variants, tā' marbūṭa/hā' and alif maqṣūra/yā'.
- **FR-Q3** Results are grouped as "Surahs" and "Teachings". A teaching result opens the Surah scrolled to that item.
- **FR-Q4** Shows empty-query, no-results and loading states.
- **FR-Q5** Search runs fully offline, on an in-memory index built from bundled assets.
- **FR-Q6** Until something is typed, Search shows 25 topics (owner's request, 2026-12-26). A topic lists its teachings from all Surahs, and each opens in its Surah.

### 4.5 Settings
- **FR-T1** Language: Somali, Arabic or English.
- **FR-T2** Theme: System (default), Light or Dark.
- **FR-T3** Text size: at least 5 steps (e.g. 85 %–160 %), with a live preview. It applies to reading content and combines with the OS text scale, with a clamp so layouts never break.
- **FR-T4** All settings persist locally and apply immediately.
- **FR-T5** "Reset settings" restores the defaults (decision D-09).
- **FR-T6** A link to the About screen.
- **FR-T7** Daily reminder: off by default; the reader chooses the time, changes it or turns it off. The device's permission question appears only then.

### 4.6 About
- **FR-A1** Shows the app's purpose and how to use it.
- **FR-A2** Lists the Tafsir sources used, with editions.
- **FR-A3** States a religious disclaimer (the content review policy was removed at the owner's request on 2026-12-23): "a summary aid, not a substitute for the Quran, full Tafsir, or scholars."
- **FR-A4** Shows the app version, content version and schema version.
- **FR-A5** Privacy statement: no data collected, fully offline.
- **FR-A6** Credits for reviewers, if they consent (decision D-10), and open-source licenses (the button was removed at the owner's request on 2026-12-23; the licence texts stay bundled).

### 4.7 Content verification and release gate
- **FR-V1** Every Surah record has a verification status: `draft`, `ai_draft`, `source_checked`, `scholar_reviewed`, `translation_reviewed` or `approved` (see DATA_MODEL.md §6).
- **FR-V2** **Production** builds include and display only `approved` content. The validator in `--release` mode fails the build if any bundled Surah is not `approved`.
- **FR-V3** **Development** builds may load unapproved content. The banner once required here was removed at the owner's request (D-18, 2026-12-23), so such builds must not be distributed.
- **FR-V4** The build flavor / `--dart-define` that enables unverified content must not be usable in a store build. CI or the release script enforces this.

## 5. Non-functional requirements

| ID | Category | Requirement |
|----|----------|-------------|
| NFR-01 | Offline | 100 % of features work in airplane mode from first install. |
| NFR-02 | Privacy | No network calls. The Android manifest declares no `INTERNET` permission in release builds (decision D-03). iOS has no ATS exceptions. No identifiers are collected. |
| NFR-03 | Performance | Cold start to an interactive Surah list in ≤ 2 s on a mid-range device (e.g. a 2021 Android with 4 GB RAM). Surah Details opens in ≤ 300 ms. The search index is built in the background and does not block the UI. |
| NFR-04 | Smoothness | Scrolling holds 60 fps on mid-range devices, with no jank from JSON parsing (heavy parsing runs on an isolate). |
| NFR-05 | Size | Release APK/IPA download size stays small (target ≤ 25 MB). Bundled fonts are subset where licensing allows. |
| NFR-06 | Accessibility | WCAG 2.1 AA contrast in both themes. Every interactive element has a semantic label. Touch targets are ≥ 48 × 48 dp. Layouts are usable at 200 % text scale. Screen reader order is logical in LTR and RTL. Nothing relies on colour alone, so explicit/derived badges carry text or an icon. |
| NFR-07 | Responsiveness | Supports phones from 320 dp wide to tablets, in portrait and landscape. Readable line length is capped at about 70 characters, centred on wide screens. |
| NFR-08 | Platforms | Android minSdk = Flutter default (decision D-04), iOS ≥ 15.0 (the current project setting). |
| NFR-09 | Maintainability | Feature-first layered architecture, `flutter analyze` with zero warnings, and the lint rules in CLAUDE.md. |
| NFR-10 | Testability | Unit tests for models, repository, search normalization and the validator. Widget tests for every screen in all three languages and both themes. Integration test for the main journey. |
| NFR-11 | Content integrity | Content and code are separated. Content changes do not require code changes. Every content file is validated in CI. |
| NFR-12 | Localization quality | No hard-coded user-facing strings. 100 % key coverage in all three ARB files, enforced by a test. |
| NFR-13 | Security | No dynamic code loading. Assets are read-only. Release builds are obfuscated, with symbols kept privately. |

## 6. Acceptance criteria (product level)

The product is accepted for release when **all** of these are true and have been **actually verified**:

1. All 114 Surah content files exist, pass the validator in `--release` mode, and are `approved` with a complete review record.
2. Every command and prohibition item has at least one valid verse reference, and every `derived` item has at least one Tafsir source reference.
3. No screen displays Quranic verse text. This is checked by manual review plus a validator rule that rejects Arabic text above the length threshold in reference fields (see DATA_MODEL.md §7).
4. The app runs with networking disabled on a physical Android device and a physical iPhone, and every screen works.
5. A network-traffic inspection (proxy or Android network profiler) during a full session shows zero requests.
6. All screens are verified in so/ar/en × light/dark × text scale 100 %/200 %, with RTL correct in Arabic.
7. `flutter analyze` shows 0 issues, all automated tests pass, and the integration test passes on both platforms.
8. TalkBack (Android) and VoiceOver (iOS) can complete the journey: language → list → details → search → settings.
9. The About screen lists sources and the disclaimer (the review policy was removed at the owner's request, 2026-12-23).
10. The store privacy declarations (Google Data Safety, Apple Privacy Nutrition Label) state "no data collected", and that matches the actual behaviour.

## 7. Assumptions

- A-01 The app's display name is "Hanuun Quraan" (chosen by the owner, 2026-12-23). The final name per language is decision D-01.
- A-02 Arabic is the **master language** for content drafting because all four Tafsir sources are Arabic. Somali and English are translations reviewed against the Arabic (decision D-06).
- A-03 Qualified reviewers (Tafsir knowledge, and bilingual for Somali/English) will be available. The app cannot release without them.
- A-04 The owner can obtain the Tafsir sources in specific identifiable editions, so references can include edition, volume and page.
- A-05 The ayah numbering standard is Hafs ʿan ʿĀṣim (Madinah mushaf, 6,236 ayāt).
- A-06 One setting covers both interface and content language.

## 8. Open decisions

| ID | Decision | Recommendation |
|----|----------|----------------|
| D-01 | Final app name per language and store listing | "Hanuun Quraan" for all, with localized subtitle |
| D-02 | Remove the unused `web/` and `windows/` platform folders | Remove in Phase 2 (reduces maintenance; out of scope) |
| D-03 | Strip `INTERNET` permission from the release manifest | Yes. Debug keeps it (Flutter tooling needs it). |
| D-04 | Android minSdk | Keep the Flutter default (currently 21+ / per Flutter 3.47) unless device data suggests otherwise |
| D-05 | Default language when the device locale is unsupported | Somali (primary audience) |
| D-06 | Master content language | Arabic |
| D-07 | Show revelation type (Makki/Madani) and ayah count | Yes, from verified metadata (`surah_meta.json`) |
| D-08 | Next/previous Surah navigation on the details screen | Yes |
| D-09 | "Reset settings" option | Yes |
| D-10 | Name reviewers publicly | Only with written consent; otherwise a generic credit |
| D-11 | Partial release (fewer than 114 approved Surahs) | **Owner decision.** Recommendation: no partial release. Ship only when all 114 are approved, or ship with a clearly labelled "in preparation" state, which needs explicit approval. |
| D-12 | Bundle ID / applicationId (currently `com.example.hanuunkaquraanka`) | Must change before any store build; owner supplies the reverse domain |
| D-13 | Fonts | **Decided in Phase 3:** Inter (so/en), Noto Sans Arabic (Arabic UI), Noto Naskh Arabic (Arabic reading); SIL OFL, bundled locally. See DESIGN_SYSTEM.md §3 |
| D-14 | Digits in the Arabic UI (Western 0-9 vs Eastern Arabic ٠-٩) | Western digits everywhere; owner to confirm |
| D-15 | Error-report contact shown in About (email as plain text, or none) | Plain-text contact address supplied by the owner |
| D-16 | Location of these docs | Placed in the Flutter project root (`hanuunkaquraanka/`), the de-facto project root; move if the owner prefers the outer folder |
| D-17 | Backup of the reader's data (Phase 27, requested by the owner) | A local, unencrypted JSON file chosen in the system file screen; add or replace; no upload |
| D-18 | "Draft, not approved" notices in the app | Removed from the list and Surah pages at the owner's request (2026-12-23). Approval gates unchanged: release builds show no unreviewed text |
| D-19 | Reminders and daily notification (requested by the owner, 2026-12-23) | Local notifications only, through our own native code; permissions `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`; no exact-alarm permission, so the notification may come some minutes late |
