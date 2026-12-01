import '../models/surah.dart';

// PHASE 4 SAMPLE DATA — FOR UI DEVELOPMENT ONLY.
//
// Surah numbers, names, revelation type and ayah counts are standard facts
// (Hafs numbering). Every overview, command, prohibition and source below is
// clearly labelled PLACEHOLDER text: it is NOT religious content, is not
// derived from any Tafsir, and must never ship (CLAUDE.md §1). Varied lengths
// exercise long sections, short sections and empty sections.

const _sentence = LocalizedText(
  so: 'KU-MEEL-GAAR: qoraal tusaale ah oo naqshadda lagu tijaabinayo oo keliya; ma aha cashar diini ah.',
  ar: 'نص مؤقت لاختبار التصميم فقط، وليس تعليمًا دينيًا.',
  en: 'PLACEHOLDER sample text for layout testing only; not a religious teaching.',
);

const _sourceA = LocalizedText(
  so: 'Tixraac tusaale A (ku-meel-gaar)',
  ar: 'مصدر تجريبي أ (مؤقت)',
  en: 'Sample source A (placeholder)',
);

const _sourceB = LocalizedText(
  so: 'Tixraac tusaale B, mug 1, bog 1 (ku-meel-gaar)',
  ar: 'مصدر تجريبي ب، المجلد 1، الصفحة 1 (مؤقت)',
  en: 'Sample source B, vol. 1, p. 1 (placeholder)',
);

/// [paragraphs] paragraphs of [sentences] placeholder sentences each.
LocalizedText _overview(int paragraphs, int sentences) {
  String build(String s) => List.generate(
    paragraphs,
    (_) => List.filled(sentences, s).join(' '),
  ).join('\n\n');
  return LocalizedText(
    so: build(_sentence.so),
    ar: build(_sentence.ar),
    en: build(_sentence.en),
  );
}

Teaching _item(
  int surah,
  String section,
  int index,
  TeachingType type,
  List<VerseRef> verses, {
  int sentences = 1,
}) {
  final isCommand = section == 'c';
  String label(String command, String prohibition) =>
      isCommand ? command : prohibition;
  String body(String prefix, String sentence) =>
      '$prefix $index — ${List.filled(sentences, sentence).join(' ')}';
  return Teaching(
    id: 's${surah.toString().padLeft(3, '0')}-$section${index.toString().padLeft(2, '0')}',
    type: type,
    verses: verses,
    sources: type == TeachingType.derived
        ? const [_sourceA, _sourceB]
        : const [_sourceA],
    text: LocalizedText(
      so: body(label('Amar tusaale', 'Reebitaan tusaale'), _sentence.so),
      ar: body(label('أمر تجريبي', 'نهي تجريبي'), _sentence.ar),
      en: body(label('Sample command', 'Sample prohibition'), _sentence.en),
    ),
  );
}

const _e = TeachingType.explicit;
const _d = TeachingType.derived;

final List<SurahDetail> sampleSurahs = [
  // Medium: 3 commands, 1 prohibition.
  SurahDetail(
    isSample: true,
    summary: const SurahSummary(
      number: 1,
      names: LocalizedText(so: 'Al-Faatixa', ar: 'الفاتحة', en: 'Al-Fatihah'),
      revelation: RevelationType.makki,
      ayahCount: 7,
    ),
    overview: _overview(1, 3),
    overviewSources: const [_sourceA],
    commands: [
      _item(1, 'c', 1, _e, const [VerseRef(2)]),
      _item(1, 'c', 2, _e, const [VerseRef(5)], sentences: 2),
      _item(1, 'c', 3, _d, const [VerseRef(6, 7)]),
    ],
    prohibitions: [
      _item(1, 'p', 1, _d, const [VerseRef(7)]),
    ],
  ),
  // Long: 3 overview paragraphs, 10 commands, 10 prohibitions.
  SurahDetail(
    isSample: true,
    summary: const SurahSummary(
      number: 2,
      names: LocalizedText(so: 'Al-Baqara', ar: 'البقرة', en: 'Al-Baqarah'),
      revelation: RevelationType.madani,
      ayahCount: 286,
    ),
    overview: _overview(3, 4),
    overviewSources: const [_sourceA, _sourceB],
    commands: [
      for (var i = 1; i <= 10; i++)
        _item(2, 'c', i, i.isEven ? _d : _e, [
          VerseRef(i * 20),
          if (i % 3 == 0) VerseRef(i * 20 + 1, i * 20 + 4),
        ], sentences: i % 4 + 1),
    ],
    prohibitions: [
      for (var i = 1; i <= 10; i++)
        _item(2, 'p', i, i.isOdd ? _d : _e, [
          VerseRef(i * 25, i * 25 + 2),
        ], sentences: (i + 1) % 3 + 1),
    ],
  ),
  // Short: 2 commands, no prohibitions (empty-section state).
  SurahDetail(
    isSample: true,
    summary: const SurahSummary(
      number: 103,
      names: LocalizedText(so: 'Al-Casr', ar: 'العصر', en: 'Al-Asr'),
      revelation: RevelationType.makki,
      ayahCount: 3,
    ),
    overview: _overview(1, 1),
    overviewSources: const [_sourceA],
    commands: [
      _item(103, 'c', 1, _e, const [VerseRef(3)]),
      _item(103, 'c', 2, _e, const [VerseRef(3)]),
    ],
    prohibitions: const [],
  ),
  // Very short: no commands (empty-section state), 1 prohibition.
  SurahDetail(
    isSample: true,
    summary: const SurahSummary(
      number: 112,
      names: LocalizedText(so: 'Al-Ikhlaas', ar: 'الإخلاص', en: 'Al-Ikhlas'),
      revelation: RevelationType.makki,
      ayahCount: 4,
    ),
    overview: _overview(1, 2),
    overviewSources: const [_sourceA],
    commands: const [],
    prohibitions: [
      _item(112, 'p', 1, _d, const [VerseRef(4)]),
    ],
  ),
];
