import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/repositories/teaching_search_index.dart';

/// Teaching text search (pure Dart). Placeholder text only.
void main() {
  const docs = [
    TeachingDocument(
      surahNumber: 1,
      section: TeachingSection.overview,
      text: 'PLACEHOLDER overview about Gardens and rivers.',
    ),
    TeachingDocument(
      surahNumber: 1,
      section: TeachingSection.commands,
      itemId: '001-c01',
      title: 'Placeholder title Gardens',
      text: 'Placeholder text without the word.',
    ),
    TeachingDocument(
      surahNumber: 2,
      section: TeachingSection.prohibitions,
      itemId: '002-p01',
      text: 'نَصٌّ مُؤَقَّتٌ لِلِاخْتِبَارِ فقط',
    ),
  ];
  final index = TeachingSearchIndex(docs);

  List<String?> ids(String q) => [
    for (final h in index.search(q)) h.document.itemId ?? 'overview',
  ];

  String matched(TeachingHit h) =>
      (h.inTitle ? h.document.title! : h.document.text).substring(
        h.start,
        h.end,
      );

  test('queries shorter than 3 letters search nothing', () {
    expect(index.search('ga'), isEmpty);
    expect(index.search('  '), isEmpty);
    expect(index.search('g-a'), isEmpty);
  });

  test('finds overview and teachings, in reading order, once each', () {
    expect(ids('gardens'), ['overview', '001-c01']);
    expect(ids('placeholder'), ['overview', '001-c01']);
    expect(ids('nothing like this'), isEmpty);
  });

  test('a title match wins over a text match', () {
    final hit = index.search('placeholder')[1];
    expect(hit.inTitle, isTrue);
    expect(matched(hit), 'Placeholder');
  });

  test('case, spaces and punctuation are ignored; the range is exact', () {
    final hit = index.search('GARDENS AND').single;
    expect(hit.document.section, TeachingSection.overview);
    expect(matched(hit), 'Gardens and');
    expect(matched(index.search('rivers').single), 'rivers');
  });

  test('Arabic: diacritics and letter forms are ignored', () {
    final hit = index.search('مؤقت').single;
    expect(hit.document.itemId, '002-p01');
    // The highlight covers the word with its diacritics.
    expect(matched(hit), 'مُؤَقَّتٌ');
    expect(ids('للاختبار'), ['002-p01']);
    expect(ids('مُؤَقَّتٌ'), ['002-p01']);
  });

  test('an empty index finds nothing', () {
    expect(TeachingSearchIndex(const []).search('placeholder'), isEmpty);
  });
}
