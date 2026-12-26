import 'dart:convert';

import 'json_schema.dart';
import 'surah_validator.dart';

/// The questions the integrity checker answers (Phase 27).
enum IntegrityCheck {
  missingFiles('Missing or unexpected files'),
  malformedJson('Malformed JSON'),
  duplicateIds('Duplicate IDs'),
  wrongNumbers('Incorrect Surah numbers'),
  requiredFields('Missing required fields'),
  languages('Invalid language fields'),
  references('Missing or unknown references'),
  schema('Other schema errors');

  const IntegrityCheck(this.label);

  final String label;
}

typedef IntegrityIssue = ({IntegrityCheck check, String file, String message});

final class IntegrityReport {
  const IntegrityReport(this.issues, this.filesRead);

  final List<IntegrityIssue> issues;
  final int filesRead;

  bool get passed => issues.isEmpty;

  Iterable<IntegrityIssue> of(IntegrityCheck check) =>
      issues.where((i) => i.check == check);
}

/// Checks that the bundled files are all there, readable and shaped as
/// `schemas/` says. [files] maps paths relative to assets/data to raw bytes.
/// It finds problems and changes nothing.
IntegrityReport checkDataIntegrity(
  Map<String, List<int>> files,
  JsonSchemaSet schemas,
) {
  final issues = <IntegrityIssue>[];
  void add(IntegrityCheck check, String file, String message) =>
      issues.add((check: check, file: file, message: message));

  final ids = [
    for (var n = 1; n <= ContentValidator.surahCount; n++) '$n'.padLeft(3, '0'),
  ];
  final expected = {
    'metadata.json': 'metadata.schema.json',
    'surah_index.json': 'surah_index.schema.json',
    'reminders.json': 'reminders.schema.json',
    'topics.json': 'topics.schema.json',
    for (final id in ids) 'surahs/$id.json': 'surah.schema.json',
    for (final id in ids) 'education/$id.json': 'education.schema.json',
  };
  for (final path in expected.keys) {
    if (!files.containsKey(path)) {
      add(IntegrityCheck.missingFiles, path, 'the file is missing');
    }
  }

  final decoded = <String, Object?>{};
  files.forEach((path, bytes) {
    if (!expected.containsKey(path)) {
      add(IntegrityCheck.missingFiles, path, 'no such file is expected');
      return;
    }
    try {
      final raw = utf8.decode(bytes);
      decoded[path] = jsonDecode(raw);
      for (final key in duplicateKeys(raw)) {
        // jsonDecode keeps the last one and drops the first without a word.
        add(IntegrityCheck.malformedJson, path, 'field "$key" appears twice');
      }
    } on FormatException catch (e) {
      add(
        IntegrityCheck.malformedJson,
        path,
        '${e.message}${e.offset == null ? '' : ' (at ${e.offset})'}',
      );
    }
  });

  decoded.forEach((path, json) {
    for (final e in schemas.validate(expected[path]!, json)) {
      add(_checkFor(e), path, '$e');
    }
  });

  _checkIdentity(decoded, add);
  _checkSources(decoded, add);
  return IntegrityReport(issues, files.length);
}

final _languageField = RegExp(
  r'(^|\.)(names|title|explanation|subject|purpose|message|basis|text|'
  r'translations)\.[^.]+$|languages',
);

IntegrityCheck _checkFor(SchemaError e) {
  if (_languageField.hasMatch(e.path)) return IntegrityCheck.languages;
  if (e.path.endsWith('sourceId') ||
      (e.path.endsWith('references') &&
          const {'required', 'minItems'}.contains(e.keyword))) {
    return IntegrityCheck.references;
  }
  return e.keyword == 'required'
      ? IntegrityCheck.requiredFields
      : IntegrityCheck.schema;
}

typedef _Add = void Function(IntegrityCheck check, String file, String message);

void _checkIdentity(Map<String, Object?> decoded, _Add add) {
  /// Reports each ID that [ids] holds more than once.
  void unique(Iterable<(Object?, String)> ids, String what) {
    final first = <Object, String>{};
    for (final (id, file) in ids) {
      if (id == null) continue;
      final before = first[id];
      if (before == null) {
        first[id] = file;
      } else {
        add(
          IntegrityCheck.duplicateIds,
          file,
          '$what "$id" is already used in $before',
        );
      }
    }
  }

  for (final folder in ['surahs', 'education']) {
    final objects = {
      for (final MapEntry(:key, :value) in decoded.entries)
        if (key.startsWith('$folder/') && value is Map<String, Object?>)
          key: value,
    };
    unique([for (final e in objects.entries) (e.value['id'], e.key)], 'ID');
    unique([
      for (final e in objects.entries) (e.value['number'], e.key),
    ], 'Surah number');
    unique([
      for (final e in objects.entries)
        for (final list in ['commands', 'prohibitions', 'themes', 'lessons'])
          if (e.value[list] case final List<Object?> items)
            for (final item in items)
              if (item is Map<String, Object?>) (item['id'], e.key),
    ], 'item ID');

    objects.forEach((path, surah) {
      final id = path.substring(folder.length + 1, path.length - 5);
      if (surah['id'] != id) {
        add(
          IntegrityCheck.wrongNumbers,
          path,
          'id is "${surah['id']}", the file name says "$id"',
        );
      }
      if (surah['number'] != int.parse(id)) {
        add(
          IntegrityCheck.wrongNumbers,
          path,
          'number is ${surah['number']}, the file name says ${int.parse(id)}',
        );
      }
    });
  }

  const index = 'surah_index.json';
  if (decoded[index] case {'surahs': final List<Object?> entries}) {
    final rows = entries.whereType<Map<String, Object?>>().toList();
    unique([for (final r in rows) (r['id'], index)], 'ID');
    unique([for (final r in rows) (r['number'], index)], 'Surah number');
    for (final (i, r) in rows.indexed) {
      final id = '${i + 1}'.padLeft(3, '0');
      if (r['number'] != i + 1 ||
          r['id'] != id ||
          r['path'] != 'surahs/$id.json') {
        add(
          IntegrityCheck.wrongNumbers,
          index,
          'entry ${i + 1} is Surah ${r['number']} ("${r['id']}", ${r['path']})',
        );
      }
    }
  }
}

/// Every cited source must be described in metadata.json.
void _checkSources(Map<String, Object?> decoded, _Add add) {
  final known = <Object?>{};
  if (decoded['metadata.json'] case {'sources': final List<Object?> sources}) {
    for (final s in sources) {
      if (s case {'id': final id}) known.add(id);
    }
  }
  if (known.isEmpty) return; // reported by the schema
  decoded.forEach((path, json) {
    final unknown = <Object?>{};
    void walk(Object? node) {
      if (node is List) node.forEach(walk);
      if (node is! Map) return;
      if (node['sourceId'] case final id? when !known.contains(id)) {
        unknown.add(id);
      }
      node.values.forEach(walk);
    }

    walk(json);
    for (final id in unknown) {
      add(
        IntegrityCheck.references,
        path,
        'source "$id" is not in metadata.json',
      );
    }
  });
}

/// Field names that appear twice in the same object of valid JSON [raw].
List<String> duplicateKeys(String raw) {
  final duplicates = <String>[];
  final open = <Set<String>?>[]; // null for a list
  var i = 0;
  while (i < raw.length) {
    switch (raw[i]) {
      case '{':
        open.add({});
      case '[':
        open.add(null);
      case '}' || ']':
        open.removeLast();
      case '"':
        final start = i;
        i++;
        while (raw[i] != '"') {
          i += raw[i] == r'\' ? 2 : 1;
        }
        var next = i + 1;
        while (next < raw.length && raw[next].trim().isEmpty) {
          next++;
        }
        if (next < raw.length && raw[next] == ':') {
          final key = jsonDecode(raw.substring(start, i + 1)) as String;
          if (!(open.last?.add(key) ?? true)) duplicates.add(key);
        }
    }
    i++;
  }
  return duplicates;
}
