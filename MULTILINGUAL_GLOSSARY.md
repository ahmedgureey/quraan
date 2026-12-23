# MULTILINGUAL_GLOSSARY — Arabic · Somali · English (Phase 12)

Status: **PROPOSED. Not approved** by a scholar or by a native Somali, Arabic or English language reviewer. It extends ISLAMIC_TERMINOLOGY_GLOSSARY.md (terms 1–22). If the two disagree, this file is the current proposal, and the older file keeps its history.

It records the forms the 114 drafts actually use after the Phase 12 review (counted on 2026-12-18), so translators and reviewers keep one form per concept. The machine-checkable part is `content/translation/glossary.json`. `dart run scripts/translation_review.dart --check` reports every "avoid" form as a `TERMINOLOGY` warning.

**How to use it:**
- Translate from the **Arabic** (the canonical text), never from Somali into English or the reverse.
- Choose the term by the Arabic word actually used. Example: نبي → *Nabi / Prophet*; رسول → *Rasuul / Messenger*.
- A missing term is proposed here first. Do not coin a new one inside content.

## 1. Conventions

| Topic | Rule |
|-------|------|
| Somali orthography | Official Latin script: `c` = ع, `x` = ح, `q` = ق, `dh` = ذ/ض/ظ (as commonly written), long vowels doubled, hamza as `'` (Qur'aan, mu'min, malaa'ig) |
| Somali article | Use the definite form in running text (salaadda, sakada, Jannada); the dictionary form appears only in this table's "base" column where useful |
| English | Plain English first. Add the transliterated term in parentheses where it helps recognition, at most once per item: "mindfulness of Allah (taqwa)" |
| Arabic | Modern Standard Arabic. Content is fully vocalised since 2026-12-23, at the owner's request (ARABIC_LINGUISTIC_VERIFICATION_REPORT.md). `POSSIBLE_VERSE_TEXT` warns on it as expected |
| Honorific ﷺ | After "the Messenger / the Prophet / Muhammad" in all three languages. The same character is used everywhere; it is the only Arabic-script character allowed in Somali and English text |
| Allah | Somali **Alle**, English **Allah**, never "God" for الله. Lower-case "god(s)" only for false gods or the general idea of a deity (إله) |
| Names of prophets | Somali as in the drafts: Aadam, Nuux, Ibraahiim, Muuse, Ciise, Yuusuf, Maryam, Zakariyaa. English: Adam, Noah, Abraham, Moses, Jesus, Joseph, Mary, Zechariah, Jacob, Lot, Jonah, David, Solomon, Job, Aaron (applied in Phase 12 across all 114 files). Hud, Salih, Shu'ayb, Ilyas, Idris, Yahya and Qarun stay transliterated (no single established English form; reviewer may revisit). A Surah's own English name (Yunus, Yusuf, Ibrahim, Maryam, Nuh) is not changed |
| Capitalisation (Phase 13) | English: Allah and He/Him/His for Allah; "the Prophet ﷺ" / "the Messenger ﷺ" for Muhammad ﷺ, generic "a prophet", "messengers" in lower case; the Hereafter, the Day of Resurrection, Paradise, Hell, the Fire, Quran, Surah, Sunnah. Somali: Alle, Nebiga ﷺ / Rasuulka ﷺ, Jannada; "muslimiinta" in lower case in running text (G09) |
| Scholar names (Phase 13) | Mid-sentence: al-Sa'di, al-Muyassar, Ibn Kathir, al-Mukhtasar (Somali: al-Sacdi …). At the start of a sentence: **Al-**Sa'di / **Al-**Sacdi. An attribution keeps its verb ("Al-Sa'di says …" / "Al-Sacdi wuxuu leeyahay …") rather than a bare colon where that reads better |
| Verse references in Arabic text (Phase 13) | Digits 0–9, as in the app's reference labels; not ١٥١ (TEXT_TYPOGRAPHY warning). Write a range in words, «في الآيات من 22 إلى 39», not «22–39»: in RTL the dash range breaks badly at line ends (found in the Phase 13 app test) |
| Arabic punctuation (Phase 13) | ، ؛ ؟ in Arabic; never , ; ? (TEXT_TYPOGRAPHY warning) |
| Arabic diacritics (Phase 13; replaced on 2026-12-23 by full vocalisation) | Only where a word would otherwise be misread: passive (أُمِر، نُهِي، يُشرع، أُعطي)، a distinguishing shadda (مطهّرة، يصلّون)، a needed ending. No decorative tanween or shadda. Highest share in any field after Phase 13: 13% |

## 2. Belief

| # | Arabic | Somali | English | Rule / note |
|--:|--------|--------|---------|-------------|
| G01 | الله | Alle | Allah | Not *Ilaahay* or *Eebbe* in content (they are correct Somali, but mixing forms looks careless). The name "Allah" itself, when content lists the divine names, stays "Allah" |
| G02 | الرب / ربّ | Rabbi, Rabbiga | Lord | |
| G03 | إله | ilaah | god / deity | "no god but Allah" |
| G04 | التوحيد | tawxiidka (kelinimaynta Alle) | the oneness of Allah; tawheed | English text uses "oneness of Allah"; "tawheed" optional in parentheses |
| G05 | الشرك | shirki (Alle la wadaajin) | associating partners with Allah (shirk) | Avoid "polytheism" alone for the concept |
| G06 | المشركون | mushrikiinta | the polytheists / those who associate partners with Allah | Both English forms occur; the reviewer decides whether to unify (open question TQ-02) |
| G07 | الكفر / الكافرون | gaalnimo / gaalada | disbelief / the disbelievers | Not "unbelievers", "infidels", "kafirs" |
| G08 | الإيمان / المؤمنون | iimaan / mu'miniinta | faith / the believers | "faith" for إيمان (noun); "believe" for the verb; "belief" for عقيدة/اعتقاد |
| G09 | الإسلام / المسلمون | Islaamka / muslimiinta | Islam / Muslims | |
| G10 | النفاق / المنافقون | nifaaq / munaafiqiinta | hypocrisy / the hypocrites | Keep the sources' distinction between hypocrisy in belief and in conduct |
| G11 | الغيب | waxa maqan (al-ghayb) | the unseen | |
| G12 | الملائكة | malaa'igta | the angels | |
| G13 | الجن | jinniga | the jinn | |
| G14 | الشيطان / إبليس | Shaydaanka / Ibliis | Satan / Iblis | الشياطين → shayaadiinta / the devils |
| G15 | الوحي | waxyiga | revelation | |
| G16 | القرآن | Qur'aanka | the Quran | |
| G17 | سورة / آية | suurad / aayad | Surah / verse | UI uses "Āyah" in labels (LOCALIZATION_REPORT §4); content uses "verse" |
| G18 | الرسول / الرسل | Rasuulka ﷺ / rasuullada | the Messenger ﷺ / the messengers | By the Arabic word used |
| G19 | النبي / الأنبياء | Nabiga ﷺ / nabiyada | the Prophet ﷺ / the prophets | Somali spelling *Nabi*, not *Nebi* (owner, 2026-12-23) |
| G20 | أهل الكتاب | Ahlul-Kitaabka | the People of the Book | Not *Ehlu-Kitaab* / *Ehlul-* |
| G21 | القدر | qadarka | divine decree | |
| G22 | الصمد | As-Samad | as-Samad | Gloss as agreed by the four sources (ISLAMIC_TERMINOLOGY_GLOSSARY #19) |

## 3. Hereafter and accountability

| # | Arabic | Somali | English | Rule / note |
|--:|--------|--------|---------|-------------|
| G30 | الآخرة / الدنيا | aakhirada / adduunyada | the Hereafter / this world | |
| G31 | يوم القيامة | Maalinta Qiyaamaha | the Day of Resurrection | |
| G32 | يوم الدين | Maalinta Abaal-marinta | the Day of Judgement | British spelling "Judgement" throughout |
| G33 | اليوم الآخر | Maalinta Aakhiro | the Last Day | |
| G34 | الحساب | xisaabta | the Reckoning; accountability | |
| G35 | البعث | soo-bixinta (sarakicidda) | resurrection | |
| G36 | الجنة / الجنات | Jannada / jannooyinka | Paradise / gardens (of Paradise) | Not "Jannah", not "heaven" (السماء = the sky/heaven) |
| G37 | النار | Naarta | the Fire | |
| G38 | جهنم | Jahannamo | Hell | By the Arabic word used |
| G39 | العذاب | cadaabka | punishment / torment | العذاب الأليم → cadaab xanuun badan / a painful punishment |
| G40 | الجزاء / الثواب | abaalka / ajarka | recompense / reward | |

## 4. Worship and conduct

| # | Arabic | Somali | English | Rule / note |
|--:|--------|--------|---------|-------------|
| G50 | العبادة | cibaadada | worship | Broader than ritual |
| G51 | الصلاة / إقامة الصلاة | salaadda / oogidda salaadda | prayer / establishing the prayer | Not "salat"; never "du'a" for salah |
| G52 | الزكاة | sakada | zakah | Spelling "zakah", not "zakat" |
| G53 | الصدقة | sadaqada | charity | Voluntary unless the Arabic says otherwise |
| G54 | الإنفاق في سبيل الله | ku bixinta jidka Alle | spending in Allah's cause | |
| G55 | الصيام | soonka | fasting | |
| G56 | الحج / العمرة | xajka / cumrada | Hajj / Umrah | |
| G57 | الدعاء | ducada, baryada | supplication | |
| G58 | الذكر | xusidda Alle | remembrance of Allah | |
| G59 | التسبيح | tasbiixa (Alle ka nasahnaysiin) | glorifying Allah | |
| G60 | الحمد | ammaanta (xamdinta) | praise | |
| G61 | الشكر | shukri, mahadnaq | gratitude | |
| G62 | التقوى / اتقوا الله | taqwo / Alle ka cabsada | mindfulness of Allah (taqwa) / be mindful of Allah | خشية / خوف → "fear"; التقوى → "mindfulness". "God-fearing" is acceptable only where the Arabic speaks of fear |
| G63 | الصبر | samirka | patience, steadfastness | |
| G64 | التوكل | tawakkul (isku-halleynta Alle) | reliance on Allah | |
| G65 | الإخلاص | ikhlaas (daacadnimo) | sincerity | |
| G66 | التوبة | toobadda | repentance | |
| G67 | الاستغفار / المغفرة | dambi-dhaaf weydiisiga / dambi-dhaafka | seeking forgiveness / forgiveness | Somali spelling *dambi*, not *denbi* |
| G68 | العدل / القسط | caddaaladda | justice / equity | |
| G69 | الظلم | dulmiga | wrongdoing, injustice | |
| G70 | الأمر بالمعروف والنهي عن المنكر | faridda wanaagga iyo reebidda xumaanta | enjoining what is right and forbidding what is wrong | |
| G71 | الجهاد / القتال | jihaad / dagaal | striving (jihad) / fighting | Translate the word the Arabic uses; never widen "fighting" into "jihad" or the reverse. Context-sensitive (CONTENT_GUIDELINES §9) |
| G72 | الربا | ribada | riba (usury) | |
| G73 | الحلال / الحرام | xalaal / xaaraan | lawful / forbidden (halal / haram) | |
| G74 | الطلاق / العدة | furriinka / ciddada | divorce / the waiting period ('iddah) | |
| G75 | الظهار | dhihaarka | zihar | |
| G76 | بر الوالدين | baarriga waalidka | kindness to parents | |

## 5. Ruling and intensity words (must match across languages)

The strength of an instruction must not change in translation (Phase 12 brief §7). Translate the **Arabic** modal, not the other language's.

| Arabic | Somali | English | Never render as |
|--------|--------|---------|-----------------|
| فرض / أوجب / واجب | waa waajib, waxaa lagu waajibiyey | is obligatory, must | "should", "is encouraged" |
| أمر / أُمر | wuu faray, wuu amray | commanded | "advised", "told" |
| ينبغي / يُستحب / مستحب / ندب | waa la jecel yahay, waa wanaag | is recommended, should | "must", "is obligatory" |
| رخّص / أباح / مباح | waa loo fasaxay, waa bannaan | is permitted | "is recommended" |
| حرّم / محرّم | wuu xarrimay, waa xaaraan | forbade, is forbidden (unlawful) | "discouraged", "warned against" |
| نهى / نُهي | wuu reebay, waa laga reebay | prohibited (Phase 13: used for نهى throughout; "forbade/forbidden" is kept for حرّم) | "disliked", "told not to" |
| كُره / مكروه | waa la nacay (makruuh) | is disliked | "forbidden" |
| حذّر / توعّد | ka digay / ku goodiyey | warned against / threatened with | "forbade" (unless the Arabic also forbids) |
| إن / إذا (condition) | haddii / marka | if / when | dropping the condition |
| إلا / إلا أن (exception) | marka laga reebo / mooyee | except / unless | dropping the exception |
| قيل / قال بعضهم | waxaa la yiri / qaar ayaa yiri | it is said / some said | stating it as the only view |
| اختلف المفسرون | tafsiirradu waa ku kala duwan yihiin | the Tafsir works differ | "scholars agree" |

## 6. Open terminology questions (for the reviewers)

| ID | Question |
|----|----------|
| TQ-01 | Somali for Allah in content: keep **Alle** throughout, or allow *Ilaahay* in places for style? |
| TQ-02 | المشركون in English: "the polytheists" (shorter, common) or "those who associate partners with Allah" everywhere? |
| TQ-03 | التقوى in English: "mindfulness of Allah" (current proposal) vs "God-consciousness" vs "piety". |
| TQ-04 | Somali for "verse": content uses *aayad*; check that ordinary readers understand it without the Arabic. |
| TQ-05 | Should Somali content add the Arabic loanword in parentheses (e.g. "kelinimaynta Alle (tawxiid)") or prefer pure Somali? The drafts mix both. |
| TQ-07 | أولياء (allies/patrons) in Somali: Phase 13 replaced *awliyo* (which most readers take to mean "saints") by *xulafo / saaxiibo* (allies) or *ilaaliyeyaal* (patrons) by context. A native reviewer should confirm (003-p01, 005-p04, 007-p01). |
| TQ-08 | إله الناس in Surah 114: English "God of mankind" (capital G for the true deity) or "the deity of mankind"? Kept as "God" in Phase 13. |
| TQ-06 | Transliteration with diacritic marks (Āyah) in UI labels vs plain (ayah) in content. |
