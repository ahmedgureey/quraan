# Educational Content Review Report (Phase 26)

Date: 2026-12-23.

## Review status

| Check | Status |
|-------|--------|
| AI self-check against the downloaded Tafsir copies | Done, with the limits in TAFSIR_SOURCE_REPORT.md |
| Source check by a person | **Not done** |
| Review by a person qualified in Tafsir | **Not done**: no reviewer has been found (B-01) |
| Somali and Arabic read by native speakers | **Not done** |

All 114 files are `draft` with `aiAssisted: true`. All translations are only `translated`. Reviewer, date, approval and history fields are empty. The AI self-check is not an approval.

## Test results (2026-12-23, Windows, final code and content)

| Check | Result |
|-------|--------|
| `flutter analyze` | 0 issues |
| Unit and data tests | 973 passed |
| Widget tests (without data journeys) | 256 passed |
| Data journeys: all 114 Surahs opened in so, ar, en | 7 passed |
| **Total** | **1,236 passed, 0 failed** |
| `validate_content.dart` | 0 errors, 11 known warnings |
| `validate_content.dart --production` | **Failed, as intended**: 6,982 errors, because nothing is approved |
| `validate_l10n.dart --production` | 0 errors, 0 warnings |
| Android debug APK | Built from the final code and content; not run on a device |
| Screenshots | 16 in `docs/screenshots/phase26/` |

New tests: `test/data/education_test.dart` and `test/widget/education_sections_test.dart`. Some older widget tests were changed because the page is longer and Surah names now repeat under Related Surahs.

## Not tested

- Any phone, tablet or emulator; iOS was not built (no Mac).
- TalkBack and VoiceOver.

## What the reviewers should look at first

1. The 96 revelation reports and their grades.
2. The 161 inferred lessons: is each a fair conclusion from the cited passage?
3. The 67 explicit lessons: is each really stated in the verses?
4. The basis of each related Surah.
5. Whether Somali, Arabic and English say the same thing.

Corrections go into `content/education/*.txt`, followed by `dart run tool/research/education_builder.dart` and the validator. Once a file has a review record the builder will not touch it; edit its JSON by the rules in CONTENT_VERIFICATION_WORKFLOW.md.
