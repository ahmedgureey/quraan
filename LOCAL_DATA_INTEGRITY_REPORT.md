# Local Data Integrity Report: Phase 27

Date: 2026-12-23

## 1. Integrity checker

```
dart run scripts/check_data_integrity.dart     # exit code 1 on any problem
```

The logic is `lib/data/validators/data_integrity.dart` (pure Dart); the tool adds the file reading. It reads every file under `assets/data/` once.

| Check | What it finds |
|-------|---------------|
| Missing or unexpected files | Any of the 114 Surah files, 114 educational files, the index or the metadata is absent; a file that does not belong |
| Malformed JSON | Syntax errors, broken UTF-8, a field written twice in one object (an ordinary parser silently keeps the last) |
| Duplicate IDs | The same Surah in two files or twice in the index; the same teaching or lesson ID twice |
| Incorrect Surah numbers | File name, `id`, `number` and index place disagree |
| Missing required fields | From the JSON Schemas |
| Invalid language fields | `so`, `ar` or `en` missing, empty, of the wrong type, or an unknown language |
| Missing or unknown references | A teaching or educational statement without a reference, or a source that `metadata.json` does not describe |
| Other schema errors | Wrong types, unknown fields, values that are not allowed |

It then runs the content rules of `validate_content.dart`.

**Result (2026-12-23):** 230 files read, 0 problems in all eight checks; content rules 0 errors, 11 warnings (known: empty sections and similar points that a reviewer must decide). PASSED.

`test/data/data_integrity_test.dart` damages copies of the real files in each of these ways and checks that the right check fails.

## 2. Completeness checker

```
dart run scripts/check_completeness.dart [--details] [--production]
```

It covers the 114 Surahs, the three languages, the educational sections, commands and guidance, prohibitions and warnings, references, approval, translation and proofreading status. The three answers are never mixed:

| Answer | Result (2026-12-23) |
|--------|---------------------|
| **Missing**: must be written | 0 of 114 Surahs |
| **Undecided**: an empty section that no reviewer has confirmed | 7 of 114: prohibitions of 94, 97, 106, 109, 110; commands of 104, 111 |
| **Not approved**: written, waiting for people | 114 of 114 |

- Every Surah and every educational file is `draft`; every translation is `translated`; the language and meaning reviews are `pending`; the educational text has no proofreading record.
- Missing content fails the tool. Unapproved content fails it only with `--production`, so **a production check does not pass today**, as intended.
- The tool only reports. It writes nothing and suggests no religious text. The seven empty sections are not to be filled to make the list shorter.

## 3. Limits

These tools check structure, presence and recorded status. They cannot tell whether a religious statement is right. That needs a qualified reviewer (blocker B-01).
