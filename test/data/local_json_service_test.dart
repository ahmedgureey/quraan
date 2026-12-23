import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_language.dart';
import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';

import 'fake_bundle.dart';
import 'fixtures.dart';

LocalJsonService service(Map<String, String> files) => LocalJsonService(
  bundle: FakeBundle({
    for (final e in files.entries) 'assets/data/${e.key}': e.value,
  }),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('with in-memory files', () {
    final s1 = surah();
    final files = {
      'metadata.json': enc(metadata()),
      'surah_index.json': enc(index([s1])),
      'surahs/001.json': enc(s1),
    };

    test('loads index, metadata and a Surah', () async {
      final svc = service(files);
      final idx = await svc.loadIndex();
      expect(idx.surahs.single.number, 1);
      expect((await svc.loadMetadata()).sources.length, 4);
      final s = await svc.loadSurah(idx.surahs.single);
      expect(s.names.of(AppLanguage.ar), 'اسم 1');
    });

    test('a Surah is never listed twice, and the order is canonical (BUG-03); '
        'damaged entries are left out and reported (Phase 27)', () async {
      final s2 = surah(number: 2, ayahCount: 286);
      Future<SurahIndex> load(List<Object?> entries) => service({
        ...files,
        'surah_index.json': enc({
          ...index([s1]),
          'surahs': entries,
        }),
      }).loadIndex();
      final (e1, e2) = (indexEntry(s1), indexEntry(s2));

      var idx = await load([e1, e1]);
      expect(idx.surahs.map((s) => s.number), [1]);
      expect(idx.problems, hasLength(1));

      idx = await load([e2, e1]);
      expect(idx.surahs.map((s) => s.number), [1, 2]);
      expect(idx.problems, isEmpty);

      for (final bad in <Object?>[
        null,
        'text',
        {...e1}..remove('names'),
        {...e1, 'number': '1'},
        {...e1, 'number': 3}, // its ID and file say 1
        {...e1, 'path': 'surahs/009.json'},
        {...e1, 'status': 'approved'},
      ]) {
        idx = await load([bad, e2]);
        expect(idx.surahs.map((s) => s.number), [2], reason: '$bad');
        expect(idx.problems, hasLength(1), reason: '$bad');
        await expectLater(
          load([bad]),
          throwsA(isA<ContentException>()),
          reason: 'nothing readable at all: $bad',
        );
      }
    });

    test('missing asset → ContentNotFoundException', () async {
      final svc = service({'surah_index.json': files['surah_index.json']!});
      final idx = await svc.loadIndex();
      await expectLater(
        svc.loadSurah(idx.surahs.single),
        throwsA(isA<ContentNotFoundException>()),
      );
    });

    test('malformed JSON → ContentFormatException', () async {
      final svc = service({
        ...files,
        'surahs/001.json': '{"schemaVersion": 1,',
      });
      final idx = await svc.loadIndex();
      await expectLater(
        svc.loadSurah(idx.surahs.single),
        throwsA(
          isA<ContentFormatException>().having(
            (e) => e.message,
            'message',
            startsWith('malformed JSON'),
          ),
        ),
      );
    });

    test('unsupported schema → UnsupportedSchemaException', () async {
      final svc = service({
        ...files,
        'surahs/001.json': enc(surah(schemaVersion: 3)),
      });
      final idx = await svc.loadIndex();
      await expectLater(
        svc.loadSurah(idx.surahs.single),
        throwsA(isA<UnsupportedSchemaException>()),
      );
    });

    test(
      'invalid data type → ContentFormatException with field path',
      () async {
        final bad = surah()..['number'] = '1';
        final svc = service({...files, 'surahs/001.json': enc(bad)});
        final idx = await svc.loadIndex();
        await expectLater(
          svc.loadSurah(idx.surahs.single),
          throwsA(
            isA<ContentFormatException>().having(
              (e) => e.path,
              'path',
              'surahs/001.json.number',
            ),
          ),
        );
      },
    );

    test('file whose number differs from the index is rejected', () async {
      final svc = service({...files, 'surahs/001.json': enc(surah(number: 2))});
      final idx = await svc.loadIndex();
      await expectLater(
        svc.loadSurah(idx.surahs.single),
        throwsA(isA<ContentFormatException>()),
      );
    });
  });

  group('with the real bundled assets', () {
    test('index lists all 114 Surahs in canonical order', () async {
      final idx = await LocalJsonService().loadIndex();
      expect(idx.surahs.map((s) => s.number), [
        for (var n = 1; n <= 114; n++) n,
      ]);
      expect(idx.surahs.first.names.so, 'Al-Faatixah');
      expect(idx.surahs.first.names.ar, 'الفاتحة');
    });

    test('every indexed Surah file loads and matches its entry', () async {
      final svc = LocalJsonService();
      for (final entry in (await svc.loadIndex()).surahs) {
        final s = await svc.loadSurah(entry);
        expect(s.number, entry.number);
        expect(s.status, entry.status);
        expect(s.commands.length, lessThanOrEqualTo(10));
        expect(s.prohibitions.length, lessThanOrEqualTo(10));
      }
    });

    test('sample content is never marked verified', () async {
      final svc = LocalJsonService();
      for (final entry in (await svc.loadIndex()).surahs) {
        final s = await svc.loadSurah(entry);
        expect(s.status, isNot(VerificationStatus.verified));
        for (final t in s.teachings) {
          expect(t.status, isNot(VerificationStatus.verified));
        }
      }
    });
  });
}
