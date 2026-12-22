import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/utils/text_normalizer.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';

/// Phase 15: Surah search over the real bundled index (offline, in memory).
void main() {
  final index = SurahIndex.fromJson(
    jsonDecode(File('assets/data/surah_index.json').readAsStringSync()),
    'surah_index.json',
  );
  final search = SurahSearchIndex(index.surahs);
  List<int> numbers(String q) => [for (final s in search.search(q)) s.number];
  int? first(String q) => numbers(q).firstOrNull;

  test('number: exact, Arabic-Indic digits, spaces; out of range is empty', () {
    expect(numbers('2'), [2]);
    expect(numbers('  114 '), [114]);
    expect(numbers('١١٢'), [112]);
    expect(numbers('0'), isEmpty);
    expect(numbers('115'), isEmpty);
  });

  test('Somali names, full and partial, any case', () {
    expect(first('Al-Faatixah'), 1);
    expect(first('faatixa'), 1);
    expect(first('BAQAR'), 2);
    expect(first('Aali-Cimraan'), 3);
    expect(first('cimraan'), 3);
  });

  test('English names, full and partial, extra spaces and case', () {
    expect(first('Al-Fatihah'), 1);
    expect(first('  al   fatihah '), 1);
    expect(first("Ali 'Imran"), 3);
    expect(first('imran'), 3);
    expect(first('nisa'), 4);
    expect(first('ikhlas'), 112);
  });

  test('Somali and English spellings meet (loose Latin key)', () {
    expect(first('fatixa'), 1); // Somali x for English h
    expect(first('imraan'), 3); // doubled vowel
    expect(first('Maaidah'), 5);
  });

  test('Arabic names with and without diacritics and letter variants', () {
    expect(first('البقرة'), 2);
    expect(first('البَقَرَة'), 2); // tashkeel ignored
    expect(first('بقره'), 2); // without the article, ة typed as ه
    expect(first('الاخلاص'), 112); // إ typed as ا
    expect(first('النسا'), 4); // final hamza omitted
    expect(first('ـالفاتحـة'), 1); // tatweel ignored
  });

  test('names that start with the query rank before other matches', () {
    // "nas" starts An-Nasr (110) and An-Nas (114) after the article.
    expect(numbers('nas').take(2), [110, 114]);
    // A prefix match comes before a mid-word match.
    expect(first('an'), isNot(isNull));
    expect(numbers('baqarah').first, 2);
  });

  test('no match and empty query return nothing', () {
    expect(numbers('qqqzz'), isEmpty);
    expect(numbers(''), isEmpty);
    expect(numbers('  - '), isEmpty);
  });

  test('every Surah is found by its number and by each of its names', () {
    expect(index.surahs, hasLength(114));
    for (final s in index.surahs) {
      expect(numbers('${s.number}'), [s.number], reason: s.id);
      for (final name in s.names.present) {
        expect(numbers(name), contains(s.number), reason: '${s.id} $name');
      }
    }
  });

  test('normaliser folds apostrophe marks, accents and hamza forms', () {
    expect(normalizeForSearch('Al-Aʿrāf'), normalizeForSearch("Al-A'raf"));
    expect(normalizeForSearch('Al-Ma’idah'), 'almaidah');
    expect(normalizeForSearch('سبأ'), normalizeForSearch('سبا'));
    expect(normalizeForSearch('المؤمنون'), normalizeForSearch('المومنون'));
    expect(looseLatinKey(normalizeForSearch('Aali-Cimraan')), 'alimran');
  });

  test('a leading "Surah" word is ignored in en, so and ar (BUG-01)', () {
    expect(numbers('Surah Yasin'), contains(36));
    expect(numbers('surat al-baqarah').first, 2);
    expect(numbers('Suuradda Yaasiin'), contains(36));
    expect(numbers('سورة البقرة').first, 2);
    expect(numbers('سُورَةُ يس'), contains(36));
    expect(numbers('Surah 36'), [36]);
    // The word alone is still searched as typed; nothing contains it.
    expect(numbers('Surah'), isEmpty);
  });

  test('only digits are a Surah number (BUG-02)', () {
    expect(numbers('2.5'), isEmpty);
    expect(numbers('-1'), isEmpty);
    expect(numbers(' 036 '), [36]);
    expect(numbers('٣٦'), [36]);
    expect(numbers('۳۶'), [36]);
  });
}
