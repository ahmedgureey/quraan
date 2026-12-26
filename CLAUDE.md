# CLAUDE.md — Permanent Project Instructions

Hanuun Quraan is an **offline** Flutter app for Android and iOS. It summarises the key teachings (overview, up to 10 commands, up to 10 prohibitions) of all 114 Surahs in **Somali, Arabic and English**.

Read these first: `REQUIREMENTS.md`, `SCREEN_FLOW.md`, `DATA_MODEL.md`, `ROADMAP.md`, `DESIGN_SYSTEM.md`. Before touching religious content, also read `CONTENT_GUIDELINES.md`, `CONTENT_VERIFICATION_WORKFLOW.md` and `TAFSIR_SOURCES.md`.
Current phase: **Phase 27 (technical reliability, validation and maintenance) complete; awaiting owner approval. Phase 23 was skipped by the owner; Phases 23 and 28 are NOT authorized.** All 114 Surahs hold AI-assisted drafts (Phase 10), audited by AI (Phase 11), translation-reviewed by AI (Phase 12) and proofread by AI (Phase 13). Phase 14 connected them to the app with an approval gate per Surah and per language (DATA_INTEGRATION_REPORT.md); Phase 15 completed Surah search and navigation (SEARCH_IMPLEMENTATION_REPORT.md); Phase 16 completed settings and the reading text size (SETTINGS_IMPLEMENTATION_REPORT.md); Phase 17 polished the UI (UI_UX_AUDIT_REPORT.md); Phase 18 covered responsive layout and accessibility (ACCESSIBILITY_AUDIT_REPORT.md); Phase 19 audited and tested offline operation (OFFLINE_AUDIT_REPORT.md); Phase 20 optimised theme rebuilds and Surah Details rendering (PERFORMANCE_OPTIMIZATION_REPORT.md); Phase 21 audited security and privacy (SECURITY_REPORT.md, PRIVACY_POLICY.md); Phase 22 tested the whole app and fixed 4 bugs (TEST_REPORT.md, BUG_TRACKING_REPORT.md); Phase 24 added favorites, bookmarks, history, reading position, notes, sharing and random Surah (USER_FEATURES_REPORT.md); Phase 25 added focus mode, line spacing, text width, Arabic font choice, keep screen on and back to top (READING_EXPERIENCE_REPORT.md); Phase 26 added draft introductions, themes, lessons, revelation context and related Surahs (SURAH_EDUCATION_CONTENT_REPORT.md); Phase 27 added JSON Schemas, integrity and completeness checkers, recovery from damaged data and storage, and a local backup file (PHASE_27_TEST_REPORT.md). Nothing is reviewed by a human; every Surah stays `draft`, every language `translated`, so a release build shows no religious text. On-device checks are pending (no emulator or device). Never start a new phase without explicit owner approval.

---

## 1. Non-negotiable rules

1. **Never display Quranic verse text** (Arabic or translated). Verse **numbers** only.
2. **Never fabricate religious content**: teachings, verse references, Tafsir references, page numbers, quotations or reviewer sign-offs.
3. **Never write or generate the 114 Surahs' religious content** unless the owner explicitly asks. Any AI-produced religious text must be marked `"status": "draft"` with `"aiAssisted": true`, and is unverified until humans complete the lifecycle in DATA_MODEL.md §6. Never set a status beyond `draft` on your own, and never fill `reviewedBy`/`reviewedAt`.
4. **Never change a verification status** or edit `verification.history` to claim a review happened. Never fill `approvedContentVersion`/`approvedContentHash`, never recompute a hash to silence `APPROVAL_INVALIDATED`, and never invent reviewer IDs (`R-NN`) or dates.
5. **Unverified content never ships.** Do not weaken `scripts/validate_content.dart --production`, the `kAllowUnverifiedContent` gate (`ALLOW_UNVERIFIED` dart-define) or the release-script guard. Store builds must never pass `--dart-define=ALLOW_UNVERIFIED=true`.
6. **Offline only.** No network calls, no backend, no Firebase/Supabase, no remote APIs, no analytics, ads or tracking, no crash reporters that send data. No `google_fonts` (it fetches at runtime), so bundle fonts as assets.
7. **No database** (no SQLite, sqflite, drift, Hive, Isar, ObjectBox). Content = bundled JSON. Settings and the reader's own data = `shared_preferences`.
8. **No auth/accounts.** No features outside REQUIREMENTS.md §2.1 without approval.
9. **Never claim a check passed that you did not run.** Report the actual command output. If something wasn't run (no device, no simulator on Windows), say so.
10. Test fixtures use obvious placeholder text (`PLACEHOLDER`, lorem-style). Never put real-looking religious statements in fixtures.

## 2. Project facts

- Flutter project root: `D:\hanuunka quraanka\hanuunkaquraanka` (package `hanuunkaquraanka`).
- Flutter 3.47.7 stable, Dart SDK `^3.13.5`. Dev machine: Windows (iOS builds need a Mac, see R-06).
- Targets: Android, iOS (min iOS 15.0). `web/` and `windows/` exist from the template but are **not supported targets** (D-02).
- Package ID is currently `com.example.hanuunkaquraanka` and must change before any store build (D-12).
- Git initialised in Phase 2 (branch `main`). Commit only when the owner asks.
- Windows build environment quirks (see PROJECT_SETUP_REPORT.md): Developer Mode needed for plugin symlinks; `kotlin.incremental=false` in `android/gradle.properties` (pub cache on C:, project on D:); Java/Gradle cannot open loopback sockets inside Claude's own shell, so Android builds must run in the user's Terminal panel or their own terminal.

## 3. Architecture

Feature-first, with thin layers. Plain Flutter state management: `ChangeNotifier` + `ListenableBuilder`, and a small `InheritedWidget` scope (`app/app_scope.dart`) for dependency access. **No state-management or DI package** unless approved. Folders exist only when they contain real code: no empty boilerplate.

```
lib/
  main.dart                     # bootstrap: prefs → SettingsController → HanuunkaApp
  app/
    app.dart                    # MaterialApp: locale, delegates, theme, textScaler, routes
    routes.dart                 # AppRoutes names + onGenerateRoute + typed args
    app_scope.dart              # InheritedWidget exposing controllers/services
  core/
    constants/                  # AppLanguage, pref keys, asset paths, text-scale steps
    theme/                      # tokens (colors, typography, spacing, icons) + AppTheme (see DESIGN_SYSTEM.md)
    utils/                      # pure helpers (text scaling; later: search normalizer, bidi)
    localization/
      arb/                      # app_en.arb (template), app_ar.arb, app_so.arb
      generated/                # gen-l10n output (committed; do not edit by hand)
      somali_fallback_localizations.dart
    widgets/                    # shared widgets (badges, section headers, state views, banner)
  data/
    content_exception.dart      # typed content errors (pure Dart)
    models/                     # immutable pure-Dart models, strict hand-written fromJson
    repositories/               # settings_repository, surah_repository (JsonSurahRepository + search)
    services/                   # local_json_service (asset bundle + jsonDecode), preferences_opener, native channels
    validators/                 # surah_validator, json_schema, data_integrity, content_completeness (pure Dart, used by scripts/ and tests)
  features/
    splash/  surah_list/  surah_details/  search/  settings/  about/  library/  backup/  reminder/  topics/
      <feature>_screen.dart
      <feature>_controller.dart # only if the screen has logic beyond simple state
      widgets/                  # only when the feature needs private widgets
assets/
  data/     metadata.json  surah_index.json  reminders.json  topics.json  surahs/001.json…114.json
  fonts/    (+ OFL license files)   icons/   images/
schemas/    JSON Schemas of the content files (not bundled)
scripts/    validate_content.dart, check_data_integrity.dart, check_completeness.dart   (pure-Dart CLIs; see DATA_MODEL.md §7)
test/       unit/  widget/  helpers/  (Phase 3: content/  fixtures/content/)
integration_test/
```

Layer rules:
- `features/*` may depend on `data/`, `core/` and `app/`. A feature never depends on another feature's internals, except the app-wide `features/settings/settings_controller.dart`, `features/library/user_data_controller.dart`, `features/library/user_data_messages.dart`, `features/reminder/daily_reminder.dart` and `features/reminder/reminder_dialog.dart`. Navigate only through `app/routes.dart`.
- `data/` never builds widgets. It may import `foundation.dart` and `services.dart`, and `material.dart` only for value types such as `ThemeMode`.
- Asset loading uses `LocalJsonService`: `bundle.load` + `utf8.decode` (not `loadString`, which moves strings over 50 KB to an isolate and hangs widget tests; found in Phase 9 with the 65 KB Al-Baqarah file). `JsonSurahRepository` caches the index and up to 8 parsed Surahs (LRU).
- Business logic lives in controllers/repositories, not in `build()` methods.
- Surah files are parsed on the main isolate (largest is ~76 KB, `002.json`, about 1.3 ms in AOT; Phase 20). Move parsing to an isolate (`Isolate.run`) only if real files exceed ~200 KB.

## 4. Dependencies

**Allowed (justified):**
| Package | Why |
|---------|-----|
| `flutter_localizations` (SDK) | Material/Cupertino localizations, RTL |
| `intl` | required by gen-l10n; version pinned by the Flutter SDK |
| `shared_preferences` | local settings persistence |
| `flutter_lints` (dev) | lints |
| `flutter_test`, `integration_test` (SDK, dev) | testing |

(`cupertino_icons` was removed in Phase 2 as unused.)

Adding **any** other package needs owner approval and a row in this table. It must: work offline, make no network calls, collect no data, be actively maintained and support Android and iOS. Prefer writing 50 lines of code over adding a dependency.

## 5. Coding standards

- Lints: `flutter_lints` plus stricter rules (to be added in Phase 2): `prefer_const_constructors`, `prefer_final_locals`, `always_declare_return_types`, `avoid_print`, `require_trailing_commas`, `directives_ordering`, `prefer_single_quotes`, `unawaited_futures`, `use_build_context_synchronously`.
- `flutter analyze` must report **0 issues** before any task is called done.
- Format with `dart format .`.
- Null-safe, immutable models (`final` fields, `const` constructors, `final class` / `sealed` where useful).
- Naming: files `snake_case.dart`, one public widget per file for screens.
- No hard-coded user-facing strings. Everything goes through `AppLocalizations`. Content text comes from JSON.
- Use **directional** APIs only: `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `TextAlign.start/end`, `BorderRadiusDirectional`. Never `left/right` for layout. Use `Icons` with `matchTextDirection` where direction matters (arrows, chevrons).
- Wrap mixed-direction strings (Arabic names inside LTR text, user queries) with bidi isolation (`Directionality` or `\u2068…\u2069`).
- Accessibility: `Semantics(header: true)` for section titles, labels on icon buttons and badges, 48 dp targets, and never colour-only meaning.
- Text scaling: never fix heights on text containers. Test at 2.0.
- No `print`. Use `debugPrint` only in debug-guarded code.
- Comments explain *why*, not *what*. No dead code or commented-out blocks.

## 6. Localization

- Languages: `so` (Somali), `ar` (Arabic, RTL), `en` (English). One setting controls UI and content language.
- gen-l10n with `lib/core/localization/arb/app_en.arb` as the template. Every key needs a `@key` description for translators.
- The ARB parity test must pass: same keys and placeholders in all three, with no empty values.
- Somali: Flutter lacks `so` Material/Cupertino localizations, so use the custom fallback delegates in `core/localization/somali_fallback_localizations.dart` (verified missing in Flutter 3.47.7).
- Fonts (D-13, decided in Phase 3): Inter for Somali/English, Noto Sans Arabic for Arabic UI, Noto Naskh Arabic for Arabic reading text and Arabic Surah names. All bundled in `assets/fonts/` with OFL licenses. Never add `google_fonts`.
- Religious terminology must follow the content style-guide glossary. Don't freely re-translate religious terms in UI strings.

## 7. Content and data

- Schema: `DATA_MODEL.md`, currently **v2** (Phase 12: per-language translation records). A schema change requires a version bump, a validator update, a fixture update and owner approval.
- Content is edited only as JSON in `assets/data/`. Never hard-code content in Dart.
- After any content or fixture change, run `dart run scripts/validate_content.dart`. Release builds run it with `--production`.
- `surah_index.json` must stay in sync with the Surah files (the validator checks names, ayah counts, revelation and status).
- Verse references are numbers validated against the index ayah counts, which must come from a cited standard reference, never memory.
- Screens never parse JSON: content comes only through `SurahRepository` (`lib/data/repositories/surah_repository.dart`). Models and the validator are pure Dart (no Flutter import), so the CLI can reuse them.
- Sample/placeholder data may cite only the `sample` pseudo-source, never a real Tafsir work.
- Tafsir references: source ID plus optional edition volume/page, filled in only when a human has confirmed them. No verbatim quotations from Tafsir works.

## 8. Testing

- Unit: models, repositories, settings, normalizer, search index, validator.
- Widget: every screen in so/ar/en, light/dark, text scale 1.0 and 2.0. Check for no overflow (`tester.takeException()` is null) and correct `Directionality`.
- Content: validator against good and bad fixtures.
- Integration: journeys J1–J5 (SCREEN_FLOW.md §3).
- Commands:
  ```
  flutter analyze
  flutter test
  dart run scripts/validate_content.dart          # add --production for the release gate
  dart run scripts/check_data_integrity.dart
  dart run scripts/check_completeness.dart        # --details lists every item
  flutter test integration_test -d <device>   # needs a device/emulator; the same journeys run in test/widget/data_journeys_test.dart
  ```
- When a test can't be run in the current environment (e.g. iOS on Windows), state it explicitly in the report.

## 9. Workflow

1. Work phase by phase as in ROADMAP.md. **Stop at the end of each phase and wait for owner approval.**
2. Before coding, re-read the relevant section of REQUIREMENTS / SCREEN_FLOW / DATA_MODEL.
3. Small, focused changes. Commit only when the owner asks (git is set up in Phase 2).
4. Definition of done for any task: analyze clean, tests pass (actually run), validator passes, the docs are updated if behaviour or schema changed, and the report lists anything unverified.
5. Record new decisions in REQUIREMENTS.md §8 and new risks below.

## 10. Risks and blockers (maintained list)

| ID | Type | Description | Mitigation |
|----|------|-------------|-----------|
| B-01 | Blocker | No qualified Tafsir reviewer and bilingual (so/en) reviewers identified. Content cannot be approved, so no production release. | Owner to recruit; start with a pilot of short Surahs |
| B-02 | Blocker (release) | Package ID and app name not decided (D-01, D-12); release is signed with the debug key (Phase 21, SECURITY_REPORT.md S2) | Decide the ID and name; create an upload keystore outside the repo |
| B-03 | Blocker (release) | Exact Tafsir editions not identified, so page references and the About screen can't be completed | Owner selects editions |
| R-01 | Risk | Scholarly disagreement on the "most important" selection or explicit/derived classification | Style guide + scholar has final say; document criteria |
| R-02 | Risk | Translation drift: Somali/English meaning diverges from the Arabic master | Bilingual review stage; glossary; W05 warning |
| R-03 | Risk | No Somali in `GlobalMaterialLocalizations`/`Cupertino`; `intl` date/number data for `so` may be incomplete | Custom fallback delegates; avoid locale-specific date formatting; verify in Phase 2 |
| R-04 | Risk | Arabic font rendering/line-height differs across Android and iOS | Bundle the font; test on real devices |
| R-05 | Risk | Accidental inclusion of verse text in content | W03 heuristic + mandatory human review |
| R-06 | Risk | Dev machine is Windows, so iOS builds/tests need macOS (local Mac or CI macOS runner) | Arrange Mac access before Phase 6 |
| R-07 | Risk | Store review: religious apps may need accurate content claims; privacy labels must match behaviour | Accurate listings; no-network verification |
| R-08 | Risk | AI-generated drafts may contain plausible but unsupported claims or invented references | AI content stays `draft` with `aiAssisted: true`; source check by a human against the actual book |
| R-09 | Risk | Content track much longer than engineering (114 Surahs × 3 languages × multi-stage review) | Start the Content Track right after the P3 schema freeze; batch by length |

## 11. Design system rules (Phase 3)

- Read `DESIGN_SYSTEM.md` before building UI. Use components from `lib/core/widgets/` before writing new ones.
- **No hard-coded colours, font sizes, spacing or icons in screens.** Use `Theme.of(context).colorScheme`, `context.colors`, `context.typography`, `AppSpacing`/`AppRadius`/`AppLayout` and `AppIcons`.
- Themes are per language: `AppTheme.light(language)` / `AppTheme.dark(language)`.
- Separate items (Surah rows, teachings, related Surahs) and groups of settings go on `AppCard`/`RowGroup`; long paragraphs never do. At most one emerald `HeroPanel` per screen, no cards inside cards, no shadows or gradients (redesign of 2026-12-23, DESIGN_SYSTEM.md §1).
- Meaning is never carried by colour alone (icon + text as well).
- Every new component gets a widget test, including the overflow matrix (`expectNoOverflowEverywhere` in `test/helpers/component_harness.dart`: 320dp × 2.0× × so/ar/en × light/dark).
- New colour tokens must be added to `test/unit/color_contrast_test.dart`.
- The design showcase (`features/dev_showcase/`) is guarded by `kDesignShowcaseEnabled`. Never reference it outside that guard, so release builds keep tree-shaking it.

## 12. Surah index rules (Phase 6)

- `surah_index.json` and the 114 Surah files' metadata are generated by `scripts/build_surah_index.dart` from Tanzil + Quran.com (cross-checked; the script refuses to run if they differ). Never hand-edit numbers, ayah counts or Arabic names, and never fill them from memory.
- Somali names follow the documented rule in SURAH_INDEX_REPORT.md §3 (proposed, pending native review). Change them only via the script (`somaliOverrides`) so files and index stay in sync.
- A Surah without written teachings is `"contentStatus": "pending"` with no text at all. Never fill pending sections with invented teachings, and never show "no items" for pending content.

## 13. Localization rules (Phase 7)

- All user-facing text comes from `AppLocalizations` (ARB files in `lib/core/localization/arb/`). Add every new key to **all three** ARB files in the same change, with an `@description` in `app_en.arb`. Run `flutter gen-l10n` (or `flutter pub get`).
- Run `dart run scripts/validate_l10n.dart` after any UI text change; release builds run it with `--production` (untranslated values and hard-coded strings are errors there). Mark unavoidable exceptions (debug-only tools) with `// l10n-ignore: <reason>`.
- Use the glossary in LOCALIZATION_REPORT.md §4 (sentence case; e.g. "Macnaha guud", "Amarrada iyo tilmaamaha", "المراجع"). Do not invent new religious terms in UI strings.
- Locale rules live in `AppLocales` (`lib/core/localization/app_locales.dart`); screens get the language with `AppLocales.of(context)`. `SettingsController` owns the chosen language.
- Never fall back to another language for religious content; show `translationUnavailable`.
- Arabic text inside LTR screens: wrap in `LocaleTagged` (locale `ar`) for screen readers, render with `TextDirection.rtl`.

## 14. Religious content rules (Phase 8)

- Content follows `CONTENT_GUIDELINES.md` (selection, explicit vs derived classification, `nature`, flags, style, AI policy), `TAFSIR_SOURCES.md` (only `saadi`, `ibn-kathir`, `muyassar`, `mukhtasar`) and `ISLAMIC_TERMINOLOGY_GLOSSARY.md`. Start new files from `SURAH_CONTENT_TEMPLATE.json`.
- The lifecycle is `placeholder → draft → under_review ⇄ revision_required → verified`, recorded append-only in `verification.history` (`CONTENT_VERIFICATION_WORKFLOW.md`). Only a human scholar sets `verified`.
- Every change to reviewable content increments `contentVersion` and clears the approval fields. The content fingerprint (`lib/data/validators/content_hash.dart`) makes edits after approval fail validation.
- An empty section is "In preparation" unless declared in `emptySections` by a reviewer. Never declare one without a real review, and never pad short Surahs. The seven sections that were empty (094, 097, 104, 106, 109, 110, 111) were drafted at the owner's request on 2026-12-24, one derived teaching each from a Tafsir passage actually read; a scholar decides whether they stay.
- Edition details stay `null` until a person confirms them from the actual book. The candidates in TAFSIR_SOURCES.md §4 are not facts.
- Placeholder or sample data must stay labelled (`PLACEHOLDER` / `KU-MEEL-GAAR` / `مؤقت`) and must never claim a review.

## 15. Pilot content rules (Phase 9)

- Surahs 001, 002, 103 and 112 hold AI-assisted **draft** religious content (`aiAssisted: true`, empty review history). Never raise their status, fill approval fields or add history entries on a reviewer's behalf.
- Research evidence lives in `content/pilot/` and PILOT_REVIEW_MATRIX.md, never in `assets/`. Every new claim needs a source passage actually read (record the copy and access date); never draft from model knowledge alone.
- References from digital copies use `digitalReference` (provider, URL, verse, access date) and leave `location` empty; `UNTRACEABLE_REFERENCE` guards this.
- Do not prepare content for other Surahs until the owner approves Phase 10.

## 16. Content production rules (Phase 10)

- Work only on the batch the owner explicitly authorizes (ROADMAP.md Phase 10). Never start the next batch on your own.
- Research tools: `tool/research/fetch_tafsir.dart` (downloads the four Tafsir texts into the git-ignored `tool/research/cache/`) and `tool/research/verses.dart`. Development only; `lib/` must never use them (guarded by `offline_guard_test.dart`). Never commit downloaded Tafsir text.
- Per Surah: research document in `content/research/NNN-<name>.md`, JSON draft, validation, then `dart run scripts/content_tracker.dart`. CONTENT_PRODUCTION_TRACKER.md is generated; edit only `content/tracker_notes.json` by hand. A test fails if the tracker is stale.
- Batch report: `reports/content/BATCH_10_XX_REPORT.md`. Report only research actually done and sources actually read.

## 17. Audit rules (Phase 11)

- Audit records live in `content/audit/claims/NNN.json` (outside `assets/`, never bundled). `dart run scripts/content_audit.dart` regenerates CONTENT_VERIFICATION_MATRIX.md, CONTENT_CLAIM_AUDIT.md, CONTENT_CORRECTIONS_LOG.md and `reports/audit/` (never edit those by hand). `--check` (also a test) fails if a claim has no record or a document is stale.
- An AI audit result of `verified` means "supporting text was found in the cached copy". It never sets a status, never fills a review field, and is never a source check or approval. A test fails if any status is above `draft` or any history or approval field is filled.
- Do not set `under_review`: the status must match a real reviewer's history entry (`R-NN`), and none exists (B-01).
- Any later change to a Surah's teachings: update its audit record (keep `original`), raise `contentVersion` once, and re-run `content_audit.dart`.
- Before writing Arabic content, run `dart run tool/research/verse_overlap.dart 4` (needs the cache): no run of 4+ words of Quranic wording. Keep drafting notes out of user-facing text (CONTENT_GUIDELINES §15).
- Arabic verse-wording check: `verse_overlap.dart` reads the verses quoted by both al-Sa'di and Ibn Kathir (Phase 12).

## 18. Translation rules (Phase 12)

- Translation status per language lives in `verification.translations.<lang>` (DATA_MODEL.md §5.3): `not_translated → translated → language_reviewed → meaning_reviewed → approved`. AI may set only `translated` (with `aiAssisted: true`). The other steps need a real reviewer's history entry with `language` and `translationStatus`; never write one.
- `sourceHash` links a translation to the Arabic it was checked against. Run `dart run scripts/translation_link.dart --languages <langs> <from>-<to>` only after the so/en text was actually re-checked against the current Arabic; never to silence `TRANSLATION_SOURCE_CHANGED`. `--list` shows stale links.
- Any change to so/en text: add the issue (with `before`/`after`) to `content/translation/review/NNN.json`, raise `contentVersion` once, then run `dart run scripts/translation_review.dart` (and `--check`, also a test). Generated: TRANSLATION_VERIFICATION_MATRIX.md, TRANSLATION_ISSUES_LOG.md, `reports/translation/`.
- Never change the Arabic to fit a translation. Arabic meaning problems stay `open` for the scholar. Terms follow MULTILINGUAL_GLOSSARY.md and `content/translation/glossary.json`.

## 19. Proofreading rules (Phase 13)

- Proofreading records live in `content/proofreading/NNN.json` (DATA_MODEL.md §7.3), one item per claim. Every edit to so/ar/en text gets an entry with the exact `before` and `after`. Several edits to one field form a chain: the first `before` is the pre-Phase-13 text (the baseline the audit and translation checks undo to), and the last `after` must equal the current text.
- The AI tracks (`so`, `ar`, `en`, `crossLanguage`) may be at most `corrected`. `languageReview` and `meaningReview` stay `pending` until a real reviewer exists. Never write `humanReview`, a reviewer ID or a date. The `reviewer` field must say it is AI and not a human.
- Somali spelling is the owner's choice (2026-12-23): r, not dh, between vowels and at the end of words of the *yeer, gaar, xir, yiri, caro, ciriiri, miro* kind (*indho, dhexdhexaad, gabdho, kordhi* keep dh); *nimco, Nabiga, dambi, weydii, abaalmarin*; past tense -ay (*siiyay*), not -ey.
- Religious doubts are findings (`kind: religious`), never edits. Never change classification, references or the strength of a ruling while proofreading.
- After any text change: raise `contentVersion` once, re-link translations only after so/en were re-checked against the Arabic, then run `dart run scripts/proofreading.dart` (and `--check`, also a test), `translation_review.dart`, `content_audit.dart` and `content_tracker.dart`.
- Arabic: verse references in 0–9; Arabic punctuation (، ؛ ؟); content is fully vocalised (owner's request, 2026-12-23; ARABIC_LINGUISTIC_VERIFICATION_REPORT.md): give new or edited Arabic full tashkeel, and change marks only through a proofreading entry. `POSSIBLE_VERSE_TEXT` therefore appears on almost every text and proves nothing. Write a verse range as «الآيات من 22 إلى 39», not «22–39»: in RTL the dash range can break badly. Run `verse_overlap.dart 4`, and remember it cannot see verses the cached Tafsir does not quote.

## 20. Data integration rules (Phase 14)

- Data flow and asset structure: OFFLINE_DATA_ARCHITECTURE.md. `surah_index.json` is the content manifest; do not add a second one.
- Two approval gates, both in `JsonSurahRepository`: `surah(n)` refuses an unverified Surah unless `allowsUnverified`, and `languageApproved(surah, language)` hides a language whose translation record is not `approved`. Never weaken either, and never fall back to another language.
- The integration journeys live in `test/helpers/data_journeys.dart`, shared by `test/widget/data_journeys_test.dart` (runs in `flutter test`) and `integration_test/app_test.dart` (device). Change them in one place.
- Windows desktop cannot run `integration_test` here until Developer Mode is on (plugin symlinks).

## 21. Search and navigation rules (Phase 15)

- Surah search is `SurahSearchIndex` (`lib/data/repositories/surah_search_index.dart`, re-exported by `surah_repository.dart`): built once from the cached index, matching numbers and so/ar/en names through `normalizeForSearch` and `looseLatinKey` (`lib/core/utils/text_normalizer.dart`). Never read Surah files while searching.
- Open a Surah from a list with `openSurah(context, number)` (`lib/app/routes.dart`); prev/next keeps `pushReplacementNamed`.
- Teaching-text search is `TeachingSearchIndex` (`lib/data/repositories/teaching_search_index.dart`), built once per language by `SurahRepository.teachingSearchIndex` with the **same gates** as `surah()` and `languageApproved()`; it reads the Surah files in the background (never through the LRU cache) and matches from 3 normalised characters. Highlights are widened to whole words so Arabic words are never split into styled pieces.
- A teaching result opens the Surah with `SurahRouteArgs.focusItemId`; Surah Details scrolls its lazy list until that teaching is built.

## 22. Settings rules (Phase 16)

- Preferences: `SettingsRepository` over `shared_preferences` only (PREFERENCES_STORAGE_REPORT.md). Read values with the type-checked `_read<T>`; a missing, unknown or wrong-type value falls back to the default and must never throw.
- The app-wide text scale follows the OS only. The in-app reading size applies through `ReadingTextScale` (`lib/core/widgets/reading_text_scale.dart`) to reading content (Surah Details content, the Settings preview), never to navigation.
- Reset (D-09) restores theme, text size and the reading options (Phase 25) and keeps the language.
- "Continue reading": `PrefKeys.lastReadSurah` (1–114, validated on read), held in `SettingsController.lastReadSurah` (a separate `ValueNotifier`, so opening a Surah does not rebuild the app). Surah Details saves it after a Surah loads; Reset keeps it. Any new stored key must be added to PRIVACY_POLICY.md and `security_guard_test.dart`.

## 23. UI polish rules (Phase 17)

- Use typography tokens, not `copyWith(fontSize/fontWeight)`: `rowTitle`, `surahTitleArabic`, `teachingTitle` were added for the old overrides. `copyWith` is for state only (selected, disabled).
- Align elements beside text on the alphabetic baseline; one selected style for pick-one controls; one button component per role (`AppSecondaryButton(iconAtEnd: true)` for "Next").
- Screenshots for visual review: `flutter test tool/screenshots/capture_screens_test.dart --update-goldens` (real fonts, output in `docs/screenshots/phase17/`). Regenerate after visual changes; it is not part of `flutter test`.

## 24. Responsive and accessibility rules (Phase 18)

- Landscape is enabled on Android and iOS: every screen and dialog must fit at 640×320 with 2.0× text. Dialogs use `AlertDialog(scrollable: true)`.
- Screen-reader structure: one node per reading block and per teaching (`Semantics(container: true)`); a button inside a text block is its own node; pick-one options are radio semantics (`checked` + `inMutuallyExclusiveGroup`); tappable rows say `button: true`; AppBar already marks the title as a header.
- New screens or controls get a case in `test/widget/responsive_a11y_test.dart` (Flutter guidelines, sizes, semantics).
- Visual check at other sizes: `flutter test tool/screenshots/capture_responsive_test.dart --update-goldens` (output in `docs/screenshots/phase18/`).

## 25. Offline rules (Phase 19)

- `lib/` must not import `dart:io`, `dart:html`, `dart:js_interop` or `package:web` (guarded). Assets come from `rootBundle`; settings from `shared_preferences`.
- `INTERNET` stays in the debug and profile Android manifests only. No cleartext, network-security config or network-state permission; no iOS ATS keys, entitlements or background modes (guarded).
- New features must pass `test/widget/offline_mode_test.dart` (HTTP, sockets and DNS blocked). Add the feature to its journey.
- The web build uses Flutter's CDN (OFFLINE_AUDIT_REPORT.md W1); web is not a supported target.

## 26. Performance rules (Phase 20)

- `AppTheme.light/dark` are cached; never build `ThemeData` elsewhere per build (an unequal theme animates the whole app).
- Long pages are a `ListView` of separate blocks, never one big `Column` inside a list. Tests reach content below the fold with `scrollTo` (`test/helpers/test_app.dart`).
- Measure before optimizing: `tool/perf/benchmark.dart` for the data layer; `test/widget/performance_test.dart` guards the theme cache, lazy lists and leaks.

## 27. Security and privacy rules (Phase 21)

- Release Android requests only the two permissions of the daily reminder (§33); only the launcher activity is exported; no deep links. iOS has no usage descriptions, URL schemes or entitlements. Guarded by `test/unit/security_guard_test.dart`.
- Backup is off on Android (`allowBackup="false"` + `res/xml/data_extraction_rules.xml`). Keep PRIVACY_POLICY.md and the About text true when anything about stored data changes.
- Only the documented `PrefKeys` are stored (settings, last-read Surah, and the `user.v1.*` data of Phase 24; DATA_MODEL.md §10). No logging in `lib/`; technical error details only under `kDebugMode`.
- Never commit signing material; release still uses the debug key (SECURITY_REPORT.md S2) until the owner provides an upload keystore.

## 28. Testing and bug rules (Phase 22)

- Record every bug in BUG_TRACKING_REPORT.md (ID, steps, expected, actual, severity, root cause, fix, retest) and add a test that fails without the fix.
- Search ignores a leading "Surah" word (en/so/ar) and treats only an all-digit query as a number. The app lists each Surah once and in order whatever the index says (`SurahIndex.tolerant`, Phase 27); the strict `SurahIndex.fromJson` stays for the validator.
- The Phase 22 user journeys live in `test/widget/user_journeys_test.dart` (J1–J3) and `offline_mode_test.dart` (J4–J5). `integration_test/` has never run on a device; say so until it has.
- Do not start Phase 23 before the owner approves it.

## 29. User data and sharing rules (Phase 24)

- The reader's data goes through `UserDataRepository` / `UserDataController` (`AppScope.userData`), keyed by Surah ID. Reading skips bad entries and never throws; every write returns whether it was stored, and the UI must report a failure.
- **Sharing needs approval in every build:** `canShareSurah` requires a `verified` Surah and an `approved` translation, and ignores `ALLOW_UNVERIFIED`. `buildSurahShareText` throws otherwise. Never weaken this. Shared text is word for word, with verse numbers, explicit/derived label and sources; notes are never shared.
- Sharing uses our own channel (`ShareService`, `MainActivity.kt`, `AppDelegate.swift`), not a package. Change the three together.
- Blocks of Surah Details carry a `ValueKey<String>` (section, `overview-text`, teaching ID). They are the anchors of the saved reading position and of search focus: keep them stable. A search focus wins over a saved position.

## 30. Reading experience rules (Phase 25)

- Preferences are `ReadingPreferences` (`lib/core/constants/reading_preferences.dart`) inside `AppSettings`; both Settings and the sheet on a Surah use the one `ReadingOptions` widget.
- The text width option, the Privacy row in Settings and the licences button in About were removed at the owner's request (2026-12-23). The note's menu entry and its text on the Surah page were removed too; the button that opens the note, and My library, remain. Do not add them back unasked. The font licence files stay bundled (OFL), and About keeps its text on offline use and stored data.
- Reading styles reach content only through `ReadingTextScale` → `ReadingTypography`; `context.typography` picks them up. Never build a `ThemeData` for them.
- A new Arabic font needs an open licence that allows bundling, its licence file registered, a row in ARABIC_FONT_AUDIT.md and an entry in `arabic_fonts_test.dart`. Do not subset or modify fonts with Reserved Font Names.
- The "draft, not approved" notices on the Surah list and Surah pages were removed at the owner's request (2026-12-23). Do not add them back unasked. The approval gates stay, so unreviewed text must never reach a release build.
- The "Content verification" section of About was removed at the owner's request (2026-12-23). Do not add it back unasked. "Fur Suurada" / "افتح سورة" / "Open a Surah" above the list is a heading, not a button: the random Surah was removed at the owner's request (2026-12-24).
- Focus mode never hides references, the explicit/derived label or previous/next, and its exit never hides from screen-reader users.
- Also removed at the owner's request (2026-12-23), do not add back unasked: the focus mode and keep-screen-on switches in the reading options (focus mode stays in the Surah menu; keeping the screen on is gone, native code included), the Settings rows "Backup and restore" and "Tafsir sources" (the sources stay in About), and the first-run language screen.
- First run: the splash shows only the logo, the name and one line for `SplashScreen.firstRunTime`, saves the device's language (Somali if unsupported) and opens the Surah list. Later runs do not wait. The language is changed in Settings.
- Settings is one page without scrolling at normal text size on a 360x800 phone, in Arabic on 412x915 (owner's request, 2026-12-23; `settings_one_page_test.dart`): keep it compact. Its Contact card shows the owner's WhatsApp number and email (`app_constants.dart`); a tap opens WhatsApp or the email app (Gmail first) through our own channel (`ContactService`, `MainActivity.kt`, `AppDelegate.swift`: change the three together), and copies the text where there is no such app. No package, no web link, no copy icon.
- The app's name is "Hanuun Quraan" (owner, 2026-12-23), in Arabic هداية القرآن. The package ID, channel names and the backup file's `format` value keep the old spelling: changing `format` would make older backup files unreadable.
- The label under the app icon (AndroidManifest, `CFBundleDisplayName`) has a hair space, U+200A, instead of a normal one, so the whole name has more room (owner, 2026-12-24). Inside the app the space is normal.
- Focus mode is called "Shaashad buuxda" / "ملء الشاشة" / "Full screen" in the UI (owner, 2026-12-24). The Surah menu also changes the language, with one tap.
- In Somali the device is always "taleefanka", not "qalabka" or "aaladda" (owner, 2026-12-26).
- Previous and next Surah are always the same size when side by side (`responsive_a11y_test.dart`).

## 31. Educational content rules (Phase 26)

- Educational content lives in `assets/data/education/NNN.json` (DATA_MODEL.md §11), built from `content/education/*.txt` by `dart run tool/research/education_builder.dart` (needs the Tafsir cache). Edit the sheets, not the JSON, until a file has a review record; the builder then refuses to overwrite it.
- Every statement needs a reference with a `topic` to a passage actually read. Mark a lesson `explicit` only when the verses say it; otherwise `inferred`.
- Revelation context: only what a cited source reports, with the grade that source supports (`authentic`, `reported`, `disputed`, `weak`). Never raise a grade from general knowledge. No separate Asbab al-Nuzul work has been consulted; say so until one has. Update REVELATION_CONTEXT_VERIFICATION.md with every change.
- The content passes the same gates as the Surah (verified file, approved language); a missing or broken file never blocks the Surah.

## 32. Reliability and backup rules (Phase 27)

- `schemas/` describes the content format. Change a schema together with the Dart model, the validator and DATA_MODEL.md. Our validator throws on a keyword it does not know: add support, never remove the check.
- The checkers only report. Never fill an "undecided" section to make the list shorter, and keep missing content apart from unapproved content.
- One damaged file must not take the rest of the app with it, and must never be hidden: show a notice. Damage never opens an approval gate.
- Never overwrite or delete a saved value that could not be read: `UserDataRepository` first copies it to `recovery.v1.<key>`, and only the reader deletes that copy.
- A backup holds the reader's data and settings only, never Surah content. A new kind of saved user data goes into `UserBackup` (raise its version if old apps could not read the file), its strict decoding, both restore modes and the putting-back of data after a failure.
- The backup file goes through `BackupFileService` and the system file screen. Change Dart, `MainActivity.kt` and `AppDelegate.swift` together. No storage permission, no upload.
- The backup screen is reached only from My library, when saved data could not be read (the Settings row was removed, §30).
- No repeating timer or background work, except the daily reminder (§33).
- Do not start Phase 23 or 28 before the owner approves it.

## 33. Reminder rules (owner's request, 2026-12-23)

- `assets/data/reminders.json` (DATA_MODEL.md §12) holds the short texts. Edit `content/reminders/reminders.txt` and run `dart run tool/research/reminder_builder.dart`, not the JSON. Each one shortens a teaching that is already in a Surah file, with the same verse numbers; every Surah has at least one (owner's request). About half of the Surahs hold only derived lessons: those are headed "The Surah teaches/warns", never "Allah commands/forbids". Keep texts very short and plain. New or changed texts stay `draft`, need full tashkeel in Arabic and a run of `verse_overlap.dart`, and pass the usual gates through `SurahRepository.reminders`.
- `ReminderOnOpen` wraps the home route: one reminder when the app opens and after 10 minutes away, never over a Surah. The owner wants every reader to see it, so it has no off switch and closes only with the X (or Back). Its "Waan gartay" and "Fur Suurada" buttons were removed at the owner's request; do not add them back unasked. Widget tests turn it off with `remindOnOpen: false` (the default of `launchApp`). The bell on the home screen shows a reminder at any time (`showNextReminder`). None comes twice until all have been shown (`SettingsController.nextReminder`).
- The daily notification is local: `ReminderService`, `Reminders.kt` + `MainActivity.kt`, `AppDelegate.swift` (change them together). Off by default; permission is asked only after the reader chooses a time. One inexact alarm on Android (no exact-alarm permission), 31 monthly repeating notifications on iOS. No service, no push, no package.
- The device keeps a copy of the texts; `refreshReminder` replaces it when the app opens or the language changes, and removes it when nothing may be shown.
- In Settings the names of the language and theme groups are for screen readers only: their height makes room for the reminder row on the one page.

## 34. Topic rules (owner's request, 2026-12-26)

- The 25 topics and their names were approved by the owner. Edit `content/topics/topics.txt` and run `dart run tool/research/topic_builder.dart`, not `assets/data/topics.json` (DATA_MODEL.md §13). Putting a teaching under a topic is a judgement about its meaning: the file stays `draft` until a person knowledgeable in Tafsir approves it, and never changes a teaching's text.
- Tag by the teaching's own subject, at most three topics; leave it out rather than force it into one. A new teaching needs a decision in the sheet; a removed one must leave it (the validator reports it).
- The topics stand on the search screen while nothing is typed (`TopicGrid`); `TopicScreen` lists the teachings and opens them with `openSurah(focusItemId:)`. The search field does not take the focus by itself, or the keyboard would cover the topics.
