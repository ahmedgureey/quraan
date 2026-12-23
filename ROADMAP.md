# ROADMAP — Hanuunka Quraanka

> Status (2026-12-02): **Phases 1–6 approved. Phase 7 (Multilingual System & Arabic RTL) implemented, awaiting approval for Phase 8.** On-device checks are still pending (no emulator or device).
> Phase numbering is set by the owner's phase briefs and now supersedes the original plan: P3 design system, P4 screens (sample data), P5 offline data layer, P6 complete 114-Surah index. Announced next: P7 full localization; advanced search is planned as P15. The original "Quality / Release" phases below keep their content and will be renumbered when the owner schedules them.
> Each phase ends with an owner review. No phase starts without approval of the previous one.

## Overview

```
P1 Audit & Architecture ──► P2 Foundation ──► P3 Design System ──► P4 Screens (sample) ──► P5 Data Layer + Search
                                                   │                                              │
                                                   ▼                                              ▼
                                   C  Content Track (114 Surahs, long-running) ─────► P6 Quality, A11y & RTL hardening
                                                                                                  │
                                                                                                  ▼
                                                                                   P7 Release Preparation ──► P8 Release
```

The **Content Track (C)** runs in parallel with engineering once the schema is frozen (end of P5). It is usually the **critical path**, because it depends on qualified human reviewers.

---

## Phase 1 — Audit, Requirements & Architecture ✅ (approved)
**Deliverables:** REQUIREMENTS.md, SCREEN_FLOW.md, DATA_MODEL.md, ROADMAP.md, CLAUDE.md.
**Completion criteria:** the owner approves the documents and settles the blocking decisions (D-11, D-12; others can wait until their phase).

## Phase 2 — Project Foundation
**Depends on:** P1 approved; decisions D-02, D-03, D-12, D-13.
- `git init` and an initial commit of the untouched template (baseline), then work on branches.
- Replace the counter template (`lib/main.dart`, `test/widget_test.dart`).
- Set applicationId / bundle ID (D-12) and display names per platform.
- Remove `web/` and `windows/` if D-02 is approved.
- Create the folder structure from CLAUDE.md §Architecture.
- Add dependencies: `shared_preferences`, `flutter_localizations` (SDK), `intl`. Dev: `flutter_lints` (present), `integration_test` (SDK).
- Configure stricter lints (`analysis_options.yaml`).
- gen-l10n setup (`l10n.yaml`, three ARB files with the initial keys) plus the Somali Material/Cupertino fallback delegates. **Verify on the installed Flutter version** (R-03).
- Bundle fonts (D-13) under `assets/fonts/` with license files.
- App shell: `MaterialApp` with locale, theme and text scale driven by `SettingsController` (ChangeNotifier). Route table with placeholder screens.
- Release manifest without `INTERNET` (D-03). Native launch screens.
- CI script (local or GitHub Actions, once a remote exists): `flutter analyze`, `flutter test`, `dart run tool/validate_content.dart`.

**Tests:** settings persistence unit tests; locale switching and RTL widget test; ARB key-parity test.
**Done when:** the app launches on an Android emulator and an iOS simulator, switches among the three languages including RTL, persists settings, and analyze and test are clean.

### Phase 2 actual status (2026-12-01). Details in PROJECT_SETUP_REPORT.md
| Item | Status |
|------|--------|
| git init (`main`) | ✅ done. Baseline commit `556eba9` pushed to github.com/ahmedgureey/quraan |
| Replace counter template | ✅ done |
| applicationId / bundle ID (D-12) | ⏸ temporary `com.example.hanuunkaquraanka` kept (branding not approved) |
| Remove `web/`, `windows/` (D-02) | ⏸ kept (not approved; preserved per instructions) |
| Folder structure | ✅ done (`core/{constants,theme,utils,localization,widgets}`, `data/{models,repositories,services}`, 7 features, `assets/{data,fonts,icons,images}`) |
| Dependencies | ✅ `shared_preferences`, `flutter_localizations`, `intl`, `integration_test` added; `cupertino_icons` removed |
| Stricter lints | ✅ done; `flutter analyze`: 0 issues |
| gen-l10n + Somali fallback | ✅ done; verified that Flutter 3.47.7 lacks `so` Widgets/Material/Cupertino localizations; fallback tested |
| Fonts (D-13) | ✅ done in Phase 3 (Inter + Noto Sans Arabic + Noto Naskh Arabic) |
| App shell, settings, routes, placeholder screens | ✅ done |
| Release manifest without INTERNET (D-03) | ✅ verified in the Phase 3 release APK (no `uses-permission INTERNET`) |
| Native launch screens | ⏸ template defaults kept; branded splash in Phase 7 |
| CI script | ⏸ deferred: no git remote yet; validator arrives in Phase 3 |
| Unit and widget tests | ✅ 17/17 pass |
| `flutter build apk --debug` | ✅ built (in the Terminal panel; see report for environment workarounds) |
| Launch on Android emulator/device | ❌ **pending**: no AVD/device; SDK manager cannot reach Google's repository from this machine |
| iOS build / simulator | ❌ **pending**: requires macOS + Xcode |

## Phase 3 — UI/UX Design System & Visual Identity ✅ (approved)
**Depends on:** P2. **Deliverables:** tokens, light/dark themes, bundled fonts, reusable components, dev-only showcase, DESIGN_SYSTEM.md.

### Phase 3 actual status (2026-12-01)
| Item | Status |
|------|--------|
| Colour tokens (light/dark, semantic, `ThemeExtension`) | ✅ `core/theme/app_colors.dart`; WCAG AA verified by an automated test |
| Typography (so/ar/en, Arabic metrics) | ✅ `core/theme/app_typography.dart`; language-specific themes |
| Fonts bundled offline | ✅ Inter (3), Noto Sans Arabic (3), Noto Naskh Arabic (2), about 2.5 MB, OFL licenses bundled and registered; loading tested |
| Spacing, radius, icon, border, elevation, layout tokens | ✅ `core/theme/app_spacing.dart` |
| Icon system | ✅ `core/theme/app_icons.dart` (Material outlined only) |
| Material 3 themes with component themes | ✅ `core/theme/app_theme.dart` |
| Reusable components (18) | ✅ `core/widgets/` (see DESIGN_SYSTEM.md §6) |
| Existing screens restyled (Splash, Language, Settings, placeholders) | ✅ same behaviour and test keys |
| Dev-only showcase | ✅ `/dev/design-system`, via Settings in debug/profile; **absent from release binary** (checked in `libapp.so`) |
| New UI strings (so/ar/en) | ✅ 26 keys added; Somali/Arabic provisional (native review pending) |
| Tests | ✅ 118/118 pass (contrast, fonts, 20 component tests incl. a 320dp × 2.0× × 3 languages × 2 themes overflow matrix, showcase matrix) |
| `flutter analyze` | ✅ 0 issues |
| Release APK (arm64) | ✅ 17.7 MB; no INTERNET permission |
| Visual check on a real device / emulator | ❌ **pending**: no device available |
| iOS rendering | ❌ **pending**: needs macOS |

## Phase 4 — Application Screens with Sample Data ✅ (approved)
**Depends on:** P3. Details: SCREEN_IMPLEMENTATION_REPORT.md.

### Phase 4 actual status (2026-12-01)
| Item | Status |
|------|--------|
| 7 screens (Splash, Language, Surah List, Surah Details, Search, Settings, About) | ✅ built from design-system components |
| Navigation (single stack, system back, prev/next replace, deep links into About) | ✅ tested |
| Sample data (Surahs 1, 2, 103, 112; real names, placeholder teachings) + `SurahRepository` interface | ✅ |
| Basic search (number + so/ar/en names) | ✅ tested |
| Light/Dark, RTL, 320dp × 2.0× matrix, 4 phone sizes | ✅ 146/146 tests pass |
| `flutter analyze` | ✅ 0 issues |
| Debug APK | ✅ built |
| Screenshots | ✅ web build in a mobile viewport (no device available) |
| Android device/emulator launch | ❌ **pending** (no device) |
| iOS | ❌ **pending** (needs macOS) |

### Remaining screen work (after the data layer)
**Depends on:** P5.
- Swap `SampleSurahRepository` for the JSON-backed repository and remove the sample notices.
- Unverified-content banner tied to verification status (FR-V3), using `ContentNotice`, plus the "in preparation" states.
- Reset settings (D-09), branded native launch screens (Phase 7), tablet/landscape check.
- Manual device check: RTL, safe areas, Arabic line heights (R-04).

## Phase 5 — Offline Data Architecture & Validator ✅ (approved)
**Depends on:** P4 (screens consume the `SurahRepository` interface; a JSON-backed implementation replaces `SampleSurahRepository`).
- Immutable models and strict `fromJson` (DATA_MODEL.md §11).
- `ContentRepository` (asset loading, lazy per-Surah loading, isolate parsing, caching).
- Release/dev content gating (FR-V2/V3) via `--dart-define=ALLOW_UNVERIFIED=true` for dev only, plus a release-script guard.
- `scripts/validate_content.dart` (all rules in DATA_MODEL.md §7).
- Test fixtures (valid and invalid) containing **placeholder text only**.
- (Moved to Phase 6) complete `surah_index.json`: 114 entries from a cited reference, 6,236 ayāt; a human verifies names in all three languages.
- Source register in `metadata.json` with the four sources (editions pending until confirmed).

**Tests:** model parsing (valid/invalid), repository (missing file, corrupt file, unapproved filtered in release mode), validator rules E01–E15, R01–R05 and warnings against fixtures.
**Done when:** the validator catches every rule in fixtures, the repository is covered by tests, and the **schema is frozen at v1** (unblocks the Content Track).

### Phase 5 actual status (2026-12-02). Details in OFFLINE_DATA_REPORT.md
| Item | Status |
|------|--------|
| JSON assets: `metadata.json`, `surah_index.json`, `surahs/NNN.json` (schema v1) | ✅ 4 sample Surahs (1, 2, 103, 112), placeholder text, UTF-8 |
| Strongly typed pure-Dart models with strict parsing | ✅ `lib/data/models/` |
| `LocalJsonService` (asset bundle + jsonDecode, typed errors) | ✅ |
| `JsonSurahRepository` (index once, lazy Surahs, LRU 8, verification gate) | ✅ screens connected; Phase 4 Dart mock data removed |
| Reference architecture (4 Tafsir source IDs, location, edition, status) | ✅ editions not recorded yet (B-03) |
| Validator + CLI (`scripts/validate_content.dart`, dev/production) | ✅ dev PASSED (0 errors), production FAILED as designed (273 errors) |
| Error and status states (unavailable, invalid, version, missing translation, unverified, empty) | ✅ tested |
| Tests | ✅ 222/222 pass; `flutter analyze` 0 issues |
| Debug APK | ✅ built |
| Offline run on a device/emulator | ❌ **pending** (no device) |
| Complete 114-entry index | ⏸ Phase 6 (by design) |

## Phase 6 — Complete 114-Surah Index & Navigation ✅ (approved)
**Depends on:** P5. Details: SURAH_INDEX_REPORT.md.

| Item | Status |
|------|--------|
| `surah_index.json`: 114 entries, canonical order, verified against Tanzil + Quran.com (0 differences, 6,236 ayāt) | ✅ |
| 114 Surah files (4 sample, 110 `pending` with no religious text) | ✅ |
| Naming conventions (Arabic from Tanzil, English from Quran.com, Somali by documented rule) | ✅ Somali pending native review |
| `contentStatus` (available/pending) in schema, models, validator, UI | ✅ |
| List, details, search, prev/next over all 114; scroll position kept | ✅ |
| Validator: dev PASSED; production FAILED as designed (no structural errors left) | ✅ |
| Tests 245/245, analyze clean, debug APK | ✅ |
| Offline run on a device | ❌ pending (no device) |

## Phase 7 — Multilingual System & Complete Arabic RTL ✅ (approved)
**Depends on:** P6. Details: LOCALIZATION_REPORT.md.

| Item | Status |
|------|--------|
| so / ar / en: 87/87 strings each, identical keys, terminology glossary | ✅ native-speaker review pending |
| Centralized locale rules (`AppLocales`), device-language first run, persistence, invalid-value recovery | ✅ |
| Instant switching in Settings (screen, theme, text size preserved) | ✅ |
| Arabic RTL audit (no left/right layout code; intentional exceptions documented) | ✅ |
| Screen-reader locale tags for Arabic names / language names | ✅ |
| `scripts/validate_l10n.dart` (dev + production) incl. hard-coded string scan | ✅ both PASSED |
| Tests 277/277, analyze clean, gen-l10n, debug APK | ✅ |
| Device test (switching, offline) | ❌ pending (no device) |

## Phase 8 — Religious Content Guidelines & Tafsir Methodology ✅ (approved)
**Depends on:** P7. No Surah content written; the pilot is Phase 9.

| Item | Status |
|------|--------|
| CONTENT_GUIDELINES.md: selection, classification, nature, sensitive matters, style per language, AI policy | ✅ draft, owner + scholar approval pending |
| TAFSIR_SOURCES.md: four sources, usage, edition requirements | ✅ editions **not confirmed** (B-03) |
| SURAH_CONTENT_TEMPLATE.md + .json (placeholders, schema-compatible, tested) | ✅ |
| CONTENT_VERIFICATION_WORKFLOW.md: roles, 5 states, history, versions, fingerprint, approval, changes | ✅ draft |
| CONTENT_REVIEW_CHECKLIST.md | ✅ draft |
| ISLAMIC_TERMINOLOGY_GLOSSARY.md (15 terms, so/ar/en) | ✅ all `proposed`, review pending |
| Schema: `contentVersion`, `emptySections`, `revision_required`, review history, approval version + fingerprint, `nature`, flags, `digitalReference` | ✅ additive within v1 |
| Validator: 15 new rule codes (DATA_MODEL.md §7); `scripts/content_hash.dart` | ✅ |
| Details screen: "none identified" only for reviewed-empty sections | ✅ |

## Phase 9 — Pilot Content Preparation & Four-Surah Testing ✅ (owner moved on to Phase 10; NOT religiously reviewed)
**Depends on:** P8. Details: PILOT_CONTENT_REPORT.md, PILOT_REVIEW_MATRIX.md, content/pilot/.

| Item | Status |
|------|--------|
| Drafts for 001, 002, 103, 112 (6+3, 10+10, 4+1, 2+2 items), researched from the four Tafsir works (digital copies) | ✅ AI-assisted drafts |
| Every item: verses, classification reason, 2–5 traceable references | ✅ |
| Source check, scholar review, translation review | ❌ no reviewers appointed (B-01) |
| Ibn Kathir for Al-Baqarah | ❌ not consulted |
| Validator: `UNTRACEABLE_REFERENCE`, wider `MISSING_REFERENCES`; dev PASSED, production FAILED as designed | ✅ |
| UI: Prev/Next stacking at large text; loader fix for files > 50 KB; draft banners reworded | ✅ |
| Methodology refined (supplication, addressee, long-Surah survey, digital references) | ✅ |
| Device, offline and iOS testing | ❌ not performed (no device/emulator; no Mac) |

## Phase 10 — Complete Quran Content Production ✅ drafts for all 114 Surahs (batches 10.1–10.11; NOT religiously reviewed)
**Depends on:** P9. Tracker: CONTENT_PRODUCTION_TRACKER.md (generated). Output: drafts only. Religious verification is Phase 11.

### Readiness check (2026-12-02)

| Gate | Status |
|------|--------|
| Owner moved from Phase 9 to Phase 10 | ✅ (owner request) |
| Pilot methodology reviewed by a qualified scholar | ❌ **not done** (no reviewer appointed, B-01). The pilot questions are unanswered. Batches can produce drafts only, and pilot-level risks carry into every batch |
| Tafsir sources reachable (Quran.com resources 91/14/16; QuranEnc `arabic_mokhtasar`) | ✅ re-checked 2026-12-02 |
| Research tools in the repo (`tool/research/`; downloads are git-ignored) | ✅ |
| Schema, validator, tracker and release gate ready | ✅ dev validation passes; production rejects drafts |
| Editions confirmed (B-03) | ❌ references use digital copies (`digitalReference`) |

### Batches (process only the batch the owner authorizes; one Surah at a time)

10.1: 001–010 · 10.2: 011–020 · 10.3: 021–030 · 10.4: 031–040 · 10.5: 041–050 · 10.6: 051–060 · 10.7: 061–070 · 10.8: 071–080 · 10.9: 081–090 · 10.10: 091–100 · 10.11: 101–114

### Per-Surah procedure

1. `dart run tool/research/fetch_tafsir.dart <n>`, then read the commentary (`tool/research/verses.dart`).
2. **Short Surahs:** read all four works in full. **Long Surahs:** read al-Mukhtasar and al-Muyassar for every verse (whole-Surah survey); re-read every selected verse directly; check al-Saʿdi for every selected item; check Ibn Kathir for flagged legal, theological or disputed items.
3. Write `content/research/NNN-<name>.md` (pilot format), then the JSON draft (`draft`, `aiAssisted: true`, no history). Arabic is canonical; Somali and English are provisional drafts.
4. Run `validate_content.dart` and `content_tracker.dart`, then record open questions.
5. After the batch: `reports/content/BATCH_10_XX_REPORT.md`.

Pilot Surahs (1, 2, 103, 112) are reviewed and reused, not regenerated. In batch 10.1, Al-Baqarah gets the missing Ibn Kathir check, and any change is documented. The final deliverables are CONTENT_PRODUCTION_REPORT.md and 11 batch reports.

## Phase 11 — Independent Religious Content Verification & Tafsir Audit ✅ AI-assisted audit done (2026-12-18); religious approval NOT done

**Actual status:** see CONTENT_VERIFICATION_REPORT.md.
- All 986 claims (114 overviews, 484 commands, 388 prohibitions) and 3,820 references were compared by AI with the cached digital Tafsir text.
- 273 claims were corrected in 91 Surah files, 175 of them to remove Quranic wording. Nothing was removed.
- There are 109 unresolved issues for the scholar.
- Deliverables:
  - CONTENT_VERIFICATION_MATRIX.md
  - CONTENT_CLAIM_AUDIT.md
  - CONTENT_CORRECTIONS_LOG.md
  - SCHOLAR_REVIEW_PACKAGE.md
  - CONTENT_RELEASE_READINESS.md
  - `reports/audit/`
- New tools: `tool/research/audit_packet.dart`, `tool/research/verse_overlap.dart` and `scripts/content_audit.dart`, plus a `DUPLICATE_CONTENT` warning.
- **Not done:** human source check, scholar review and `under_review` (no reviewer, B-01); printed editions (B-03); systematic Ibn Kathir comparison (60 / 986 claims); CONTENT_PRODUCTION_REPORT.md (a Phase 10 deliverable that is still missing).

## Phase 12 — Multilingual Translation & Semantic Consistency ✅ AI-assisted translation review done (2026-12-18); human language review and approval NOT done

**Actual status:** see TRANSLATION_REPORT.md.
- Schema v2: per-language translation records (status, AI flag, source version and Arabic hash), new validator codes, and `translation_link.dart` / `translation_review.dart`.
- All 986 claims were compared by AI in so/en against the Arabic master: 748 Somali and 641 English issues fixed. 110 Arabic issues stay open for the scholar, 93 of them verse wording. 41 claims are religiously unresolved. Every language is `translated` (AI); none is reviewed or approved.
- Deliverables: TRANSLATION_REPORT.md, TRANSLATION_VERIFICATION_MATRIX.md, TRANSLATION_ISSUES_LOG.md, MULTILINGUAL_GLOSSARY.md, TRANSLATION_REVIEW_GUIDELINES.md, `content/translation/`, `reports/translation/`.
- **Not done:** native-speaker language review, meaning review and approval (B-01); Arabic verse-wording fixes; on-device tests.

## Phase 13 — Multilingual Proofreading & Linguistic QA ✅ AI-assisted proofreading done (2026-12-18); human language and meaning review NOT done

**Actual status:** see LANGUAGE_QUALITY_REPORT.md.
- Proofreading records `content/proofreading/NNN.json` (before and after of every edit, status per track, findings); `scripts/proofreading.dart` (generator and `--check`); new TEXT_INTEGRITY (control and zero-width characters) and TEXT_TYPOGRAPHY checks.
- All 986 claims proofread by AI in so/ar/en: 1,369 edits (so 636, ar 217, en 516). Arabic verse wording rewritten (134 edits; `verse_overlap` now finds only the fixed list in 005-p06). Open: 23 linguistic, 1 semantic, 46 religious findings. Proofreading tracks are `corrected` (AI); language review and meaning review are `pending` in all 114.
- Arabic RTL checked in the app (dark, 320 dp, 160%); one line-break problem with numeric ranges fixed in the text.
- Deliverables: LANGUAGE_QUALITY_REPORT.md, SOMALI/ARABIC/ENGLISH_PROOFREADING_REPORT.md, CROSS_LANGUAGE_CONSISTENCY_REPORT.md, LANGUAGE_CORRECTIONS_LOG.md, `reports/proofreading/`.
- **Not done:** qualified native-speaker and Arabic editor review, scholar meaning review (B-01), on-device tests.

## Phase 14 — Offline JSON Data Integration ✅ done (2026-12-21); content approval NOT done

**Actual status:** see DATA_INTEGRATION_REPORT.md.
- All 114 Surah files (so/ar/en) connected through the existing `LocalJsonService` → `JsonSurahRepository` → screens; structure kept (OFFLINE_DATA_ARCHITECTURE.md).
- New per-language approval gate (`languageApproved`): a release build shows a language only when its translation is `approved`.
- Journeys over the real JSON: every Surah in all three languages and language switching on an open Surah (`data_journeys_test.dart`, also in `integration_test/`). New offline guards (release manifest has no INTERNET; no orphan files).
- Deliverables: DATA_INTEGRATION_REPORT.md, OFFLINE_DATA_ARCHITECTURE.md, JSON_VALIDATION_REPORT.md, DATA_TEST_REPORT.md.
- **Not done:** 0 Surahs approved (B-01), so a release build shows no religious text; on-device integration run (no device; Windows desktop needs Developer Mode).

## Phase 15 — Search & Navigation ✅ done (2026-12-21)

**Actual status:** see SEARCH_IMPLEMENTATION_REPORT.md.
- In-memory `SurahSearchIndex`: number and so/ar/en names, partial, Arabic diacritics and letter variants, Somali/English spelling variants, ranking.
- Search hint no longer promises topic search; error state with Retry; `openSurah` helper for list and results.
- Tests: `surah_search_test.dart`, `search_navigation_test.dart` (Back, Android back, query kept, RTL), search journeys over all 114 Surahs in three languages.
- Deliverables: SEARCH_IMPLEMENTATION_REPORT.md, SEARCH_TEST_REPORT.md, NAVIGATION_TEST_REPORT.md.
- **Not done:** teaching-text search (Phase 5b below), on-device run.

## Phase 16 — Settings & Reading Experience ✅ done (2026-12-21)

**Actual status:** see SETTINGS_IMPLEMENTATION_REPORT.md.
- Reading size now applies only to reading content (`ReadingTextScale`); UI text follows the OS scale.
- Type-safe preference reads (a wrong-type value no longer stops the app from starting).
- Reset settings (D-09): theme and text size, language kept.
- Tests: `preferences_storage_test.dart`, `settings_reading_test.dart` (language, theme, System default, size, restart persistence, reset, RTL, 320dp at 2.0×).
- Deliverables: SETTINGS_IMPLEMENTATION_REPORT.md, PREFERENCES_STORAGE_REPORT.md, SETTINGS_TEST_REPORT.md.
- **Not done:** on-device run, real screen-reader check.

## Phase 17 — UI/UX Polish ✅ done (2026-12-21)

**Actual status:** see UI_UX_AUDIT_REPORT.md and DESIGN_SYSTEM_REFINEMENT_REPORT.md.
- Fixed: Arabic teaching numbers floating above the title (baseline alignment), duplicate Surah name in Details, Somali search hint wrapping, two selected styles in Settings, hand-built Next button, typography overrides (new tokens).
- Screenshot tool `tool/screenshots/capture_screens_test.dart` → 36 PNGs in `docs/screenshots/phase17/` (real fonts, light and dark).
- Tests: `ui_polish_test.dart` (baseline in so/ar/en, title on scroll, Next button in LTR/RTL).
- Deliverables: UI_UX_AUDIT_REPORT.md, DESIGN_SYSTEM_REFINEMENT_REPORT.md, UI_UX_TEST_REPORT.md.
- **Not done:** on-device visual check; detailed accessibility and responsive validation (Phase 18).

## Phase 18 — Responsive Design & Accessibility ✅ done (2026-12-21)

**Actual status:** see RESPONSIVE_DESIGN_REPORT.md, ACCESSIBILITY_AUDIT_REPORT.md, DEVICE_COMPATIBILITY_REPORT.md and PHASE_18_TEST_REPORT.md.
- Fixed: reset dialog overflow in landscape at 2.0×; screen-reader tree (reading order, one node per teaching, references button, labelled slider, radio options, row buttons, duplicate title header).
- Tested: Flutter accessibility guidelines on every screen (so/ar/en × light/dark), landscape and tablet sizes, notch/cutout insets, keyboard, focus order, mixed-direction text.
- **Not done:** any device or emulator; real TalkBack/VoiceOver.

## Phase 19 — Complete Offline Testing ✅ done (2026-12-21)

**Actual status:** see OFFLINE_AUDIT_REPORT.md, NETWORK_DEPENDENCY_REPORT.md, DEPENDENCY_AUDIT_REPORT.md and OFFLINE_TEST_REPORT.md.
- Audit: all resources bundled; no network code, package, permission (release) or iOS capability; 4 direct dependencies, all needed.
- Tests: app journey with HTTP, sockets and DNS blocked (0 attempts); new static guards for imports, Android manifests and iOS config.
- Finding: the web build (not a target) loads CanvasKit and Roboto from Google's CDN.
- **Not done:** device or emulator with networking off; real restart and reboot; rebuilt release manifest.

## Phase 20 — Performance Optimization ✅ done (2026-12-22)

**Actual status:** see PERFORMANCE_AUDIT_REPORT.md, PERFORMANCE_OPTIMIZATION_REPORT.md, MEMORY_USAGE_REPORT.md and PERFORMANCE_TEST_REPORT.md.
- Measured: data layer (AOT) is far below a frame (index 0.6 ms, largest Surah 1.3 ms, a search 0.03 ms), so it is unchanged.
- Fixed: theme rebuilt per settings change (text-size step 11,888 → 475 widget rebuilds); Surah Details built all teachings at once (Al-Baqarah slowest frame 210–240 → 40–59 ms, debug).
- Leak tracker: 0 leaks over a full journey.
- **Not done:** device profiling (DevTools), startup time, release APK size.

## Phase 21 — Security & Privacy Audit ✅ done (2026-12-22)

**Actual status:** see SECURITY_REPORT.md, PRIVACY_AUDIT_REPORT.md, PERMISSIONS_AUDIT_REPORT.md, DEPENDENCY_SECURITY_REPORT.md and PRIVACY_POLICY.md.
- Verified: no network code, analytics or tracking; no release permissions; one exported component; no secrets; 0 OSV vulnerabilities in 47 hosted packages.
- Fixed: Android backup and device transfer turned off (settings stay on the device).
- **Open (owner):** release signed with the debug key (S2); package ID and app name (S3). Not done: release binary scan, Gradle/iOS dependency scans, device testing.

## Phase 22 — Complete Testing & Bug Fixing ✅ done (2026-12-22)

**Actual status:** TEST_REPORT.md and BUG_TRACKING_REPORT.md.
- 1,091 tests pass (unit 144, data 771, widget 176); 33 goldens; analyze clean; all 114 Surahs validated.
- Bugs: 4 found and fixed (1 medium: "Surah …" search; 3 low); none open.
- **Not done:** `integration_test` on a device, release build, iOS (no device/Mac).

## Owner-requested features (2026-12-22, outside the numbered phases)

- **Teaching text search:** Search also finds overviews and teachings by their text in the current language (only content the build may show), with the match highlighted; a result opens the Surah scrolled to that teaching.
- **Continue reading:** the Surah list shows the last opened Surah (stored on the device; PRIVACY_POLICY.md updated).

## Phase 24 — User Features & Personalization ✅ done (2026-12-22)

**Actual status:** USER_FEATURES_REPORT.md, LOCAL_USER_DATA_REPORT.md, USER_FEATURES_TEST_REPORT.md. The owner authorized Phase 24 directly; Phase 23 was not done.
- Favorites, bookmarks, recently viewed, reading position, notes, Surah sharing (approved content only), numbered previous/next, random Surah.
- **Not done:** any check on a phone; iOS code not compiled (no Mac); new Somali and Arabic interface text needs a native reader.

## Phase 25 — Advanced Reading Experience ✅ done (2026-12-23)
**Actual status:** READING_EXPERIENCE_REPORT.md, ARABIC_FONT_AUDIT.md, READING_ACCESSIBILITY_REPORT.md, READING_TEST_REPORT.md.
- Focus mode, line spacing, text width, four bundled Arabic fonts, keep screen on, back to top.
- **Not done:** any check on a phone; iOS code not compiled (no Mac); new Somali and Arabic interface text needs a native reader.

## Phase 26 — Surah Knowledge & Educational Content ✅ done as drafts (2026-12-23)
**Actual status:** SURAH_EDUCATION_CONTENT_REPORT.md, TAFSIR_SOURCE_REPORT.md, REVELATION_CONTEXT_VERIFICATION.md, EDUCATIONAL_CONTENT_REVIEW_REPORT.md.
- Introduction, key themes, lessons, revelation context and related Surahs for all 114 Surahs, in three languages, with sources.
- **Not done:** any human review; a check against an Asbab al-Nuzul work; any check on a phone; iOS build.

## Phase 27 — Technical Reliability, Validation & Maintenance ✅ done (2026-12-23)
**Actual status:** LOCAL_DATA_INTEGRITY_REPORT.md, JSON_SCHEMA_VALIDATION_REPORT.md, APP_RELIABILITY_REPORT.md, APP_SIZE_REPORT.md, BATTERY_OPTIMIZATION_REPORT.md, BACKUP_RESTORE_REPORT.md, PHASE_27_TEST_REPORT.md.
- JSON Schemas, integrity and completeness checkers, recovery from damaged content and storage, local backup and restore, an idle limit for "keep screen on".
- **Not done:** any check on a phone; iOS code not compiled (no Mac); battery not measured; new Somali and Arabic interface text needs a native reader.

## Phase 28 — NOT authorized (requires owner approval)

## Phase 23 — NOT authorized (requires owner approval)

### Phase 5b — Full Search (teaching text; Surah search done in Phase 15)
**Depends on:** P5 data layer (teaching-text index). Basic name/number search already exists from P4.
- Text normalizer (Arabic diacritics/letter variants; Latin case/diacritic folding for Somali and English).
- In-memory index built on an isolate after start-up; name/number search available immediately from `index.json` and `surah_meta.json`.
- Search screen with grouped results, highlighting and `focusItemId` deep scroll.

**Tests:** normalizer unit tests (Arabic variants, Somali apostrophe/ʼ handling, English); index tests; Search widget tests (empty, no results, results, RTL).
**Done when:** queries return in under 50 ms on fixture-scale data plus a synthetic 114-Surah fixture, and journey J3 passes.

## Phase C — Content Track (parallel, starts after the P5 schema freeze)
**Depends on:** the frozen schema, confirmed source editions, and assigned reviewers (B-01).
Per Surah, following CONTENT_VERIFICATION_WORKFLOW.md (Phase 8) and CONTENT_GUIDELINES.md:
1. Draft in the master language (Arabic) from the four sources. Record AI assistance honestly (`aiAssisted: true`).
2. Source check by a second person against the selected edition at the cited ayāt.
3. Scholarly review (qualified in Tafsir).
4. Translation into Somali and English, then per-language review against the Arabic master.
5. Scholar's final approval with version + fingerprint. `validate_content.dart --production` reports no errors for that file.

- Suggested batching: after the Phase 9 pilot, short Surahs (Juzʾ ʿAmma), then medium, then long Surahs.
- Terminology: ISLAMIC_TERMINOLOGY_GLOSSARY.md. Checklist: CONTENT_REVIEW_CHECKLIST.md.
- Track progress through the `surah_index.json` statuses reported by the validator.

**Done when:** 114/114 `verified`, with the review history complete.
> Engineering cannot speed up this track. Without reviewers it is blocked indefinitely.

## Later phase — Quality, Accessibility & RTL Hardening (number set by the owner)
**Depends on:** P5, plus a meaningful amount of real content (at least 10 approved Surahs of varied length).
- Integration test (`integration_test`) of journeys J1–J5 on Android and iOS.
- TalkBack and VoiceOver passes (J6), contrast audit, and a 200 % text audit with real content.
- Performance profiling: cold start, list scroll, details open, index build (NFR-03/04).
- Offline/no-network verification and a traffic inspection (acceptance criteria 4–5).
- Device matrix: a small Android phone (≈ 320–360 dp), a large Android phone, an Android tablet, iPhone SE-class, a current iPhone, an iPad.

**Done when:** every NFR is measured and met, with the results recorded in a test report (no unmeasured "pass").

## Later phase — Release Preparation (number set by the owner)
**Depends on:** P6 and the Content Track complete (or the D-11 decision).
- App icons and the final native splash. Store listings in so/ar/en, screenshots.
- Privacy policy (states that no data is collected). Data Safety form and App Privacy label.
- Release signing (Android keystore stored securely outside the repo; Apple certificates). Obfuscation with symbols stored privately.
- Release script: `validate_content --release` → `flutter analyze` → `flutter test` → build. It refuses to build if `ALLOW_UNVERIFIED` is set.
- Version and content-version bump; About screen check.

**Done when:** signed release builds pass the full checklist in REQUIREMENTS.md §6.

## Later phase — Release & Maintenance (number set by the owner)
- Internal testing track / TestFlight, then a closed beta with reviewers and target users, then production.
- An error-report intake process (offline app: a contact shown in About, D-15). Content corrections go through the full lifecycle again.

---

## Milestones

| Milestone | Exit gate |
|-----------|-----------|
| M1 Architecture approved | P1 docs approved; D-11, D-12 resolved |
| M2 Running shell | P2 done |
| M3 Schema frozen | P5 done → Content Track unblocked |
| M4 Feature complete (fixtures) | P4 + P5 done |
| M5 Content pilot | 10 approved Surahs of varied length rendered in the app |
| M6 Content complete | 114/114 approved |
| M7 Release candidate | P6 + P7 done |
| M8 Store release | P8 |

## Testing requirements summary

| Level | Tooling | Scope | Gate |
|-------|---------|-------|------|
| Static | `flutter analyze` | all Dart | 0 issues |
| Unit | `flutter test` | models, repository, settings, normalizer, search index, validator | all pass |
| Widget | `flutter test` | every screen × 3 languages × 2 themes × text scales; state views | all pass |
| Content | `tool/validate_content.dart` | all content JSON | 0 errors (dev); 0 errors in `--release` for release |
| Integration | `integration_test` | journeys J1–J5 | pass on Android and iOS |
| Manual | device matrix, screen readers, airplane mode, traffic inspection | NFRs and acceptance criteria | recorded test report |

## Risks affecting the schedule
See CLAUDE.md §Risks for the maintained list. The top ones: reviewer availability (B-01), Somali localization gaps in Flutter (R-03), and translation-equivalence review capacity.
