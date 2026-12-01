import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/utils/text_normalizer.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/sample/sample_surahs.dart';

void main() {
  group('sample data integrity', () {
    test('exactly the four agreed sample Surahs, in order', () {
      expect(
        [for (final s in sampleSurahs) s.summary.number],
        [1, 2, 103, 112],
      );
    });

    test('all content is marked as sample placeholder text', () {
      for (final s in sampleSurahs) {
        expect(s.isSample, isTrue);
        final texts = [
          ...s.overview.all,
          for (final t in [...s.commands, ...s.prohibitions]) ...t.text.all,
        ];
        for (final text in texts) {
          expect(
            text.contains('PLACEHOLDER') ||
                text.contains('KU-MEEL-GAAR') ||
                text.contains('نص مؤقت'),
            isTrue,
            reason: 'unlabelled sample text in Surah ${s.summary.number}',
          );
        }
      }
    });

    test('at most 10 items per section; verse refs within ayah count', () {
      for (final s in sampleSurahs) {
        expect(s.commands.length, lessThanOrEqualTo(10));
        expect(s.prohibitions.length, lessThanOrEqualTo(10));
        for (final t in [...s.commands, ...s.prohibitions]) {
          expect(t.verses, isNotEmpty);
          for (final v in t.verses) {
            expect(v.from, greaterThanOrEqualTo(1));
            expect(v.to, greaterThanOrEqualTo(v.from));
            expect(v.to, lessThanOrEqualTo(s.summary.ayahCount), reason: t.id);
          }
        }
      }
    });

    test('item IDs are unique', () {
      final ids = [
        for (final s in sampleSurahs)
          for (final t in [...s.commands, ...s.prohibitions]) t.id,
      ];
      expect(ids.toSet().length, ids.length);
    });
  });

  group('search', () {
    final list = [for (final s in sampleSurahs) s.summary];

    test('normaliser folds Arabic variants, digits, case, punctuation', () {
      expect(normalizeForSearch('Al-Faatixa'), 'alfaatixa');
      expect(normalizeForSearch('الفَاتِحَة'), normalizeForSearch('الفاتحه'));
      expect(normalizeForSearch('الإخلاص'), normalizeForSearch('الاخلاص'));
      expect(normalizeForSearch('١١٢'), '112');
    });

    test('finds by number, English, Somali and Arabic name', () {
      List<int> numbers(String q) => [
        for (final s in searchSurahs(list, q)) s.number,
      ];
      expect(numbers('2'), [2]);
      expect(numbers('ikhlas'), [112]);
      expect(numbers('Ikhlaas'), [112]);
      expect(numbers('البقرة'), [2]);
      expect(numbers(''), isEmpty);
      expect(numbers('   '), isEmpty);
      expect(numbers('zzz'), isEmpty);
    });

    test('repository returns null for unavailable Surahs', () async {
      expect(await const SampleSurahRepository().surah(50), isNull);
      expect(
        (await const SampleSurahRepository().surah(103))!.summary.ayahCount,
        3,
      );
    });
  });

  test('kAppVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $kAppVersion+$kAppBuildNumber'));
  });
}
