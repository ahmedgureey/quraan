import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'fixtures.dart';

/// The complete 114-Surah index (Phase 6). Expected values below come from
/// the Tanzil and Quran.com metadata (SURAH_INDEX_REPORT.md §2).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<SurahSummary> index;
  setUpAll(() async => index = (await LocalJsonService().loadIndex()).surahs);

  group('index integrity', () {
    test('exactly 114 Surahs, numbered 1–114 in canonical order', () {
      expect(index.length, 114);
      expect(index.map((s) => s.number), [for (var n = 1; n <= 114; n++) n]);
    });

    test('IDs are zero-padded numbers and unique', () {
      for (final s in index) {
        expect(s.id, SurahSummary.idFor(s.number));
      }
      expect(index.map((s) => s.id).toSet().length, 114);
    });

    test('every asset path is valid and its file exists', () {
      for (final s in index) {
        expect(s.path, 'surahs/${s.id}.json');
        expect(
          File('assets/data/${s.path}').existsSync(),
          isTrue,
          reason: s.path,
        );
      }
      final files = Directory('assets/data/surahs')
          .listSync()
          .whereType<File>();
      expect(files.length, 114, reason: 'no extra or missing Surah files');
    });

    test('all three names are present for every Surah', () {
      for (final s in index) {
        expect(s.names.isComplete, isTrue, reason: s.id);
      }
    });

    test('ayah counts sum to 6,236 (Hafs)', () {
      expect(index.fold<int>(0, (sum, s) => sum + s.ayahCount), 6236);
    });
  });

  group('verified metadata spot checks', () {
    SurahSummary s(int n) => index[n - 1];

    test('names agreed for the first and last Surahs', () {
      final expected = {
        1: ('Al-Faatixah', 'الفاتحة', 'Al-Fatihah'),
        2: ('Al-Baqarah', 'البقرة', 'Al-Baqarah'),
        3: ('Aali-Cimraan', 'آل عمران', "Ali 'Imran"),
        112: ('Al-Ikhlaas', 'الإخلاص', 'Al-Ikhlas'),
        113: ('Al-Falaq', 'الفلق', 'Al-Falaq'),
        114: ('An-Naas', 'الناس', 'An-Nas'),
      };
      expected.forEach((n, names) {
        expect(s(n).names.so, names.$1, reason: '$n so');
        expect(s(n).names.ar, names.$2, reason: '$n ar');
        expect(s(n).names.en, names.$3, reason: '$n en');
      });
    });

    test('known ayah counts and revelation types', () {
      const ayat = {
        1: 7,
        2: 286,
        3: 200,
        9: 129,
        26: 227,
        36: 83,
        108: 3,
        114: 6,
      };
      ayat.forEach((n, count) => expect(s(n).ayahCount, count, reason: '$n'));
      expect(s(1).revelation, RevelationType.makki);
      expect(s(2).revelation, RevelationType.madani);
      expect(s(110).revelation, RevelationType.madani);
      expect(
        index.where((x) => x.revelation == RevelationType.madani).length,
        28,
      );
    });
  });

  group('naming conventions', () {
    test('Somali names use plain Somali Latin letters, hyphen and hamza', () {
      final allowed = RegExp(r"^[A-Za-z][A-Za-z'\-]*$");
      for (final x in index) {
        final so = x.names.so!;
        expect(allowed.hasMatch(so), isTrue, reason: '${x.id} "$so"');
        expect(
          so.contains(RegExp('[A-Z]{2}')),
          isFalse,
          reason: '${x.id} "$so"',
        );
        expect(so.contains('aaa'), isFalse, reason: '${x.id} "$so"');
      }
    });

    test('Arabic names contain only Arabic letters and spaces', () {
      final arabic = RegExp(r'^[ء-ي ]+$');
      for (final x in index) {
        expect(arabic.hasMatch(x.names.ar!), isTrue, reason: x.id);
      }
    });

    test('English names use one transliteration system (ASCII)', () {
      final ascii = RegExp(r"^[A-Za-z' \-]+$");
      for (final x in index) {
        expect(ascii.hasMatch(x.names.en!), isTrue, reason: x.id);
      }
    });
  });

  group('individual files', () {
    test(
      'every file loads, matches its index entry and is classified',
      () async {
        final service = LocalJsonService();
        var pending = 0;
        for (final entry in index) {
          final surah = await service.loadSurah(entry);
          expect(surah.number, entry.number);
          expect(surah.names.so, entry.names.so);
          expect(surah.ayahCount, entry.ayahCount);
          expect(surah.contentStatus, entry.contentStatus);
          expect(surah.status, isNot(VerificationStatus.verified));
          if (surah.isPending) {
            pending++;
            expect(surah.overview.text.present, isEmpty);
            expect(surah.commands, isEmpty);
            expect(surah.prohibitions, isEmpty);
          }
        }
        expect(
          pending,
          12,
        ); // 114 minus 102 drafted (pilot + batches 10.1–10.10)
      },
    );

    test(
      'only the drafted Surahs have content (pilot + batches 10.1–10.2)',
      () {
        final available = [
          for (final s in index)
            if (!s.isPending) s.number,
        ];
        expect(available, [for (var n = 1; n <= 100; n++) n, 103, 112]);
      },
    );

    test('pending Surahs open even with release gating', () async {
      final strict = JsonSurahRepository(
        service: LocalJsonService(),
        allowsUnverified: false,
      );
      expect((await strict.surah(114)).isPending, isTrue);
      expect(await strict.isAvailable(114), isTrue);
      expect(await strict.isAvailable(1), isFalse); // draft text is gated
    });
  });

  group('validator rules for pending content', () {
    Map<String, Object?> pending({int number = 1}) =>
        surah(
            number: number,
            status: 'placeholder',
            commands: [],
            prohibitions: [],
          )
          ..['contentStatus'] = 'pending'
          ..['overview'] = {
            'text': {'so': null, 'ar': null, 'en': null},
            'references': <Object>[],
          };

    ValidationReport run(
      List<Map<String, Object?>> surahs, {
      bool prod = false,
    }) {
      final idx = index_(surahs);
      return ContentValidator(
        prod ? ValidationMode.production : ValidationMode.development,
      ).validate(
        ContentFiles(
          metadata: enc(metadata()),
          index: enc(idx),
          surahFiles: {
            for (final s in surahs) 'surahs/${s['id']}.json': enc(s),
          },
        ),
      );
    }

    test('a correct pending Surah passes development validation', () {
      final r = run([pending()]);
      expect(r.errors, isEmpty, reason: r.issues.join('\n'));
    });

    test('pending with content is rejected', () {
      final s = pending()
        ..['commands'] = [teaching('001-c01', 1, 'explicit_command')];
      expect(run([s]).has('PENDING_HAS_CONTENT'), isTrue);
    });

    test('pending cannot be verified', () {
      final s = pending();
      (s['verification']! as Map)['status'] = 'verified';
      expect(run([s]).has('INVALID_VERIFICATION_STATE'), isTrue);
    });

    test('index and file content status must match', () {
      final s = pending();
      final idx = index_([s]);
      ((idx['surahs']! as List).first as Map)['contentStatus'] = 'available';
      final r = ContentValidator(ValidationMode.development).validate(
        ContentFiles(
          metadata: enc(metadata()),
          index: enc(idx),
          surahFiles: {'surahs/001.json': enc(s)},
        ),
      );
      expect(r.has('CONTENT_STATUS_MISMATCH'), isTrue);
    });

    test('production rejects pending content', () {
      expect(run([pending()], prod: true).has('CONTENT_PENDING'), isTrue);
    });
  });
}

/// Index fixture that also carries `contentStatus`.
Map<String, Object?> index_(List<Map<String, Object?>> surahs) => {
  'schemaVersion': 1,
  'surahs': [
    for (final s in surahs)
      {...indexEntry(s), 'contentStatus': s['contentStatus'] ?? 'available'},
  ],
};
