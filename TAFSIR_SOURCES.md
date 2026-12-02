# TAFSIR_SOURCES — Hanuunka Quraanka

Status: **Phase 8 draft.** The four works below are the approved source list set by the owner. **No exact edition has been selected yet** (blocker B-03). Every edition detail marked *candidate — to be confirmed* is a lead for the owner and the reviewers to check against a physical or authentic digital copy. It is **not** recorded in `metadata.json` until confirmed.

---

## 1. Approved sources

| ID (`sourceId`) | Work | Author / publisher | Character | Typical use |
|-----------------|------|-------------------|-----------|-------------|
| `saadi` | *Taysīr al-Karīm al-Raḥmān fī Tafsīr Kalām al-Mannān* (تيسير الكريم الرحمن في تفسير كلام المنان) | ʿAbd al-Raḥmān ibn Nāṣir al-Saʿdī (d. 1376 AH / 1956 CE) | Concise and thematic; draws out lessons and guidance | Main source for **derived guidance and warnings**, and for overviews |
| `ibn-kathir` | *Tafsīr al-Qurʾān al-ʿAẓīm* (تفسير القرآن العظيم) | Ismāʿīl ibn ʿUmar ibn Kathīr (d. 774 AH / 1373 CE) | Detailed; explains by Quran, hadith and early reports, with chains | **Cross-check** of meaning, context and early-scholar positions; disputed and legal items |
| `muyassar` | *Al-Tafsīr al-Muyassar* (التفسير الميسر) | Prepared by a committee of scholars; published by the King Fahd Glorious Quran Printing Complex, Madinah | Very short, verse-by-verse plain meaning | Confirming the **plain meaning** of the cited verses; explicit vs derived decisions |
| `mukhtasar` | *Al-Mukhtaṣar fī Tafsīr al-Qurʾān al-Karīm* (المختصر في تفسير القرآن الكريم) | Prepared by the Tafsir Center for Quranic Studies (مركز تفسير للدراسات القرآنية), Riyadh | Short, with listed lessons (فوائد) per page | Confirming meaning; secondary support for lessons |

The author and publisher details above are general bibliographic facts that the reviewers must confirm against the edition they use. They are not religious content and appear in `metadata.json` only through the `title`/`author` fields already there.

## 2. How the sources are used

1. **Plain meaning first.** Read the cited verses in `muyassar` and/or `mukhtasar` to decide whether a point is *explicit* (in the wording) or *derived* (CONTENT_GUIDELINES.md §5).
2. **Lessons from `saadi`.** Derived guidance and warnings are normally drawn from al-Saʿdī's explanation, which states lessons directly.
3. **Cross-check with `ibn-kathir`.** Use it for context, early-scholar positions, and any item flagged `disputed`, `legal_ruling` or `context_sensitive`.
4. **Two sources for flagged items.** `disputed` and `legal_ruling` items need references from at least two different sources (validator: `CROSS_CHECK_REQUIRED`).
5. **If the sources differ,** do not choose between them in the app. Either state only what they agree on, or leave the item out and record the reason in the review history.
6. **No other works** may be cited without owner approval, a new entry in this file, a new source ID in the validator, and a schema review.

## 3. Edition requirements

For each source, the owner (with the scholar) must select **one primary edition** and record:

| Field | Required | Notes |
|-------|----------|-------|
| Title as printed | yes | Arabic title page |
| Editor / verifier (muḥaqqiq) | if any | |
| Publisher, city | yes | |
| Edition number and year | yes | Hijri and/or Gregorian as printed |
| Number of volumes | yes | Needed to make `volume` numbers meaningful |
| ISBN | if printed | |
| Digital reference | optional | Title, URL or stable identifier of an authentic digital copy of **the same edition**, and access date. Never a guessed link. |
| Confirmed by / date | yes | Pseudonymous reviewer ID (R-NN) and the date they checked a copy |

The confirmed text is entered in `metadata.json` → `sources[].edition` (one line, for example "Publisher, city, edition, year, N vols"). Until then `edition` stays `null`, and the production validator fails with `SOURCE_EDITION`, which is intended.

A reference that used a different edition sets its own `edition` field. A reference made from a digital copy fills `digitalReference`.

## 4. Edition candidates — *to be confirmed*

These are commonly cited printings, listed only as leads. **None is confirmed. Do not copy them into metadata.json.** The owner or reviewer must check the actual book, and the volume/page system of the chosen edition must be the one used for every `location`.

| Source | Candidate (unconfirmed) | To check |
|--------|------------------------|----------|
| `saadi` | A single-volume printing from Muʾassasat al-Risālah (Beirut), edited by ʿAbd al-Raḥmān ibn Muʿallā al-Luwayḥiq | Edition number, year, pagination |
| `ibn-kathir` | Dār Ṭaybah (Riyadh) printing, edited by Sāmī ibn Muḥammad al-Salāmah, multi-volume | Edition number, year, volume count |
| `muyassar` | King Fahd Glorious Quran Printing Complex (Madinah) printing | Edition/year; whether page numbers follow the Muṣḥaf pages |
| `mukhtasar` | Tafsir Center for Quranic Studies (Riyadh) printing | Edition/year; pagination (often follows Muṣḥaf pages) |

Digital copies: the publishers of `muyassar` and `mukhtasar` are known to provide official digital versions, and several Tafsir libraries host all four works. **No digital reference has been checked in this phase.** Each must be verified to match the selected printed edition before use.

## 4a. Digital copies used in the Phase 9 pilot

These are the digital texts actually read for the pilot (2026-12-02). They are **research copies**, not confirmed editions. A source checker must confirm that each matches the printed edition finally selected (§3).

| Source | Provider | Page pattern (verified on sample pages) | API used | Edition stated by provider? |
|--------|----------|----------------------------------------|----------|-----------------------------|
| `saadi` | Quran.com | `https://quran.com/S:A/tafsirs/ar-tafseer-al-saddi` | `api.quran.com/api/v4/tafsirs/91/by_chapter/S` | No |
| `ibn-kathir` | Quran.com | `https://quran.com/S:A/tafsirs/ar-tafsir-ibn-kathir` | resource 14 | No |
| `muyassar` | Quran.com | `https://quran.com/S:A/tafsirs/ar-tafsir-muyassar` | resource 16 | No |
| `mukhtasar` | QuranEnc | `https://quranenc.com/ar/browse/arabic_mokhtasar/S` (whole Surah page) | `quranenc.com/api/v1/translation/sura/arabic_mokhtasar/S` | No version exposed |

## 5. Recording a reference (summary)

```json
{
  "sourceId": "saadi",
  "surah": 103,
  "verses": {"from": 1, "to": 3},
  "location": {"volume": null, "page": null, "section": null},
  "edition": null,
  "digitalReference": null,
  "status": "draft"
}
```

- `verses` = the verses whose explanation in that work supports the item.
- `location.volume/page` only from the chosen edition, filled in by the person who looked.
- `section` may hold the heading or verse group as printed, when pages are not practical (for example in a digital copy).
- From a digital copy: leave `location` empty and fill `digitalReference` as `<work> (Arabic), <provider>: <URL> (verse S:A; accessed YYYY-MM-DD)`, as in the pilot files.
- `status` follows the reference's own review: the source checker sets `under_review` once checked against the book. It becomes `verified` only as part of the scholar's approval.

## 6. Copyright and quotation

- The app stores **summaries in our own words**, never quotations from the Tafsir works.
- Printed editions and modern translations may be under copyright even when the original work is not. Do not copy an edition's text, footnotes or a publisher's translation into the app.
- If the owner later wants to quote or bundle any Tafsir text, that needs a separate licence review. It is out of scope.

## 7. Open items

| ID | Item | Owner |
|----|------|-------|
| B-03 | Select and confirm the primary edition of each of the four works (§3) | Owner + scholar |
| TS-1 | Decide whether reviewers may work from a digital copy, and which ones are acceptable | Owner + scholar |
| TS-2 | Decide whether published Somali and English translations of `mukhtasar`/`muyassar`, if any, may be consulted as aids (never cited as the source, never copied) | Owner + scholar |
| TS-3 | Confirm the honorific conventions and the glossary before the pilot | Owner + scholar + language reviewers |
