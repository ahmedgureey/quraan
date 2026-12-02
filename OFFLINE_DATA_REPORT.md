# OFFLINE_DATA_REPORT — Phase 5

> Date: 2026-12-02 · Status: **Phase 5 implemented, awaiting owner approval.**
> Every result below comes from a command that was actually run, unless it is marked **PENDING**.
> The schema reference is in DATA_MODEL.md; this report covers what was built and how it was verified.

## 1. Data folder structure

```
assets/data/
├── metadata.json          dataset info + Tafsir source register (4 sources + dev-only "sample")
├── surah_index.json       lightweight list: id, number, names, revelation, ayahCount, path, status
└── surahs/
    ├── 001.json           Al-Faatixah  — placeholder · 3 commands / 1 prohibition
    ├── 002.json           Al-Baqarah   — placeholder · 10 / 10, long overview (31 KB)
    ├── 103.json           Al-Casr      — draft       · 2 / 0   (shows the "not yet reviewed" notice)
    └── 112.json           Al-Ikhlaas   — placeholder · 0 / 1   (one Somali explanation intentionally null)

lib/data/
├── content_exception.dart         typed content errors
├── models/                        pure Dart, strict fromJson
│   ├── localized_text.dart  verification.dart  reference.dart  teaching.dart
│   ├── surah_summary.dart   surah.dart         content_metadata.dart   json_reader.dart
├── services/local_json_service.dart   asset bundle + jsonDecode → models
├── repositories/surah_repository.dart SurahRepository interface + JsonSurahRepository (+ basic search)
├── repositories/settings_repository.dart  (unchanged)
└── validators/surah_validator.dart    pure-Dart validator shared by CLI and tests

scripts/validate_content.dart          CLI: development / --production
test/data/                             models, service, repository, validator tests + fixtures
```

**Deviations from the suggested structure (justified):**
- `metadata.json` also holds the source register, so there is no separate `sources.json` (one fewer file to keep in sync).
- Added `verification.dart`, `content_metadata.dart` and `json_reader.dart` (shared types and parsing). Added `content_exception.dart` for typed errors.
- `AppLanguage` moved to a pure-Dart file (`core/constants/app_language.dart`) so models and the CLI validator compile without Flutter. `app_constants.dart` re-exports it and adds `locale`.
- **Removed:** the Phase 4 Dart mock data (`data/sample/sample_surahs.dart`, `SampleSurahRepository`), `AssetJsonLoader` (replaced by `LocalJsonService`) and `assets/data/setup_check.json`.

## 2. JSON schema (summary)
Schema version 1, documented field by field in DATA_MODEL.md §3–§5:
- `metadata.json`: `schemaVersion`, `contentVersion`, `languages` [so, ar, en], `numberingStandard`, `expectedSurahCount` 114, `sources[]` (id, localized title/author, edition, placeholder flag).
- `surah_index.json`: `schemaVersion`, `surahs[]` (id, number, names, revelation, ayahCount, path, status).
- `surahs/NNN.json`: `schemaVersion`, `id`, `number`, `names`, `revelation`, `ayahCount`, `overview {text, references[]}`, `commands[]`, `prohibitions[]`, `verification {status, aiAssisted, reviewedBy, reviewedAt, translations{so,ar,en}}`.
- **Teaching**: `id`, `order`, `type` (explicit_command / derived_guidance / explicit_prohibition / derived_warning), `title`, `explanation`, `verses[]`, `references[]`, `verification.status`.
- **TafsirReference**: `sourceId`, `surah`, `verses?`, `location? {volume, page, section}`, `edition?`, `status`.

## 3. Dart models
Immutable `final class`es with hand-written strict `fromJson` (no code generation or extra dependency). They are pure Dart (no Flutter import), so `dart run scripts/validate_content.dart` reuses exactly the parsers the app uses. Errors name the exact field (e.g. `surahs/002.json.commands[3].type`).

## 4. Repository architecture

```
Screens ──► SurahRepository (interface, via AppScope)
                 │
                 └─ JsonSurahRepository ──► LocalJsonService ──► rootBundle (assets/data)
                       • index + metadata: loaded once (failed loads are forgotten so Retry works)
                       • Surah files: on demand, LRU cache (8), concurrent requests share one load
                       • verification gate (allowsUnverified = kAllowUnverifiedContent)
```

| Capability | API |
|------------|-----|
| Surah index | `listSurahs()` |
| Individual Surah | `surah(number)` → `Surah` or a typed `ContentException` |
| Localized names / descriptions | `surah.names.of(lang)`, `surah.overview.text.of(lang)` |
| Commands / prohibitions | `surah.commands`, `surah.prohibitions` (sorted, typed) |
| References | `teaching.references`, `surah.overview.references`, `source(id)` |
| Availability | `isAvailable(number)` |
| Verification status | `verificationStatus(number)`, `surah.status`, `teaching.status` |

Screens no longer touch JSON. The Surah list, search and details read only from the repository. The splash screen loads only the index.

## 5. Asset-loading mechanism
`LocalJsonService` uses Flutter's `AssetBundle.load` + `utf8.decode` (changed from `loadString` in Phase 9: it moves strings over 50 KB to an isolate) and `dart:convert` `jsonDecode`, so there are no new dependencies. Bundle-level string caching is off because parsed models are cached by the repository (no duplicate copies in memory). Error mapping:

| Situation | Exception | What the user sees |
|-----------|-----------|--------------------|
| Asset missing / Surah not in index | `ContentNotFoundException` | "This Surah's content is not available yet." + Retry |
| Malformed JSON, missing field, wrong type | `ContentFormatException` | "This content could not be read. Please update or reinstall the app." |
| Unknown schema version | `UnsupportedSchemaException` | "This content needs a newer version of the app." |
| Unverified content in a release build | `ContentUnverifiedException` | "…not available yet." (list row: "In preparation") |
| Index missing at start-up | (any) | Splash error state with Retry |

Debug builds additionally show the technical message (selectable, small) under the friendly text. Release builds never do.

## 6. Localization data structure
Every content text is a `LocalizedText` with all three keys present. A `null`/empty value means "not translated yet": the UI shows **"Not yet available in this language"** (localized) instead of silently showing another language (demonstrated by `112.json`, Somali explanation). Surah names fall back only to the canonical Arabic name. Arabic is stored and preserved as UTF-8 characters (tested). Production validation requires all three translations, each marked `verified`.

## 7. Reference architecture
Supports multiple `TafsirReference`s per overview or teaching, each with source ID, Surah, verse range, location (volume/page/section), optional edition and its own verification status. The four approved source IDs (`saadi`, `ibn-kathir`, `muyassar`, `mukhtasar`) are registered in `metadata.json` with localized titles; editions are `null` until the owner records the copies used (B-03). Sample data cites only the explicit `sample` pseudo-source, never a real Tafsir work, so **no citation is fabricated**. The UI formats a reference as "Source · Āyāt 4–6 · vol. 1, p. 34" and shows location parts only when recorded.

## 8. Validation rules
33 rule codes, listed in DATA_MODEL.md §7, covering every check requested: duplicate IDs and numbers, invalid numbers, missing fields, JSON syntax, asset paths, schema versions, missing translations, classifications, duplicate teaching IDs, item limits, verse ranges, missing references on verified content, and invalid verification states. **Development mode** allows labelled placeholder data and a partial collection. **Production mode** additionally requires exactly 114 Surahs in canonical order, an ayah total of 6,236, all content verified, all translations verified, no placeholder text or sources, and source editions.

## 9. Content verification lifecycle
`placeholder → draft → under_review → verified` (DATA_MODEL.md §6). `verified` requires a human reviewer record. `aiAssisted` is a permanent audit flag that never verifies anything. In release builds the repository blocks every non-verified Surah (gate `kAllowUnverifiedContent`), so unverified content cannot be presented as approved teaching. Debug builds show it with a clear notice: "SAMPLE CONTENT" for placeholder, "NOT YET REVIEWED" for draft and under review.

## 10. Performance considerations
- Start-up reads one ~1 KB index file (plus fonts/preferences). **No Surah file is read until it is opened**, as tested (`listing reads only the index`).
- Per-Surah files: the largest sample is 31 KB (10 + 10 items, long overview). Parsing runs on the main isolate; at this size an isolate would cost more than it saves. Revisit if real files exceed ~200 KB (premature optimisation avoided as requested).
- LRU cache of 8 parsed Surahs bounds memory. Concurrent requests share one in-flight load. Failures are not cached.
- `loadString(cache: false)` avoids keeping raw JSON strings next to parsed models.
- No background services, isolates or timers were added.

## 11. Testing results

| Check | Result |
|-------|--------|
| `dart format .` | ✅ 85 files, 0 changed |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ **222/222 passed** (146 before this phase + 76 new) |
| — JSON parsing / model serialization | ✅ `test/data/models_test.dart` (types, paths, required keys, schema version, Arabic preservation, ordering) |
| — Index and individual Surah loading, missing asset, malformed JSON, invalid types | ✅ `test/data/local_json_service_test.dart` (in-memory bundle + the real assets) |
| — Repository: caching, LRU, concurrency, gating, retry, sources | ✅ `test/data/repository_test.dart` |
| — Translation selection (no fallback) | ✅ models + widget test (Somali notice shown, English not substituted) |
| — Teaching classification | ✅ four types, section enforcement, unknown type rejected |
| — Content validation (every rule family, both modes) | ✅ `test/data/validator_test.dart` (fixtures + the real assets) |
| — Verification status handling (UI) | ✅ `test/widget/content_states_test.dart` (sample/draft notices, release gating, error states) |
| — Offline guard (no network APIs, DB, backend or tracking packages) | ✅ `test/unit/offline_guard_test.dart` |
| — Existing screens on JSON data (all screens × so/ar/en × light/dark × 320dp × 2.0×) | ✅ matrix tests unchanged and passing |
| `dart run scripts/validate_content.dart` | ✅ **PASSED**: 0 errors, 6 expected warnings (4 source editions not yet recorded, sample source present, one intentionally missing Somali translation) |
| `dart run scripts/validate_content.dart --production` | ✅ **FAILED as designed** (exit 1): 273 errors (`INCOMPLETE_COLLECTION` 1, `NOT_VERIFIED` 62, `PLACEHOLDER_TEXT` 173, `PLACEHOLDER_SOURCE` 32, `SOURCE_EDITION` 4, `MISSING_TRANSLATION` 1) |
| `flutter build apk --debug` | ✅ built |
| **Run with internet disabled on an emulator/device** | ❌ **PENDING**: still no emulator or device (`adb devices` lists none; the emulator package is not installed, see PROJECT_SETUP_REPORT.md §6.2) |

**What partly substitutes for the offline device test:** all content comes from bundled assets (tested). The static guard finds no network API in `lib/`. The release manifest declares no `INTERNET` permission (verified on the Phase 3 release APK). This is not a substitute for actually running the app in airplane mode, which remains pending.

### 11.1 Screenshots (web build, 375×812, Somali)
`docs/screenshots/phase5/`: `01-list-from-json-so.jpg` (list read from surah_index.json), `02-missing-translation-empty-section-so.jpg` (empty Commands section and missing Somali explanation shown as missing), `03-reference-from-metadata-so.png` (reference label resolved from metadata.json), `04-draft-notice-so.jpg` (draft Surah with the "not yet reviewed" notice).

## 12. Known limitations
- Only 4 sample Surahs are bundled. All teaching text is placeholder, by design.
- `surah_index.json` is partial. Ayah counts for the other 110 Surahs, from a cited reference, come in Phase 6.
- Tafsir editions are not recorded (blocker B-03), so production validation fails on `SOURCE_EDITION` by design.
- The validator reports only the **first** structural error per file (it reuses the strict parsers). Semantic rules report all issues.
- `POSSIBLE_VERSE_TEXT` is a heuristic warning. Human review decides.
- The release gate depends on build configuration. The Phase 7 release script must refuse `ALLOW_UNVERIFIED` (documented in CLAUDE.md).
- The localhost web preview passes `--dart-define=ALLOW_UNVERIFIED=true` so the sample content is visible in release mode.

## 13. Pending work
- **Phase 6:** the complete 114-entry index from a cited metadata source; content-track tooling.
- On-device offline verification (needs an emulator or phone).
- Teaching-text search index (full search phase).
- The release script guard against `ALLOW_UNVERIFIED` (Phase 7).
- Human verification workflow for real content (Content Track, blocker B-01).
