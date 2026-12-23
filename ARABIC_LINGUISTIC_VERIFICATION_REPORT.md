# Arabic Linguistic Verification Report

Date: 2026-12-23. Scope: full vocalisation (tashkeel) of the app's Arabic content, at the owner's request.

> **Not independently verified.** The vocalisation was done and re-read by AI. No qualified Arabic specialist or scholar has reviewed it, and no claim of 100% accuracy is made. All content stays `draft`, and no review or approval field was touched.

## 1. Result

| Item | Number |
|---|---|
| Arabic texts reviewed | 2,970 (1,858 in Surah files, 1,112 in education files) |
| Sentences and titles in them (split at . ؟ ! and line breaks) | 3,358 |
| Texts corrected (marks added) | 2,970 |
| Arabic words | 34,776 before, 34,776 after |
| Diacritical marks | 2,046 before, 132,254 after |
| Files changed | 114 Surah files, 114 education files, and their editing sheets and proofreading records |
| Existing marks changed | 1 (011, fourth commands entry counting from 0: يُنقص → يَنْقُصُ, because the verb takes the object شيئًا) |
| Points for a human specialist | 54 |

## 2. How it was done

1. The syntax and word form of each sentence were decided in context, sentence by sentence. No automatic vocalisation tool was used.
2. The text was split into nine parts. Each part was re-read in full by the AI that vocalised it.
3. All parts were then compared: every word vocalised in more than one way was listed, and the less common readings of most words were checked in context.
4. Automatic checks looked for wrong case after prepositions and إنّ, wrong mood after لم / لن / أن, tanwin with the article and missing marks. The hits were read; all were correct forms.
5. A second AI reading of about 170 texts from all nine parts found no error. This is a sample, not a full second review.

The decisions rest on general knowledge of Arabic grammar. No printed grammar or dictionary was consulted. The cached Tafsir texts were consulted for two doubtful places (032 and 109).

## 3. Conventions

- Book names are read as الْمُيَسَّر and الْمُخْتَصَر.
- «وتختم بـ» and «تفتتح بـ» are passive (تُخْتَمُ، تُفْتَتَحُ), following a mark already in the text of Surah 023.
- Items after a colon normally follow the case of the word they explain.
- مِنْ بَابِ أَوْلَى is written as an iḍāfa. بِعْثَة has kasra.
- The Surah names طه، يس، ص، ق stay without marks.

## 4. Grammatical issues (15)

The wording itself is doubtful. Changing words was not allowed, so these were vocalised as written.

| Place | Words | Question for the specialist |
|---|---|---|
| 006 · Surah · `prohibitions.7.explanation` | وَمَنْ يَكْسِبُهَا سَيُجْزَى | Read as relative مَن (indicative). If مَن is meant as conditional, the wording would need وَمَنْ يَكْسِبْهَا فَسَيُجْزَى, i.e. an added ف. |
| 008 · Surah · `prohibitions.3.explanation` | ائْتُمِنُوا | Spelling: the passive with hamzat wasl carrying damma is written اؤْتُمِنُوا, not ائتمنوا (cf. Q 2:283). Letters left as they are; vocalised as passive. |
| 014 · Education · `themes.2.text` | واليوم | Truncated wording: "the Day" (of Judgement) presumably. Read as a second theme, nominative, joined to دعاء; title should be completed or confirmed. |
| 018 · Surah · `commands.2.explanation` | أن غيره أسوته | Unnatural wording: the sense intended is that others follow him in this (e.g. أسوة لغيره). Vocalised as it stands. |
| 018 · Surah · `prohibitions.0.explanation` | من هو أحسن منهم عملًا | As ordered, أحسن منهم reads "better than them"; intended is من هو منهم أحسن عملًا / أيهم أحسن عملًا. |
| 039 · Surah · `overview.text` | إلى عدم القنوط والتوبة | Loose coordination: التوبة can be misread as governed by عدم ("absence of despair and of repentance"). Intended: وإلى التوبة. The ending is kasra either way. |
| 039 · Surah · `prohibitions.3.explanation` | وتوعّد قاسية قلوبهم | Wording looks as if the article was dropped (expected: وتوعّد القاسية قلوبهم). Vocalised as it stands: قَاسِيَةً قُلُوبُهُمْ (object with elided noun, قلوب as its subject). |
| 043 · Education · `lessons.1.text` | يستخف ... بقومه | istakhaffa bi- means "scorn"; the Quranic sense (43:54 fastakhaffa qawmahu, "swayed them") takes a direct object. Vocalised as written. |
| 050 · Education · `themes.1.text` | واليوم | Bare "and the Day" looks truncated (Day of Resurrection?). Vocalised as a nominative conjoined noun; wording needs review. |
| 054 · Education · `introduction.message` | وأمر الله واحدة | masculine أمر with feminine predicate واحدة; echoes Quran 54:50 (وما أمرنا إلا واحدة = كلمة واحدة) but as prose the noun is missing |
| 055 · Surah · `commands.2.explanation` | والأخرى فعل الطاعات | elliptical: جزاء is understood before فعل; vocalised in genitive (جزاءُ فعلِ); nominative فعلُ is defensible, the source has جزاء على / والأخرى على فعل |
| 063 · Surah · `prohibitions.2.explanation` | والهدى الصالح | al-Sa'di's wording is probably الهَدْي الصالح (good conduct, ي not ى); vocalised as written, الْهُدَى; confirm spelling against the source |
| 069 · Surah · `overview.text` | ثمود وعاد وفرعون والمؤتفكات | As apposition to the accusative al-umama one expects 'wa-Adan' with alif; the text has 'wa-Ad', so the list after the colon was vocalised nominative (khabar of an omitted subject) |
| 073 · Surah · `commands.2.explanation` | وأي خير يقدمونه ... يجدون | Conditional ayy normally takes jussive (yuqaddimuhu / yajidu); the text keeps the nun, so ayy was vocalised as nominative mubtada with indicative verbs |
| 086 · Surah · `prohibitions.0.explanation` | تنكتم كثير من الأمور | Feminine verb with masculine subject كثير (agreement by sense with الأمور). ينكتم would be the regular form; letters left as they are, vocalised as written. |

## 5. Morphological issues (2)

| Place | Words | Question for the specialist |
|---|---|---|
| 004 · Surah · `prohibitions.4.title` | قِرْبَانِ | Masdar of قَرِبَ: both قِرْبَان and قُرْبَان are attested. قِرْبَان chosen to keep it apart from قُرْبَان "offering"; also used in 006/surahs/prohibitions.2.title and 006/surahs/prohibitions.4.explanation. Reviewer may prefer damma throughout. |
| 011 · Surah · `commands.4.explanation` | ينقص | Original carries damma (يُنقص, Form IV). With the object شيئًا the standard Form I active is يَنْقُصُ (cf. 9:4), so it was written that way. |

## 6. Ambiguous sentences for human review (8)

In 043, 057 and 067 the disputed letters were left unmarked. In the others the reading the context favours was marked, and the alternative is recorded.

| Place | Words | Question for the specialist |
|---|---|---|
| 022 · Surah · `overview.text` | وَمَنَاسِكَهُ | Read as accusative, coordinated with الأذانَ (object of تذكر), parallel to the pairs around it; genitive after الحج (الأذان بالحج ومناسكِه) is also possible. Expert may confirm. |
| 026 · Surah · `commands.4.explanation` | يُلِينَ جَانِبَهُ | Read as Form IV with object (he softens his side), after the tafsir wording ألِنْ جانبك; Form I يَلِينَ جَانِبُهُ is also grammatical. Expert may confirm. |
| 029 · Education · `lessons.1.text` | لَا يَمْنَعْكَ | Read as prohibition (jussive) because an exhortation with fa- of reason follows; a plain negative لَا يَمْنَعُكَ is also grammatical. Expert may confirm. |
| 043 · Education · `lessons.0.text` | تفاوت الناس | Masdar + mudaf ilayh (tafawutu n-nasi, subject whose predicate is li-yakhduma) or past verb + subject (tafawata n-nasu); both parse and mean nearly the same. Waw, final ta and the sin of the next word left unmarked. |
| 057 · Education · `introduction.purpose` | وتليين قلوبهم | final nun left unmarked: تليينُ (joined to حثُّ: the purpose is also to soften their hearts) or تليينِ (joined to الإنفاقِ: urging them to soften their hearts) |
| 067 · Surah · `commands.0.title` | أحسن العمل | Either imperative (ahsin al-amala, "do deeds well") or elative phrase (ahsanu al-amali, "the best deed", echoing ayyukum ahsanu amala); seen, nun and final lam left unmarked |
| 093 · Education · `lessons.0.text` | مثله | Marked مِثْلِهِ (in apposition to / describing المحتاجين); مِثْلَهُ as a hal is also defensible. Same meaning; expert may prefer the accusative. |
| 109 · Surah · `commands.0.explanation` | تَبَرَّأَ ... مَيَّزَ ... وَفَصَلَ | Read as past tense because of the coordinated past verbs; the wording paraphrases al-Sa'di, where تبرأ can be read as an imperative (تَبَرَّأْ). Confirm against his text. Checked in the cached copy: al-Sa'di writes «أي: تبرأ مما كانوا يعبدون», which can still be read either way. Stays open. |

## 7. Religious expressions for specialist review (29)

Mostly wording close to a verse or a hadith. No wording was changed.

| Place | Words | Question for the specialist |
|---|---|---|
| 003 · Surah · `commands.3.explanation` | فَيُطَاعَ فَلَا يُعْصَى، وَيُشْكَرَ فَلَا يُكْفَرَ | Adapts the report from Ibn Mas'ud on Q 3:102 (أن يطاع فلا يعصى ...). Wording not exact; vocalised as subjunctive joined to أن يتقوا. Specialist to confirm. |
| 005 · Surah · `prohibitions.6.explanation` | إِنْ تُبْدَ لَهُمْ تَسُؤْهُمْ | Adapts Q 5:101 (إن تبد لكم تسؤكم) with changed pronouns; jussive kept as in the verse. Specialist to confirm. |
| 006 · Surah · `commands.4.explanation` | وَلَا تُكَلَّفُ نَفْسٌ إِلَّا وُسْعَهَا | Run identical to Q 2:233 (لا تكلف نفس إلا وسعها), whereas Q 6:152 reads لا نكلف نفسا; vocalised as the passive. Specialist to confirm. |
| 009 · Surah · `commands.4.explanation` | الفقراء والمساكين ... وابن السبيل | Close to the wording of 9:60 (without the lam); vocalised genitive as appositive of ثمانية أصناف. Specialist to confirm it is acceptable as paraphrase. |
| 009 · Surah · `commands.5.title` | المؤمنون بعضهم أولياء بعض | Verse-like wording (9:71, abridged). |
| 009 · Surah · `prohibitions.2.explanation` | كنا نخوض ونلعب | Apparent verse wording (9:65, without إنما). |
| 012 · Surah · `commands.0.explanation` | وذلك الدين القيم | Verse-like wording (12:40, with an added waw). |
| 015 · Surah · `overview.text` | المخلصين | Vocalised with fatha on the lam (المخلَصين, as in 15:40 in Hafs); kasra is another canonical reading with a different sense. |
| 020 · Surah · `overview.text` | بطوى | Vocalised with tanwin (طُوًى) as in Hafs 20:12; the diptote form without tanwin is another canonical reading. |
| 022 · Education · `introduction.message` | لا ينال الله لحوم ولا دماء وإنما التقوى | Close paraphrase of Quran 22:37, not the verse text; confirm it cannot be taken for a quotation. |
| 022 · Education · `revelationContext.0.text` | كان الرجل يقدم المدينة، فإن ولد له غلام ونتجت خيله | Shortened wording of an Ibn Abbas report in al-Bukhari; نُتِجَتْ vocalised as passive, as in the hadith books. Check against the source. |
| 024 · Surah · `commands.0.explanation` | هذا إفك مبين | Quranic wording (24:12) quoted inside prose without quotation marks; vocalised as in the verse. |
| 025 · Surah · `commands.0.explanation` | أتصبرون؟ | Quranic wording (25:20) inside prose without quotation marks; vocalised as in the verse. |
| 029 · Surah · `prohibitions.0.explanation` | لا طاعة لمخلوق في معصية الخالق | Well-known hadith wording, here attributed to al-Mukhtasar; specialist should confirm wording and attribution. |
| 032 · Education · `revelationContext.0.text` | علي وعقبة بن أبي معيط | The well-known report names الوليد بن عقبة بن أبي معيط; specialist should confirm the name against Ibn Kathir's text. Vocalisation of the words as written is certain. Checked in the cached copy: Ibn Kathir does write «عقبة بن أبي معيط», so the app follows its source; a scholar should judge the report itself. |
| 037 · Education · `introduction.message` | المخلصين | Read as الْمُخْلَصِينَ (passive), following the Hafs reading of the refrain in as-Saffat and the fatha already present in 037 overview; الْمُخْلِصِينَ is another canonical reading. |
| 041 · Surah · `commands.3.explanation` | لا تستوي الحسنة والسيئة | Near-verse wording (41:34) but not verbatim (verse repeats wa-la); treated as paraphrase. |
| 041 · Surah · `commands.5.explanation` | وما الله بظلام للعبيد | Near-verse wording (41:46 has rabbuka); treated as paraphrase. |
| 049 · Surah · `prohibitions.4.explanation` | فإن بعض الظن إثم | Near-verse wording (49:12, there without fa-); treated as paraphrase. |
| 058 · Surah · `prohibitions.2.explanation` | أولئك حزب الشيطان، وحزب الشيطان هم الخاسرون | near-quotation of Quran 58:19 (ألا إن حزب الشيطان هم الخاسرون) inside prose |
| 059 · Surah · `prohibitions.0.explanation` | كالذين نسوا الله ... فأنساهم أنفسهم، أولئك هم الفاسقون | near-quotation of Quran 59:19 inside prose |
| 062 · Education · `introduction.message` | ما عند الله خير من التجارة واللهو | near-quotation of Quran 62:11 (ما عند الله خير من اللهو ومن التجارة), reordered; must not be presented as verse |
| 063 · Surah · `prohibitions.1.explanation` | والله يشهد إنهم لكاذبون | near-quotation of Quran 63:1 (والله يشهد إن المنافقين لكاذبون) inside prose; إنّ is correctly broken because of the lam |
| 064 · Surah · `commands.0.explanation` | فإن تولوا فإنما على الرسول البلاغ المبين | near-quotation of Quran 64:12 (فإن توليتم فإنما على رسولنا البلاغ المبين) with changed wording |
| 064 · Surah · `commands.2.explanation` | لا إله إلا الله، وعلى الله وحده فليتوكل المؤمنون | near-quotation of Quran 64:13 with وحده inserted |
| 068 · Surah · `commands.0.explanation` | كان خلقه القرآن | Hadith of Aisha; vocalised khuluquhu (ism kana) al-Qurana (khabar), the usual narration |
| 077 · Surah · `commands.1.explanation` | المبين | Text attributed to al-Muyassar: read as الْمُبَيِّنُ (the one that makes everything clear, governed by لكل شيء), not الْمُبِينُ. Confirm against the printed Tafsir. |
| 094 · Education · `revelationContext.0.text` | أن اليسر يتبع العسر ولو دخل جحرًا | Paraphrase of a hadith the text itself says is weak; ordinary vocalisation given, specialist should confirm wording and attribution. |
| 099 · Surah · `overview.text` | لِيُرَوْا أَعْمَالَهُمْ | Echoes Quran 99:6, so vocalised passive as in the verse; the active لِيَرَوْا would also be possible in free prose. Confirm. |

## 8. Validation

| Check | Result |
|---|---|
| Comparison of all 228 JSON files with the last commit | 2,970 Arabic values differ, in marks only. The other differences are `contentVersion` +1 in the 114 Surah files, and the version and hash links of the translations. 0 other changes; same keys, same order |
| Somali and English text | unchanged |
| `validate_content.dart` | 0 errors, 1,172 warnings, PASSED (11 warnings before) |
| `check_data_integrity.dart`, `check_completeness.dart` | PASSED |
| `proofreading`, `translation_review`, `content_audit`, `content_tracker` with `--check` | all up to date |
| `verse_overlap.dart 4` | 2 findings, both the list of names in 005-p06, which was known before |
| `flutter test` | 1,341 passed (1,054 + 146 + 134 + 7) |
| `flutter analyze` | 0 issues |

**Code preservation:** no `.dart` file changed. No key, ID, route or data structure changed.

Not run: a phone, an emulator or iOS.

## 9. Things to know

- **The verse-text warning no longer helps.** `POSSIBLE_VERSE_TEXT` warns about heavily vocalised Arabic. It now appears 1,161 times instead of 0, so it can no longer point to a verse included by mistake. `verse_overlap.dart` still can, for verses quoted in the cached Tafsir.
- **Readers may take vocalised prose for verse text.** The older project rule avoided full vocalisation for this reason. The owner's request replaces it.
- **Not vocalised:** interface labels (`app_ar.arb`), because changing them changes generated Dart code; Surah names, which must match their cited source; and the titles and authors of the Tafsir works.
- Education files keep `contentVersion` 1: their builder writes it, and no review of them exists yet.
- Translation links were renewed because the Arabic letters, and so the text the translations were checked against, are the same. The translations were not re-checked.

## 10. Next step

A qualified Arabic specialist should review the text, starting with sections 4 to 7.
