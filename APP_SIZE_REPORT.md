# App Size Report: Phase 27

Date: 2026-12-23. Measured on release builds made on this machine (`flutter build apk --release`, with `--analyze-size` for the details). Bytes are file sizes, not store download sizes.

## 1. Size

| Build | Bytes |
|-------|------:|
| arm64 only (`--target-platform android-arm64`), before Phase 27 | 22,154,866 |
| The same, after Phase 27 | 22,220,642 (+65,776) |
| Split, arm64-v8a | 21,951,378 |
| Split, armeabi-v7a | 19,458,398 |
| Split, x86_64 | 23,435,150 |

The increase is the new code (backup, recovery, checks).

| Part (split arm64) | In the APK | Unpacked |
|--------------------|-----------:|---------:|
| Flutter engine (`libflutter.so`) | 11,747,864 | 11,747,864 |
| App and framework code (`libapp.so`) | 6,423,432 | 6,423,432 |
| Fonts and font licences | 1,911,041 | 4,295,734 |
| Content (114 Surahs, 114 educational files, index, metadata) | 833,538 | 4,494,674 |
| Java/Kotlin code | 395,751 | 858,540 |
| Other plugin libraries | 139,728 | 139,728 |

About 83% is the Flutter engine and compiled code, which the project cannot shrink by removing files.

## 2. Findings

| Item | Decision |
|------|----------|
| Fonts: 12 files | All used: 3 weights each of Inter and Noto Sans Arabic, 2 weights each of the 3 Arabic reading fonts. Kept. Not subset: the licences reserve font names (ARABIC_FONT_AUDIT.md) |
| Material icons | Already reduced by the build from 1,645,184 to 9,168 bytes |
| `assets/icons/`, `assets/images/` | Contain only `.gitkeep` and are not bundled. No effect on size |
| Icons in `AppIcons` | All used |
| JSON without spaces | Would save about 56 KB in the APK. Not done: reviewers need readable files and clear differences |
| Plugin libraries for other processors | An arm64-only build still carries 212,552 bytes of them. `--split-per-abi` or an app bundle leaves them out |

**No file was removed: nothing bundled was found to be unused.**

## 3. Advice for release

Publish an app bundle (`flutter build appbundle`), so each phone downloads only its own part. That was not built or measured in this phase. The iOS size is unknown (no Mac).
