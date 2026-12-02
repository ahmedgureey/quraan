# SURAH_CONTENT_TEMPLATE — Hanuunka Quraanka

The machine-readable template is [SURAH_CONTENT_TEMPLATE.json](SURAH_CONTENT_TEMPLATE.json). It follows schema v1 (DATA_MODEL.md §5), parses with the app's models, and passes development validation once a real Surah slot is filled in (tested in `test/data/content_template_test.dart`). It contains **placeholders only**: no religious content, no edition details and no review record.

It is not bundled with the app (it lives in the project root, not in `assets/`).

## 1. How to use it

1. Start from the Surah's existing file in `assets/data/surahs/NNN.json`. It already has the verified metadata. Copy the **content** parts of the template into it: `overview`, `commands`, `prohibitions`, `emptySections` and the `verification` fields.
2. **Never** change `id`, `number`, `names`, `revelation` or `ayahCount` by hand. They come from `scripts/build_surah_index.dart`. The template's `000` / `0` values are placeholders that the validator would reject.
3. Remove `"contentStatus": "pending"` (or set it to `"available"`) in **both** the Surah file and its `surah_index.json` entry.
4. Replace every placeholder text, and delete example items you do not need. The template shows one item of each classification.
5. Set statuses to `draft` and add the author's history entry (CONTENT_VERIFICATION_WORKFLOW.md §4).
6. Run `dart run scripts/validate_content.dart`.

## 2. Top-level fields

| Field | Fill in | Notes |
|-------|---------|-------|
| `schemaVersion` | `1` | Do not change |
| `id`, `number`, `names`, `revelation`, `ayahCount` | (generated) | Keep the generated values |
| `contentVersion` | `1`, then +1 for every change after review has started | WF §6 |
| `emptySections` | `[]`, or `["commands"]` / `["prohibitions"]` / both | **Only** after review confirmed there are no teachings of that kind. Leaving a section empty without declaring it means "unfinished" (CG §4.2) |
| `overview.text.{so,ar,en}` | 2–4 sentences, or `null` until written | Paragraphs separated by a blank line |
| `overview.references` | ≥ 1 reference before verification | §4 |
| `commands` | 0–10 items | §3 |
| `prohibitions` | 0–10 items | §3 |
| `verification` | §5 | |

## 3. Teaching item

| Field | Fill in |
|-------|---------|
| `id` | `NNN-cNN` (commands) or `NNN-pNN` (prohibitions), unique and stable: never renumber after review starts; a deleted ID is not reused |
| `order` | 1..n, contiguous |
| `type` | `explicit_command` / `derived_guidance` (commands); `explicit_prohibition` / `derived_warning` (prohibitions). See CG §5 |
| `nature` | `null`, or one of CG §7 when the sources settle it |
| `title.{so,ar,en}` | 3–10 words |
| `explanation.{so,ar,en}` | 1–3 sentences |
| `verses` | `[{"from": a, "to": b}, …]`: numbers only, within the Surah |
| `references` | ≥ 1 (§4) |
| `verification.status` | Lifecycle state of this item |
| `verification.flags` | `[]`, or any of `disputed`, `legal_ruling`, `context_sensitive` (CG §9) |
| `verification.notes` | Why the classification was chosen, plus open points; `null` if none (never shown to users). AI-drafted notes start with "AI research note (unreviewed):" |

## 4. Reference

| Field | Fill in |
|-------|---------|
| `sourceId` | `saadi`, `ibn-kathir`, `muyassar` or `mukhtasar` |
| `surah` | Normally this Surah's number |
| `verses` | Verses whose explanation supports the point |
| `location.volume/page/section` | From the selected edition, by the person who looked, else `null` |
| `edition` | `null` unless a different edition from metadata.json was used |
| `digitalReference` | `null`, or `<work> (<language>), <provider>: <URL> (verse S:A; accessed YYYY-MM-DD)` for a copy that was actually opened. Every real reference needs this or a printed `location` (`UNTRACEABLE_REFERENCE`) |
| `status` | Lifecycle state of this reference |

## 5. Verification block

| Field | Fill in |
|-------|---------|
| `status` | Surah lifecycle state (WF §3) |
| `aiAssisted` | `true` if any AI-produced text was used; never reset |
| `reviewedBy`, `reviewedAt` | **Only** the approving scholar, at final approval; otherwise `null` |
| `approvedContentVersion`, `approvedContentHash` | **Only** at final approval (WF §4 step 6); otherwise `null` |
| `translations.{so,ar,en}` | Per-language state (WF §8) |
| `history` | Append-only review entries (WF §5). Empty in the template: entries describe real reviews only |

History entry shape:

```json
{"date": "YYYY-MM-DD", "status": "under_review", "reviewerId": "R-NN",
 "role": "source_checker", "contentVersion": 1, "language": null,
 "notes": "…", "corrections": []}
```

## 6. Placeholder markers

Template text carries `PLACEHOLDER` (en), `KU-MEEL-GAAR` (so) or `مؤقت` (ar). The validator accepts them in development and rejects them in verified or production content, so a forgotten placeholder cannot ship.
