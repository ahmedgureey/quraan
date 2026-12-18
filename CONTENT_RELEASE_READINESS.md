# CONTENT_RELEASE_READINESS — after Phase 11 (2026-12-18)

**Summary: no religious content is ready for release.** All 114 Surahs are technically valid drafts with an AI-assisted source audit. None is approved by a qualified scholar, so none may ship. The release protections are in place and were not weakened.

## 1. Readiness by category

| Category | Surahs | Meaning |
|----------|-------:|---------|
| Technically valid (structure, references traceable, no 4+-word verse wording found, audit record complete) | 114 | Passes development validation; usable in debug builds and for review |
| Source-checked by a human against the selected edition | 0 | Not started (B-01, B-03) |
| `under_review` | 0 | No reviewer exists, and a review cannot be recorded on their behalf (CONTENT_VERIFICATION_REPORT.md §8) |
| `revision_required` | 0 | — |
| `verified` (scholar-approved for the current version) | 0 | — |
| Translations (so, en) reviewed | 0 | Phase 12 is not started; it requires the owner's approval |
| **Must not be released** | **114** | Everything: all content is `draft` |

### Within the drafts: highest-risk content (do not show even in a preview to the public)

| Risk | Items |
|------|-------|
| `legal_ruling` | 55 |
| `disputed` | 12 |
| `context_sensitive` | 58 |
| Corrections not made for lack of evidence | 3: 009 overview, 062-p02, 076 overview |
| Classification questions (commands to the Prophet ﷺ) | 16 |

These counts overlap, because one item can carry several flags. The full lists are in SCHOLAR_REVIEW_PACKAGE.md §3.

## 2. Release protections (checked 2026-12-18, unchanged)

| Protection | Status |
|------------|--------|
| Production validator (`validate_content.dart --production`) | Rejects the bundle: `NOT_VERIFIED` 4,869, `EMPTY_SECTION_UNDECLARED` 7, `SOURCE_EDITION` 4 |
| Runtime gate (`kAllowUnverifiedContent`, false in release builds) | Unchanged. Release builds do not open non-verified Surahs |
| Release-script guard against `ALLOW_UNVERIFIED=true` | Unchanged |
| Draft content identifiable | Every file has `status: draft`, `aiAssisted: true`. The app shows the "draft, in preparation" notice in debug builds |
| Changes to approved content invalidate the approval | Content fingerprint and `contentVersion` checks (`APPROVAL_INVALIDATED`, `APPROVAL_OUTDATED`). The 91 Surahs changed in Phase 11 had their version raised |
| Traceable review history per version | `verification.history` (append-only, validated); empty everywhere, because no review has taken place |
| Translation approval separate from content approval | `verification.translations` per language plus language-review entries |
| Verified vs draft distinguishable in the app | Yes (status per Surah, item and reference; release gating) |
| New in Phase 11 | Test that fails if any status is above `draft` or if any approval or history field is filled; audit-record completeness check; `DUPLICATE_CONTENT` warning |

## 3. Other release blockers (not content accuracy)

| Blocker | Description |
|---------|-------------|
| B-01 | No qualified reviewers |
| B-03 | Tafsir editions not selected (`SOURCE_EDITION`) |
| B-02 / D-12 | Package ID and app name not decided (`com.example.hanuunkaquraanka`) |
| R-06 | No iOS build or device test on Windows |
| — | No on-device test of any build |

## 4. Path to a first release

1. The owner appoints a scholar, a source checker and language reviewers (B-01), and chooses the editions (B-03).
2. The review follows SCHOLAR_REVIEW_PACKAGE.md, one Surah at a time. Short Surahs can be approved first. The app can ship a partial set only if the owner decides so; the validator's production mode currently requires all 114 Surahs.
3. Each approved Surah reaches `verified` with history entries that match.
4. Translations are reviewed in Phase 12, after the owner approves that phase.
5. `validate_content.dart --production` passes. Only then can a store build be made.
