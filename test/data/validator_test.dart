import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'fixtures.dart';

const dev = ValidationMode.development;
const prod = ValidationMode.production;

/// Validates in-memory content. [surahs] become both index entries and files
/// unless [files]/[indexJson] override them.
ValidationReport check(
  List<Map<String, Object?>> surahs, {
  ValidationMode mode = dev,
  Map<String, Object?>? meta,
  Object? indexJson,
  Map<String, String>? files,
}) => ContentValidator(mode).validate(
  ContentFiles(
    metadata: enc(meta ?? metadata()),
    index: enc(indexJson ?? index(surahs)),
    surahFiles:
        files ?? {for (final s in surahs) 'surahs/${s['id']}.json': enc(s)},
  ),
);

void expectCode(ValidationReport r, String code, {bool error = true}) {
  final match = r.issues.where((i) => i.code == code).toList();
  expect(
    match,
    isNotEmpty,
    reason: 'expected $code in:\n${r.issues.join('\n')}',
  );
  expect(
    match.any((i) => i.isError == error),
    isTrue,
    reason: '$code should be ${error ? 'an error' : 'a warning'}',
  );
}

void main() {
  test('valid verified content passes in development mode', () {
    final r = check([surah(), surah(number: 2, ayahCount: 286)]);
    expect(r.errors, isEmpty, reason: r.issues.join('\n'));
  });

  group('structure and index', () {
    test('invalid JSON syntax', () {
      final r = check([surah()], files: {'surahs/001.json': '{"id": '});
      expectCode(r, 'INVALID_JSON');
    });

    test('missing required field', () {
      final s = surah()..remove('commands');
      expectCode(check([s]), 'MISSING_FIELD');
    });

    test('unsupported schema version', () {
      expectCode(check([surah(schemaVersion: 7)]), 'UNSUPPORTED_SCHEMA');
    });

    test('duplicate Surah IDs and numbers', () {
      final a = surah();
      final r = check(
        [],
        indexJson: index([a, a]),
        files: {'surahs/001.json': enc(a)},
      );
      expectCode(r, 'DUPLICATE_SURAH_ID');
      expectCode(r, 'DUPLICATE_SURAH_NUMBER');
    });

    test('invalid Surah number', () {
      final s = surah(number: 115);
      expectCode(check([s]), 'INVALID_SURAH_NUMBER');
    });

    test('incorrect canonical order', () {
      final r = check([surah(number: 2, ayahCount: 286), surah()]);
      expectCode(r, 'SURAH_ORDER');
    });

    test('incorrect asset path', () {
      final s = surah();
      final idx = index([s]);
      ((idx['surahs']! as List).first as Map)['path'] = 'surah/1.json';
      expectCode(check([s], indexJson: idx), 'INVALID_PATH');
    });

    test('indexed file does not exist', () {
      expectCode(check([surah()], files: {}), 'MISSING_FILE');
    });

    test('file differs from its index entry', () {
      final s = surah();
      final idx = index([s]);
      ((idx['surahs']! as List).first as Map)['status'] = 'draft';
      expectCode(check([s], indexJson: idx), 'STATUS_MISMATCH');
    });

    test('orphan file is a warning in dev, an error in production', () {
      final s = surah();
      final files = {'surahs/001.json': enc(s), 'surahs/009.json': '{}'};
      expectCode(check([s], files: files), 'ORPHAN_FILE', error: false);
      expectCode(check([s], files: files, mode: prod), 'ORPHAN_FILE');
    });
  });

  group('teachings', () {
    test('duplicate content: same explanation anywhere is a warning', () {
      final a = surah(
        commands: [
          teaching('001-c01', 1, 'explicit_command', text: 'PLACEHOLDER A'),
        ],
        prohibitions: [
          teaching('001-p01', 1, 'derived_warning', text: 'PLACEHOLDER A'),
        ],
      );
      final r = check([a]);
      expectCode(r, 'DUPLICATE_CONTENT', error: false);
      expect(r.errors.where((i) => i.code == 'DUPLICATE_CONTENT'), isEmpty);
    });

    test('duplicate content: distinct items give no warning', () {
      final a = surah(
        commands: [
          teaching('001-c01', 1, 'explicit_command', text: 'PLACEHOLDER A'),
        ],
        prohibitions: [
          teaching('001-p01', 1, 'derived_warning', text: 'PLACEHOLDER B'),
        ],
      );
      expect(
        check([a]).issues.where((i) => i.code == 'DUPLICATE_CONTENT'),
        isEmpty,
      );
    });

    test('invalid classification', () {
      final s = surah(commands: [teaching('001-c01', 1, 'derived_warning')]);
      expectCode(check([s]), 'INVALID_CLASSIFICATION');
    });

    test('duplicate teaching IDs across files', () {
      final a = surah();
      final b = surah(
        number: 2,
        ayahCount: 286,
        commands: [teaching('001-c01', 1, 'explicit_command', surah: 2)],
      );
      expectCode(check([a, b]), 'DUPLICATE_TEACHING_ID');
    });

    test('teaching ID must match Surah and section', () {
      final s = surah(commands: [teaching('001-p01', 1, 'explicit_command')]);
      expectCode(check([s]), 'INVALID_TEACHING_ID');
    });

    test('more than 10 commands', () {
      final s = surah(
        commands: [
          for (var i = 1; i <= 11; i++)
            teaching(
              '001-c${i.toString().padLeft(2, '0')}',
              i,
              'explicit_command',
            ),
        ],
      );
      expectCode(check([s]), 'TOO_MANY_ITEMS');
    });

    test('display order must be contiguous', () {
      final s = surah(commands: [teaching('001-c01', 2, 'explicit_command')]);
      expectCode(check([s]), 'TEACHING_ORDER');
    });

    test('verse reference outside the Surah', () {
      final s = surah(
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            verses: [
              {'from': 5, 'to': 9},
            ],
          ),
        ],
      );
      expectCode(check([s]), 'INVALID_VERSE_REF');
    });

    test('teaching without verse references', () {
      final s = surah(
        commands: [teaching('001-c01', 1, 'explicit_command', verses: [])],
      );
      expectCode(check([s]), 'MISSING_VERSES');
    });

    test('Tafsir reference with an unknown source', () {
      final s = surah(
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            references: [ref(sourceId: 'jalalayn')],
          ),
        ],
      );
      expectCode(check([s]), 'UNKNOWN_SOURCE');
    });
  });

  group('verification', () {
    test('verified content without references', () {
      final s = surah(
        commands: [teaching('001-c01', 1, 'explicit_command', references: [])],
      );
      expectCode(check([s]), 'MISSING_REFERENCES');
    });

    test('verified Surah needs a review record', () {
      final s = surah();
      (s['verification']! as Map)['reviewedBy'] = null;
      expectCode(check([s]), 'REVIEW_RECORD');
    });

    test('invalid verification state', () {
      final s = surah();
      (s['verification']! as Map)['status'] = 'approved';
      expectCode(check([s]), 'INVALID_VERIFICATION_STATE');
    });

    test('unverified item inside a verified Surah', () {
      final s = surah(
        commands: [teaching('001-c01', 1, 'explicit_command', status: 'draft')],
      );
      expectCode(check([s]), 'UNVERIFIED_ITEM');
    });

    test('missing translation: error when verified, warning in draft', () {
      final verified = surah();
      ((verified['overview']! as Map)['text'] as Map)['so'] = null;
      expectCode(check([verified]), 'MISSING_TRANSLATION');

      final draft = surah(status: 'draft', text: 'PLACEHOLDER text');
      ((draft['overview']! as Map)['text'] as Map)['so'] = null;
      expectCode(check([draft]), 'MISSING_TRANSLATION', error: false);
    });

    test('placeholder text is an error in verified content', () {
      expectCode(check([surah(text: 'PLACEHOLDER text')]), 'PLACEHOLDER_TEXT');
    });

    test('labelled placeholder data is allowed in development', () {
      final s = surah(status: 'placeholder', text: 'PLACEHOLDER sample text');
      for (final t in [
        ...(s['commands']! as List),
        ...(s['prohibitions']! as List),
      ]) {
        (t as Map)['references'] = [
          ref(sourceId: 'sample', status: 'placeholder'),
        ];
      }
      ((s['overview']! as Map)['references'] as List)
        ..clear()
        ..add(ref(sourceId: 'sample', status: 'placeholder'));
      final r = check([s], meta: metadata(withSample: true));
      expect(r.errors, isEmpty, reason: r.issues.join('\n'));
    });

    test('unlabelled placeholder content gives a warning', () {
      final r = check([surah(status: 'placeholder', text: 'Plain text')]);
      expectCode(r, 'UNLABELLED_PLACEHOLDER', error: false);
    });

    test('sample source in verified content is rejected', () {
      final s = surah(
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            references: [ref(sourceId: 'sample')],
          ),
        ],
      );
      expectCode(
        check([s], meta: metadata(withSample: true)),
        'PLACEHOLDER_SOURCE',
      );
    });
  });

  group('production mode', () {
    test('requires exactly 114 Surahs', () {
      expectCode(check([surah()], mode: prod), 'INCOMPLETE_COLLECTION');
    });

    test('rejects unverified content', () {
      final s = surah(status: 'draft');
      expectCode(check([s], mode: prod), 'NOT_VERIFIED');
    });

    test('requires recorded editions for all sources', () {
      expectCode(
        check([surah()], mode: prod, meta: metadata(editions: false)),
        'SOURCE_EDITION',
      );
    });
  });

  group('the bundled assets', () {
    ContentFiles load() {
      const root = 'assets/data';
      final dir = Directory('$root/surahs');
      return ContentFiles(
        metadata: File('$root/metadata.json').readAsStringSync(),
        index: File('$root/surah_index.json').readAsStringSync(),
        surahFiles: {
          for (final f in dir.listSync().whereType<File>())
            'surahs/${f.uri.pathSegments.last}': f.readAsStringSync(),
        },
      );
    }

    test('pass development validation', () {
      final r = ContentValidator(dev).validate(load());
      expect(r.errors, isEmpty, reason: r.errors.join('\n'));
      expect(r.surahCount, 114);
    });

    test('fail production validation (unverified drafts)', () {
      final r = ContentValidator(prod).validate(load());
      expect(r.passed, isFalse);
      // Batch 10.11: every Surah is drafted, so none is pending any more.
      expect(r.has('CONTENT_PENDING'), isFalse);
      for (final code in ['NOT_VERIFIED', 'SOURCE_EDITION']) {
        expect(r.has(code), isTrue, reason: code);
      }
      // Phase 9: the four pilot drafts replaced all sample text.
      for (final code in ['PLACEHOLDER_TEXT', 'PLACEHOLDER_SOURCE']) {
        expect(r.has(code), isFalse, reason: code);
      }
    });
  });
}
