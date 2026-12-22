# Local User Data Report: Phase 24

Storage: `shared_preferences` only. No backend, database, account or network. Policy text: PRIVACY_POLICY.md. Key table: DATA_MODEL.md §10.

| Key | Content | Limit |
|-----|---------|-------|
| `user.v1.favorites` | List of Surah IDs | 114, each once |
| `user.v1.bookmarks` | List of Surah IDs, newest first | 114, each once |
| `user.v1.recents` | List of Surah IDs, newest first, no times | 20 |
| `user.v1.positions` | JSON: ID → block and fraction | one per Surah |
| `user.v1.note.<ID>` | Note text | 5,000 characters, one key per Surah |

IDs are the unique Surah IDs `001`–`114`, independent of language.

## Missing or damaged data

| Case | Result |
|------|--------|
| Nothing stored | Empty lists, no error |
| Wrong type (text where a list belongs) | Treated as empty |
| Unknown ID, number outside 1–114, duplicate | Entry skipped, the rest kept |
| Broken JSON in positions | No saved positions |
| Fraction outside 0–1 | That entry skipped |
| One damaged note | Only that note is lost |
| Saved block no longer exists after a content update | The Surah does not restore a place |

A damaged value is overwritten the next time that list is saved.

## When saving fails

Every write reports success. For favorites, bookmarks, clearing the history, resetting progress and notes, the reader sees "This could not be saved on your device". A failed note stays in the editor. History and reading position are saved silently and a failure there is not shown.

## Privacy

- Nothing is sent. Text leaves the app only when the reader uses Share, and notes are never part of it.
- Android: excluded from backup and device transfer (Phase 21 setting, unchanged). iOS: may be part of the reader's own device backup.
- Notes are not encrypted by the app. The privacy policy advises against writing secrets in them.
- Uninstalling deletes everything; there is no export. The note editor says so.
- `security_guard_test.dart` fails if a new key is stored without being listed there.
