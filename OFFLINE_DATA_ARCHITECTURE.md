# Offline Data Architecture

Phase 14, 2026-12-21. How the app stores, loads, gates and shows the religious content, entirely offline.

## 1. Rules

- **No backend, no database, no remote API, no runtime download.** Content is JSON bundled in the app; settings are `shared_preferences`.
- **The app shows only approved content in production.** Development builds show drafts with a "not yet reviewed" notice.
- **Screens never read JSON.** Everything goes through `SurahRepository`.

## 2. Asset structure

```
assets/data/
  metadata.json          schema version, languages, numbering, Tafsir sources (4)
  surah_index.json       114 entries: id, number, names {so, ar, en}, revelation,
                         ayahCount, path, status, contentStatus
  surahs/
    001.json … 114.json  one file per Surah (DATA_MODEL.md §5)
```

Registered in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/data/
    - assets/data/surahs/
```

114 files, 3.3 MB in total; the largest is `002.json` (76 KB).

**Why not `metadata/` + `content_manifest.json`** (as the Phase 14 prompt suggested): `surah_index.json` already is the manifest. It lists each file's path, review status and content status, and the validator keeps it in sync with the files (`INDEX_MISMATCH`, `ORPHAN_FILE`, `MISSING_FILE`, `STATUS_MISMATCH`). A second manifest would hold the same data and could drift. Moving the two small files into a `metadata/` folder would change paths in the app, scripts, tests and docs for no gain. The structure is unchanged.

## 3. Data access flow

```
rootBundle (assets inside the APK/IPA)
   │  bundle.load(path)  → bytes → utf8.decode → jsonDecode
   ▼
LocalJsonService          lib/data/services/local_json_service.dart
   │  loadMetadata()  loadIndex()  loadSurah(entry)
   │  strict fromJson models; every failure → ContentException
   ▼
JsonSurahRepository       lib/data/repositories/surah_repository.dart
   │  index + metadata: loaded once, cached (a failed load is forgotten so Retry works)
   │  Surahs: loaded on demand, LRU cache of 8, concurrent requests share one load
   │  gate 1: surah(n) refuses unverified Surahs unless allowsUnverified
   │  gate 2: languageApproved(surah, lang) for each language
   ▼
Screens                   surah_list / surah_details / search
```

| Layer | File | Responsibility |
|-------|------|----------------|
| Models | `lib/data/models/*.dart` | Immutable, pure-Dart, hand-written `fromJson` that reports the exact field path |
| Errors | `lib/data/content_exception.dart` | `ContentNotFoundException` (missing file or Surah), `ContentFormatException` (invalid JSON, missing field, wrong type, mismatched Surah number or ID), `UnsupportedSchemaException`, `ContentUnverifiedException` |
| Data source | `LocalJsonService` | Reads assets; checks that a file's number and ID match its index entry |
| Repository | `JsonSurahRepository` | Caching, approval gates, search (`searchSurahs`) |
| Validation | `lib/data/validators/surah_validator.dart` + `scripts/validate_content.dart` | Full content validation (JSON_VALIDATION_REPORT.md) |
| Error UI | `lib/app/content_error_message.dart` | Maps each exception to a localized message with Retry. No fallback content is ever made up |

## 4. Approval gates

| Build | Draft Surah | Verified Surah, language approved | Verified Surah, language not approved |
|-------|-------------|------------------------------------|---------------------------------------|
| Debug / profile (`ALLOW_UNVERIFIED` defaults to true) | Opens, with the "not yet reviewed" notice | Shown | Shown |
| Release (store) | Not opened: list row says "In preparation" | Shown | "Not yet available in this language" in every section |

- `kAllowUnverifiedContent` is a compile-time constant (`lib/core/constants/build_flags.dart`). Store builds must never pass `--dart-define=ALLOW_UNVERIFIED=true` (CLAUDE.md §1.5).
- Gate 2 is new in Phase 14. Before it, a verified Surah would have shown all three languages even when only some were approved.
- The release gate of the build (`validate_content.dart --production`) fails while anything is unapproved, so an unapproved file also cannot pass the release checklist.

**Current state:** all 114 Surahs are `draft` and all languages `translated`. A store build would therefore show 114 "In preparation" rows and no religious text. This is correct and intended until the human reviews (B-01) are done.

## 5. Language and direction

- One setting (`SettingsController`, saved in `shared_preferences`) sets both the UI language and the content language.
- `MaterialApp.locale` gives `Directionality` RTL for `ar` and LTR for `so`/`en`. Strings are never reversed by hand.
- Changing the language rebuilds the open screen. The repository's parsed `Surah` holds all three languages, so no file is reloaded and the open Surah and route stay in place.
- A missing or unapproved translation is shown as unavailable, never in another language.

## 6. Performance

- Start-up reads only `metadata.json` and `surah_index.json` (about 30 KB).
- A Surah file is parsed on the main isolate when opened (largest 76 KB, well under the 200 KB threshold for moving parsing to an isolate) and then cached.
- The list is a lazy `ListView.builder` over the 114 index entries.

## 7. Offline guarantees (checked automatically)

`test/unit/offline_guard_test.dart` checks that:
- `lib/` uses no network client or socket APIs;
- the research tools are never used by the app;
- no database, backend, analytics or `google_fonts` package is declared;
- content is registered as assets;
- the release Android manifest has no INTERNET permission (new in Phase 14);
- every bundled Surah file is in the index (new in Phase 14).
