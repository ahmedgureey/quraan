import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/surah_education.dart';
import 'package:hanuunkaquraanka/data/validators/content_completeness.dart';
import 'package:hanuunkaquraanka/data/validators/data_integrity.dart';

import '../../scripts/check_completeness.dart' show readCompleteness;
import '../../scripts/src/content_io.dart';

/// Phase 27: the integrity checker and the completeness checker.
void main() {
  final files = readDataFiles('assets/data');
  final schemas = readSchemas();

  Map<String, Object?> json(String path) =>
      jsonDecode(utf8.decode(files[path]!)) as Map<String, Object?>;
  List<int> bytes(Object? json) => utf8.encode(jsonEncode(json));

  /// The checks that fail when [change] is made to the bundled files.
  Set<IntegrityCheck> failing(Map<String, List<int>?> change) {
    final changed = {...files};
    change.forEach((path, content) {
      if (content == null) {
        changed.remove(path);
      } else {
        changed[path] = content;
      }
    });
    return {
      for (final i in checkDataIntegrity(changed, schemas).issues) i.check,
    };
  }

  test('the bundled data passes', () {
    final report = checkDataIntegrity(files, schemas);
    expect(report.issues, isEmpty);
    expect(report.filesRead, 230);
  });

  group('each kind of damage is found and named', () {
    test('a missing or unexpected file', () {
      for (final path in [
        'surahs/050.json',
        'education/050.json',
        'surah_index.json',
      ]) {
        expect(failing({path: null}), {IntegrityCheck.missingFiles});
      }
      expect(failing({'metadata.json': null}), {IntegrityCheck.missingFiles});
      expect(failing({'surahs/115.json': bytes({})}), {
        IntegrityCheck.missingFiles,
      });
    });

    test('malformed JSON, broken UTF-8, a field written twice', () {
      final raw = files['surahs/050.json']!;
      expect(failing({'surahs/050.json': raw.sublist(0, 900)}), {
        IntegrityCheck.malformedJson,
      });
      expect(
        failing({
          'surahs/050.json': [0xC3, 0x28, ...raw],
        }),
        {IntegrityCheck.malformedJson},
      );
      final twice = utf8
          .decode(raw)
          .replaceFirst('"number"', '"number": 50, "number"');
      expect(failing({'surahs/050.json': utf8.encode(twice)}), {
        IntegrityCheck.malformedJson,
      });
    });

    test('a duplicate Surah: also a wrong number for its file', () {
      expect(failing({'surahs/051.json': files['surahs/050.json']}), {
        IntegrityCheck.duplicateIds,
        IntegrityCheck.wrongNumbers,
      });
    });

    test('a duplicate teaching ID', () {
      final surah = json('surahs/050.json');
      final commands = surah['commands']! as List;
      (commands.last as Map)['id'] = (commands.first as Map)['id'];
      expect(failing({'surahs/050.json': bytes(surah)}), {
        IntegrityCheck.duplicateIds,
      });
    });

    test('index entries in the wrong place', () {
      final index = json('surah_index.json');
      final surahs = index['surahs']! as List;
      surahs.insert(3, surahs.removeAt(4));
      expect(failing({'surah_index.json': bytes(index)}), {
        IntegrityCheck.wrongNumbers,
      });
    });

    test('a missing field, language or reference', () {
      final surah = json('surahs/050.json')..remove('ayahCount');
      expect(failing({'surahs/050.json': bytes(surah)}), {
        IntegrityCheck.requiredFields,
      });

      final language = json('surahs/050.json');
      ((language['overview']! as Map)['text'] as Map).remove('so');
      expect(failing({'surahs/050.json': bytes(language)}), {
        IntegrityCheck.languages,
      });

      final reference = json('surahs/050.json');
      ((reference['commands']! as List).first as Map)['references'] =
          <Object?>[];
      expect(failing({'surahs/050.json': bytes(reference)}), {
        IntegrityCheck.references,
      });
    });

    test('a source that metadata.json does not describe', () {
      final metadata = json('metadata.json');
      final sources = metadata['sources']! as List;
      sources[0] = {...sources[1] as Map<String, Object?>};
      expect(
        failing({'metadata.json': bytes(metadata)}),
        contains(IntegrityCheck.references),
      );
    });
  });

  test('duplicateKeys looks at each object on its own', () {
    expect(duplicateKeys(r'{"a":{"a":1},"b":[{"a":1},{"a":2}]}'), isEmpty);
    expect(duplicateKeys(r'{"a":1,"b":"a\":","a" : 2}'), ['a']);
    expect(duplicateKeys(r'{"a":1,"\u0061":2}'), ['a']);
  });

  group('completeness', () {
    final surah = Surah.fromJson(json('surahs/002.json'), 'x');
    final education = SurahEducation.fromJson(json('education/002.json'), 'x');
    const proofread = {
      'status': {
        'so': 'corrected',
        'ar': 'ok',
        'en': 'ok',
        'crossLanguage': 'ok',
        'languageReview': 'pending',
        'meaningReview': 'pending',
      },
    };

    test('all 114 Surahs: nothing missing, nothing approved', () {
      final rows = readCompleteness('assets/data');
      expect(rows.map((r) => r.number), [for (var n = 1; n <= 114; n++) n]);
      expect(rows.expand((r) => r.missing), isEmpty);
      expect(rows.where((r) => r.isApproved), isEmpty);
      // Empty sections nobody has confirmed: for a reviewer, not a gap to
      // fill.
      expect(
        [
          for (final r in rows)
            if (r.undecided.isNotEmpty) r.number,
        ],
        [94, 97, 104, 106, 109, 110, 111],
      );
    });

    test('unapproved content is not called missing', () {
      final r = checkCompleteness(
        2,
        surah: surah,
        education: education,
        proofreading: proofread,
      );
      expect(r.missing, isEmpty);
      expect(r.unapproved, contains('Surah: draft'));
      expect(r.unapproved, contains('Surah, so: translated'));
      expect(r.unapproved, contains('proofreading meaningReview: pending'));
    });

    test('missing content is not called unapproved', () {
      final r = checkCompleteness(
        2,
        surah: null,
        education: null,
        proofreading: null,
      );
      expect(r.missing, hasLength(3));
      expect(r.unapproved, isEmpty);
    });

    test('a missing translation and lost references are named', () {
      final raw = json('surahs/002.json');
      final first = (raw['commands']! as List).first as Map<String, Object?>;
      (first['title']! as Map<String, Object?>)['so'] = null;
      first['references'] = <Object?>[];
      final r = checkCompleteness(
        2,
        surah: Surah.fromJson(raw, 'x'),
        education: education,
        proofreading: proofread,
      );
      expect(r.missing, ['002-c01 title: so text', '002-c01: references']);
    });
  });
}
