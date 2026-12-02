# SURAH_INDEX_REPORT — Phase 6

> Date: 2026-12-02 · Status: **Phase 6 implemented, awaiting owner approval.**
> Every result below comes from a command that was actually run, unless it is marked **PENDING**.

## 1. Index status

| Item | Status |
|------|--------|
| `assets/data/surah_index.json` | ✅ **114 entries**, numbers 1–114 in canonical order, IDs `001`–`114` |
| `assets/data/surahs/NNN.json` | ✅ **114 files**, one per Surah, schema v1 |
| Ayah counts | ✅ sum to **6,236** (Hafs) |
| Makki / Madani | ✅ 86 / 28 |
| Names | ✅ Arabic and English from verified sources; Somali derived by a documented rule (§3), **pending native-speaker review** |
| Teaching content | 4 Surahs keep their Phase 5 **sample** content (1, 2, 103, 112). **110 are `pending`** (no religious text) |

## 2. Metadata verification sources

| Source | Used for | Licence |
|--------|----------|---------|
| **Tanzil Quran metadata**, `quran-data.xml` v1.0 — https://tanzil.net/res/text/metadata/quran-data.xml | numbers, ayah counts, Arabic names, Makki/Madani (primary) | CC BY (Tanzil.info) |
| **Quran.com API v4** `/chapters` — https://api.quran.com/api/v4/chapters?language=en | independent cross-check of all the above; English transliteration (`name_simple`); scholarly transliteration (`name_complex`) as the basis for Somali | public API |

**Cross-check result (downloaded and compared 2026-12-02):** both sources list 114 Surahs. **0 differences** in ayah count, Arabic name (diacritics ignored) or revelation type, and the total is 6,236.

`scripts/build_surah_index.dart` re-runs this comparison and **refuses to write anything** if the sources disagree. The sources are recorded in `metadata.json` (`surahMetadataSources`, `surahMetadataVerifiedAt`). Numbers, counts and names were taken from these files, not from AI memory.

To regenerate:
```powershell
curl.exe -L -o quran-data.xml https://tanzil.net/res/text/metadata/quran-data.xml
```
```powershell
curl.exe -L -o chapters.json "https://api.quran.com/api/v4/chapters?language=en"
```
```powershell
dart run scripts/build_surah_index.dart quran-data.xml chapters.json
```
The build fetches nothing at runtime: the app reads only the bundled JSON.

## 3. Naming conventions

**Surah names are names, not translations of their meanings.** No meaning field ("The Opening") is displayed.

### Arabic
- Taken verbatim from Tanzil (identical to Quran.com after removing diacritics), e.g. الفاتحة, آل عمران, يس, ص.
- Written without tashkeel, as is standard in UI lists. The hamza forms present in the sources (آل, الإخلاص, الأنعام) are kept.
- Stored as real UTF-8 characters and always rendered RTL in the Naskh font (tested).

### English
- Quran.com `name_simple`, a single consistent ASCII transliteration: Al-Fatihah, Al-Baqarah, Ali 'Imran, Ya-Sin, Al-'Asr, An-Nas.
- The ʿayn is shown as an apostrophe ('), as in that system. The Phase 5 sample names were synced to it ("Al-Asr" → "Al-'Asr").

### Somali (proposed, pending native-speaker review)
Derived mechanically from Quran.com's scholarly transliteration (`name_complex`), which marks long vowels and the Arabic letters Somali writes differently:

| Rule | Example |
|------|---------|
| Long vowels are doubled (ā ī ū á → aa ii uu aa) | Al-Fātiĥah → **Al-Faatixah**, Yūsuf → **Yuusuf** |
| ح (ĥ) → **x** | Ar-Raĥmān → **Ar-Raxmaan**, Muĥammad → **Muxammad**, Nūĥ → **Nuux** |
| ع (`) → **c** (C at word start) | Āli `Imrān → **Aali-Cimraan**, `Abasa → **Cabasa**, Al-`Aşr → **Al-Casr** |
| Emphatic ص ط ض (ş ţ đ) → s t d | Aş-Şāffāt → **As-Saaffaat**, Ađ-Đuĥaá → **Ad-Duxaa** |
| Hamza on an initial vowel is dropped; internal hamza kept as ' | Al-'Ikhlāş → **Al-Ikhlaas**, Al-Mā'idah → **Al-Maa'idah** |
| kh, sh, dh, th, gh, q, j, z kept; assimilated article kept | **Al-Kawthar**, **Ash-Shams**, **An-Naas**, **Az-Zumar** |
| Names ending in ة end in **-ah** | المجادلة → **Al-Mujaadilah** |
| Words are joined with hyphens | **Aali-Cimraan**, **Yaa-Siin** |

- **Override (documented in the script):** 21 الأنبياء → **Al-Anbiyaa**, because the source's "Al-'Anbyā" omits the *i*.
- **Bugs found in review and fixed before release:** doubled capitals after the initial ʿayn ("CImraan"), and a tripled vowel from short a + alif maqṣūra ("Shuuraaa"). Tests now forbid both patterns.
- **Open choices for the reviewer:** whether ث/ذ/غ/ز should be kept (th, dh, gh, z, as now, common in Somali religious writing) or localized (s, d, q, s, as in everyday Somali loanwords such as *xadiis*, *luqad*). Also Quraysh vs Qureysh, and Saba / An-Naba without a final hamza (as in the source).
- These match all six names given in the Phase 6 brief: Al-Faatixah, Al-Baqarah, Aali-Cimraan, Al-Ikhlaas, Al-Falaq, An-Naas.

## 4. JSON file structure
- 114 files at `assets/data/surahs/001.json` … `114.json`, all schema v1 (DATA_MODEL.md §5).
- New optional field **`contentStatus`**: `"available"` (default) | `"pending"`, in each Surah file and copied into its index entry.
- A **pending** file has the full structure but no religious text: overview text `null` in all three languages, no references, empty `commands` and `prohibitions`, `verification.status: "placeholder"`, never verified.
- **Why:** an empty array alone would read as "this Surah has no commands". `pending` makes "not written yet" explicit, so the UI says "In preparation", never "No items".
- The Phase 5 sample files (1, 2, 103, 112) keep their content. Only their names, revelation type and ayah count were synced to the verified metadata.

## 5. Navigation implementation
- **One** reusable `SurahDetailsScreen` serves all 114 (route `/surah` with `SurahRouteArgs(number)`). No per-Surah screens.
- Surah List: lazy `ListView.separated` with a `PageStorageKey`. Rows have stable keys (`surah-NNN`). The list route stays mounted under the details page, so **Back returns to the same scroll position** (tested with Surah 114).
- Pending Surahs show the header (number, names, metadata), a "being prepared" notice, and the three sections each marked "In preparation" without item counts.
- Gate: pending files contain no religious text, so they open **in every build**, release included. Unverified *sample* content stays gated in release builds ("In preparation" in the list; "not available yet" when opened).
- Prev/next now walks all 114 Surahs. Search covers the full index (number, Somali, Arabic, English).

## 6. Validation results
Validator additions: `CONTENT_STATUS_MISMATCH` (index ≠ file), `PENDING_HAS_CONTENT` (pending file holds text, references or teachings), pending marked verified → `INVALID_VERIFICATION_STATE`, and `CONTENT_PENDING` (production). All Phase 5 rules (114 count, 1–114, canonical order, duplicates, names, paths, file existence, index ↔ file match, schema) apply to the full set.

| Command | Result |
|---------|--------|
| `dart run scripts/validate_content.dart` | ✅ **PASSED**: 114 Surahs, 0 errors, 6 expected warnings (4 source editions not recorded, sample source present, one intentional missing Somali translation in 112) |
| `dart run scripts/validate_content.dart --production` | ✅ **FAILED as designed** (exit 1): 382 errors = `CONTENT_PENDING` 110, `NOT_VERIFIED` 62, `PLACEHOLDER_TEXT` 173, `PLACEHOLDER_SOURCE` 32, `SOURCE_EDITION` 4, `MISSING_TRANSLATION` 1. **No** `INCOMPLETE_COLLECTION` or `AYAH_TOTAL`: the structure is complete |

## 7. Testing results

| Check | Result |
|-------|--------|
| `dart format .` | ✅ 88 files, 0 changed |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ **245/245 passed** (+22 this phase) |
| Complete index, order, unique IDs/numbers, paths, file existence, names, 6,236 total | ✅ `test/data/surah_index_test.dart` |
| Metadata spot checks (names of 1, 2, 3, 112, 113, 114; ayah counts; 28 Madani) | ✅ |
| Naming-convention checks (Somali charset, no "CI"/"aaa", Arabic-only, ASCII English) | ✅ |
| Every one of the 114 files loads and matches its index entry; 110 pending files are empty | ✅ |
| **Navigation to every Surah** (114 details pages opened in one widget test) | ✅ `test/widget/full_index_navigation_test.dart` |
| Last Surah from the list and scroll position kept on Back | ✅ |
| Search by number / Somali / Arabic / English on the full index, result opens | ✅ |
| Pending state (RTL Arabic, dark mode; release gating; "In preparation" ≠ "no items") | ✅ |
| Validator pending rules (fixtures) | ✅ |
| Existing screen matrix (so/ar/en × light/dark × 320dp × 2.0×, 4 phone sizes) | ✅ unchanged and passing |
| `flutter build apk --debug` | ✅ built |
| **Offline run on an emulator/device** | ❌ **PENDING**: no emulator or device available (`adb devices` empty) |

### 7.1 Screenshots (web build, 375×812, Somali)
`docs/screenshots/phase6/`: `01-list-114-so.jpg` (top of the full list with pending notes), `02-list-scrolled-so.jpg` (middle of the list), `03-pending-surah-114-so.jpg` (An-Naas: pending state in all three sections, previous = Al-Falaq).

## 8. Performance considerations
- The index for 114 Surahs is ~35 KB (35,277 bytes) and is the only content file read at start-up. **No Surah file is read until opened** (repository test). The 114 files are never preloaded.
- Pending files are ~0.6 KB each. The whole content bundle (metadata, index, 114 files) is 144 KB (147693 bytes).
- The list is lazy (`ListView.separated`); only visible rows are built. Stable keys and a `PageStorageKey` keep scrolling smooth and the position preserved.
- The repository caches up to 8 parsed Surahs (LRU), with no background work, no new dependencies and no animations added.

## 9. Known limitations
- **Somali names are proposed** (rule-derived) and need native-speaker review. Some letter choices (th/dh/gh/z) are open decisions (§3).
- Arabic names are shown without tashkeel (standard for lists). Verse text is never shown.
- The English transliteration uses ASCII apostrophes for ʿayn/hamza, per the Quran.com system.
- Content: 110 Surahs are pending and 4 hold sample text. No religious content exists yet.
- Search is basic (Phase 15 completes normalization and teaching-text search).
- On-device offline verification is still pending.

## 10. Remaining content requirements
For each of the 114 Surahs (Content Track, DATA_MODEL.md §6): overview + up to 10 commands + up to 10 prohibitions, written from the four Tafsir sources with verse numbers and Tafsir references (edition, volume, page), translated into all three languages, then source-checked and reviewed by a qualified reviewer, set to `verified`, and `contentStatus` → `available`. Production also needs the four source editions recorded (B-03). Until then, production validation fails by design.

## 11. Complete index (generated from `surah_index.json`)

| # | Somali | Arabic | English | Āyāt | Type | Content |
|---|--------|--------|---------|------|------|---------|
| 1 | Al-Faatixah | الفاتحة | Al-Fatihah | 7 | makki | available |
| 2 | Al-Baqarah | البقرة | Al-Baqarah | 286 | madani | available |
| 3 | Aali-Cimraan | آل عمران | Ali 'Imran | 200 | madani | pending |
| 4 | An-Nisaa | النساء | An-Nisa | 176 | madani | pending |
| 5 | Al-Maa'idah | المائدة | Al-Ma'idah | 120 | madani | pending |
| 6 | Al-Ancaam | الأنعام | Al-An'am | 165 | makki | pending |
| 7 | Al-Acraaf | الأعراف | Al-A'raf | 206 | makki | pending |
| 8 | Al-Anfaal | الأنفال | Al-Anfal | 75 | madani | pending |
| 9 | At-Tawbah | التوبة | At-Tawbah | 129 | madani | pending |
| 10 | Yuunus | يونس | Yunus | 109 | makki | pending |
| 11 | Huud | هود | Hud | 123 | makki | pending |
| 12 | Yuusuf | يوسف | Yusuf | 111 | makki | pending |
| 13 | Ar-Racd | الرعد | Ar-Ra'd | 43 | madani | pending |
| 14 | Ibraahiim | ابراهيم | Ibrahim | 52 | makki | pending |
| 15 | Al-Xijr | الحجر | Al-Hijr | 99 | makki | pending |
| 16 | An-Naxl | النحل | An-Nahl | 128 | makki | pending |
| 17 | Al-Israa | الإسراء | Al-Isra | 111 | makki | pending |
| 18 | Al-Kahf | الكهف | Al-Kahf | 110 | makki | pending |
| 19 | Maryam | مريم | Maryam | 98 | makki | pending |
| 20 | Taahaa | طه | Taha | 135 | makki | pending |
| 21 | Al-Anbiyaa | الأنبياء | Al-Anbya | 112 | makki | pending |
| 22 | Al-Xajj | الحج | Al-Hajj | 78 | madani | pending |
| 23 | Al-Mu'minuun | المؤمنون | Al-Mu'minun | 118 | makki | pending |
| 24 | An-Nuur | النور | An-Nur | 64 | madani | pending |
| 25 | Al-Furqaan | الفرقان | Al-Furqan | 77 | makki | pending |
| 26 | Ash-Shucaraa | الشعراء | Ash-Shu'ara | 227 | makki | pending |
| 27 | An-Naml | النمل | An-Naml | 93 | makki | pending |
| 28 | Al-Qasas | القصص | Al-Qasas | 88 | makki | pending |
| 29 | Al-Cankabuut | العنكبوت | Al-'Ankabut | 69 | makki | pending |
| 30 | Ar-Ruum | الروم | Ar-Rum | 60 | makki | pending |
| 31 | Luqmaan | لقمان | Luqman | 34 | makki | pending |
| 32 | As-Sajdah | السجدة | As-Sajdah | 30 | makki | pending |
| 33 | Al-Axzaab | الأحزاب | Al-Ahzab | 73 | madani | pending |
| 34 | Saba | سبإ | Saba | 54 | makki | pending |
| 35 | Faatir | فاطر | Fatir | 45 | makki | pending |
| 36 | Yaa-Siin | يس | Ya-Sin | 83 | makki | pending |
| 37 | As-Saaffaat | الصافات | As-Saffat | 182 | makki | pending |
| 38 | Saad | ص | Sad | 88 | makki | pending |
| 39 | Az-Zumar | الزمر | Az-Zumar | 75 | makki | pending |
| 40 | Ghaafir | غافر | Ghafir | 85 | makki | pending |
| 41 | Fussilat | فصلت | Fussilat | 54 | makki | pending |
| 42 | Ash-Shuuraa | الشورى | Ash-Shuraa | 53 | makki | pending |
| 43 | Az-Zukhruf | الزخرف | Az-Zukhruf | 89 | makki | pending |
| 44 | Ad-Dukhaan | الدخان | Ad-Dukhan | 59 | makki | pending |
| 45 | Al-Jaathiyah | الجاثية | Al-Jathiyah | 37 | makki | pending |
| 46 | Al-Axqaaf | الأحقاف | Al-Ahqaf | 35 | makki | pending |
| 47 | Muxammad | محمد | Muhammad | 38 | madani | pending |
| 48 | Al-Fatx | الفتح | Al-Fath | 29 | madani | pending |
| 49 | Al-Xujuraat | الحجرات | Al-Hujurat | 18 | madani | pending |
| 50 | Qaaf | ق | Qaf | 45 | makki | pending |
| 51 | Adh-Dhaariyaat | الذاريات | Adh-Dhariyat | 60 | makki | pending |
| 52 | At-Tuur | الطور | At-Tur | 49 | makki | pending |
| 53 | An-Najm | النجم | An-Najm | 62 | makki | pending |
| 54 | Al-Qamar | القمر | Al-Qamar | 55 | makki | pending |
| 55 | Ar-Raxmaan | الرحمن | Ar-Rahman | 78 | madani | pending |
| 56 | Al-Waaqicah | الواقعة | Al-Waqi'ah | 96 | makki | pending |
| 57 | Al-Xadiid | الحديد | Al-Hadid | 29 | madani | pending |
| 58 | Al-Mujaadilah | المجادلة | Al-Mujadila | 22 | madani | pending |
| 59 | Al-Xashr | الحشر | Al-Hashr | 24 | madani | pending |
| 60 | Al-Mumtaxanah | الممتحنة | Al-Mumtahanah | 13 | madani | pending |
| 61 | As-Saf | الصف | As-Saf | 14 | madani | pending |
| 62 | Al-Jumucah | الجمعة | Al-Jumu'ah | 11 | madani | pending |
| 63 | Al-Munaafiquun | المنافقون | Al-Munafiqun | 11 | madani | pending |
| 64 | At-Taghaabun | التغابن | At-Taghabun | 18 | madani | pending |
| 65 | At-Talaaq | الطلاق | At-Talaq | 12 | madani | pending |
| 66 | At-Taxriim | التحريم | At-Tahrim | 12 | madani | pending |
| 67 | Al-Mulk | الملك | Al-Mulk | 30 | makki | pending |
| 68 | Al-Qalam | القلم | Al-Qalam | 52 | makki | pending |
| 69 | Al-Xaaqqah | الحاقة | Al-Haqqah | 52 | makki | pending |
| 70 | Al-Macaarij | المعارج | Al-Ma'arij | 44 | makki | pending |
| 71 | Nuux | نوح | Nuh | 28 | makki | pending |
| 72 | Al-Jinn | الجن | Al-Jinn | 28 | makki | pending |
| 73 | Al-Muzzammil | المزمل | Al-Muzzammil | 20 | makki | pending |
| 74 | Al-Muddaththir | المدثر | Al-Muddaththir | 56 | makki | pending |
| 75 | Al-Qiyaamah | القيامة | Al-Qiyamah | 40 | makki | pending |
| 76 | Al-Insaan | الانسان | Al-Insan | 31 | madani | pending |
| 77 | Al-Mursalaat | المرسلات | Al-Mursalat | 50 | makki | pending |
| 78 | An-Naba | النبإ | An-Naba | 40 | makki | pending |
| 79 | An-Naazicaat | النازعات | An-Nazi'at | 46 | makki | pending |
| 80 | Cabasa | عبس | 'Abasa | 42 | makki | pending |
| 81 | At-Takwiir | التكوير | At-Takwir | 29 | makki | pending |
| 82 | Al-Infitaar | الإنفطار | Al-Infitar | 19 | makki | pending |
| 83 | Al-Mutaffifiin | المطففين | Al-Mutaffifin | 36 | makki | pending |
| 84 | Al-Inshiqaaq | الإنشقاق | Al-Inshiqaq | 25 | makki | pending |
| 85 | Al-Buruuj | البروج | Al-Buruj | 22 | makki | pending |
| 86 | At-Taariq | الطارق | At-Tariq | 17 | makki | pending |
| 87 | Al-Aclaa | الأعلى | Al-A'la | 19 | makki | pending |
| 88 | Al-Ghaashiyah | الغاشية | Al-Ghashiyah | 26 | makki | pending |
| 89 | Al-Fajr | الفجر | Al-Fajr | 30 | makki | pending |
| 90 | Al-Balad | البلد | Al-Balad | 20 | makki | pending |
| 91 | Ash-Shams | الشمس | Ash-Shams | 15 | makki | pending |
| 92 | Al-Layl | الليل | Al-Layl | 21 | makki | pending |
| 93 | Ad-Duxaa | الضحى | Ad-Duhaa | 11 | makki | pending |
| 94 | Ash-Sharx | الشرح | Ash-Sharh | 8 | makki | pending |
| 95 | At-Tiin | التين | At-Tin | 8 | makki | pending |
| 96 | Al-Calaq | العلق | Al-'Alaq | 19 | makki | pending |
| 97 | Al-Qadr | القدر | Al-Qadr | 5 | makki | pending |
| 98 | Al-Bayyinah | البينة | Al-Bayyinah | 8 | madani | pending |
| 99 | Az-Zalzalah | الزلزلة | Az-Zalzalah | 8 | madani | pending |
| 100 | Al-Caadiyaat | العاديات | Al-'Adiyat | 11 | makki | pending |
| 101 | Al-Qaaricah | القارعة | Al-Qari'ah | 11 | makki | pending |
| 102 | At-Takaathur | التكاثر | At-Takathur | 8 | makki | pending |
| 103 | Al-Casr | العصر | Al-'Asr | 3 | makki | available |
| 104 | Al-Humazah | الهمزة | Al-Humazah | 9 | makki | pending |
| 105 | Al-Fiil | الفيل | Al-Fil | 5 | makki | pending |
| 106 | Quraysh | قريش | Quraysh | 4 | makki | pending |
| 107 | Al-Maacuun | الماعون | Al-Ma'un | 7 | makki | pending |
| 108 | Al-Kawthar | الكوثر | Al-Kawthar | 3 | makki | pending |
| 109 | Al-Kaafiruun | الكافرون | Al-Kafirun | 6 | makki | pending |
| 110 | An-Nasr | النصر | An-Nasr | 3 | madani | pending |
| 111 | Al-Masad | المسد | Al-Masad | 5 | makki | pending |
| 112 | Al-Ikhlaas | الإخلاص | Al-Ikhlas | 4 | makki | available |
| 113 | Al-Falaq | الفلق | Al-Falaq | 5 | makki | pending |
| 114 | An-Naas | الناس | An-Nas | 6 | makki | pending |
