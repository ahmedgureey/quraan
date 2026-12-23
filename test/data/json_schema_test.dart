import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/surah_education.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/models/teaching.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/validators/json_schema.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import '../../scripts/src/content_io.dart';

/// Phase 27: schemas/ and the validator that reads them.
typedef _Json = Map<String, Object?>;

void main() {
  final schemas = readSchemas();
  _Json read(String path) => jsonDecode(File(path).readAsStringSync()) as _Json;
  _Json schema(String name) => read('schemas/$name.schema.json');

  group('bundled files', () {
    for (final folder in ['surahs', 'education']) {
      test('all 114 files in $folder match', () {
        final id = folder == 'surahs' ? 'surah' : folder;
        for (var n = 1; n <= 114; n++) {
          final path = 'assets/data/$folder/${'$n'.padLeft(3, '0')}.json';
          expect(
            schemas.validate('$id.schema.json', read(path)),
            isEmpty,
            reason: path,
          );
        }
      });
    }

    test('index and metadata match', () {
      for (final name in ['surah_index', 'metadata']) {
        expect(
          schemas.validate('$name.schema.json', read('assets/data/$name.json')),
          isEmpty,
        );
      }
    });
  });

  test('the allowed values are exactly those of the Dart models', () {
    final defs = schema('common')[r'$defs']! as _Json;
    Object? enumOf(Object? node) => (node! as _Json)['enum'];
    _Json props(Object? node) => (node! as _Json)['properties']! as _Json;
    expect(
      enumOf(defs['verificationStatus']),
      VerificationStatus.byJson.keys.toList(),
    );
    expect(
      enumOf(defs['translationStatus']),
      TranslationStatus.byJson.keys.toList(),
    );
    expect(
      (enumOf(defs['sourceId'])! as List).toSet(),
      ContentValidator.tafsirSourceIds,
    );
    expect(
      enumOf(props(defs['reviewEvent'])['role']),
      ReviewerRole.byJson.keys.toList(),
    );
    final surah = schema('surah');
    expect(
      enumOf(props(surah)['revelation']),
      RevelationType.byJson.keys.toList(),
    );
    expect(
      enumOf(props(surah)['contentStatus']),
      ContentStatus.byJson.keys.toList(),
    );
    for (final commands in [true, false]) {
      final item =
          (surah[r'$defs']! as _Json)[commands ? 'command' : 'prohibition'];
      expect(
        enumOf(props(item)['type']),
        TeachingType.forSection(commands: commands).keys.toList(),
      );
      expect(enumOf(props(item)['nature']), [
        for (final n in TeachingNature.values)
          if (n.commands == null || n.commands == commands) n.json,
        null,
      ]);
    }
    final context = props(schema('education'))['revelationContext']! as _Json;
    expect(
      enumOf(props(context['items'])['grade']),
      ReportGrade.byJson.keys.toList(),
    );
  });

  group('malformed Surah records are rejected', () {
    // Each case breaks one thing in a copy of a real record.
    final cases = <String, (String, void Function(_Json))>{
      'missing field': ('ayahCount', (s) => s.remove('ayahCount')),
      'wrong type': ('number', (s) => s['number'] = '2'),
      'number out of range': ('number', (s) => s['number'] = 115),
      'unknown field': ('surprise', (s) => s['surprise'] = 1),
      'old schema version': ('schemaVersion', (s) => s['schemaVersion'] = 1),
      'missing language': (
        'names.so',
        (s) => (s['names']! as _Json).remove('so'),
      ),
      'unknown language': (
        'names.fr',
        (s) => (s['names']! as _Json)['fr'] = 'x',
      ),
      'empty name': ('names.en', (s) => (s['names']! as _Json)['en'] = ' '),
      'unknown revelation type': (
        'revelation',
        (s) => s['revelation'] = 'mecca',
      ),
      'a prohibition among the commands': (
        'commands[0].type',
        (s) => _first(s)['type'] = 'explicit_prohibition',
      ),
      'unknown nature': (
        'commands[0].nature',
        (s) => _first(s)['nature'] = 'x',
      ),
      'teaching without references': (
        'commands[0].references',
        (s) => _first(s)['references'] = <Object?>[],
      ),
      'teaching without verses': (
        'commands[0].verses',
        (s) => _first(s)['verses'] = <Object?>[],
      ),
      'unknown Tafsir source': (
        'commands[0].references[0].sourceId',
        (s) => _ref(s)['sourceId'] = 'other',
      ),
      'unknown status': (
        'commands[0].verification.status',
        (s) => (_first(s)['verification']! as _Json)['status'] = 'ok',
      ),
      'approval without a reviewer': (
        'verification.reviewedBy',
        (s) => (s['verification']! as _Json)['status'] = 'verified',
      ),
      'reviewer on a draft': (
        'verification.reviewedBy',
        (s) => (s['verification']! as _Json)['reviewedBy'] = 'R-01',
      ),
      'eleven commands': (
        'commands',
        (s) => s['commands'] = List.filled(11, _first(s)),
      ),
      'pending with text': ('commands', (s) => s['contentStatus'] = 'pending'),
    };
    for (final MapEntry(key: name, value: (path, damage)) in cases.entries) {
      test(name, () {
        final surah = read('assets/data/surahs/002.json');
        damage(surah);
        final errors = schemas.validate('surah.schema.json', surah);
        expect(errors.map((e) => e.path), contains(path), reason: '$errors');
      });
    }

    test('not even an object', () {
      for (final json in [null, 'text', <Object?>[], 3]) {
        expect(schemas.validate('surah.schema.json', json), hasLength(1));
      }
    });
  });

  test('malformed education records are rejected', () {
    for (final (path, damage) in <(String, void Function(_Json))>[
      ('lessons[0].basis', (e) => _at(e, 'lessons').remove('basis')),
      ('themes[0].references', (e) => _at(e, 'themes').remove('references')),
      ('relatedSurahs[0].number', (e) => _at(e, 'relatedSurahs')['number'] = 0),
      ('introduction', (e) => e['introduction'] = null),
    ]) {
      final education = read('assets/data/education/002.json');
      damage(education);
      expect(
        schemas.validate('education.schema.json', education).map((e) => e.path),
        contains(path),
      );
    }
  });

  test('what the schema accepts, the app can read', () {
    final surah = read('assets/data/surahs/002.json');
    expect(schemas.validate('surah.schema.json', surah), isEmpty);
    expect(Surah.fromJson(surah, 'x').number, 2);
  });

  group('the validator itself', () {
    List<SchemaError> check(_Json schema, Object? value) =>
        JsonSchemaSet({'s': schema}).validate('s', value);

    test('an unknown keyword or reference is refused, not skipped', () {
      expect(
        () => check({'type': 'string', 'maxLength': 3}, 'x'),
        throwsArgumentError,
      );
      expect(
        () => check({
          'properties': {
            'a': {'anyOf': <Object?>[]},
          },
        }, 1),
        throwsArgumentError,
      );
      expect(() => check({r'$ref': r'#/$defs/no'}, 1), throwsArgumentError);
    });

    test('an integer is not a decimal, a boolean or a text', () {
      for (final v in [1.5, true, '1', null]) {
        expect(check({'type': 'integer'}, v), hasLength(1), reason: '$v');
      }
      expect(check({'type': 'integer'}, 1), isEmpty);
    });

    test('several types, repeats, conditions', () {
      expect(
        check({
          'type': ['string', 'null'],
        }, null),
        isEmpty,
      );
      expect(check({'uniqueItems': true}, [1, 2, 1]), hasLength(1));
      final conditional = {
        'if': {
          'properties': {
            'a': {'const': 1},
          },
        },
        'then': {
          'required': ['b'],
        },
        'else': {
          'required': ['c'],
        },
      };
      expect(check(conditional, {'a': 1}).single.path, 'b');
      expect(check(conditional, {'a': 2}).single.path, 'c');
    });
  });
}

_Json _at(_Json json, String list) => (json[list]! as List).first as _Json;
_Json _first(_Json surah) => _at(surah, 'commands');
_Json _ref(_Json surah) => _at(_first(surah), 'references');
