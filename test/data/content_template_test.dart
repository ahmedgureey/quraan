import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/teaching.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'fixtures.dart';

/// SURAH_CONTENT_TEMPLATE.json must stay compatible with the app schema.
/// It uses Surah "000"; the test fills in a real slot (Surah 1) the way an
/// author would before writing content.
Map<String, Object?> _filledTemplate() {
  final text = File('SURAH_CONTENT_TEMPLATE.json')
      .readAsStringSync()
      .replaceAll('"000-', '"001-')
      .replaceAll('"surah": 0,', '"surah": 1,');
  final json = jsonDecode(text) as Map<String, Object?>;
  final slot = surah(status: 'placeholder');
  return json
    ..['id'] = '001'
    ..['number'] = 1
    ..['names'] = slot['names']
    ..['ayahCount'] = slot['ayahCount'];
}

ValidationReport _validate(Map<String, Object?> s, ValidationMode mode) =>
    ContentValidator(mode).validate(
      ContentFiles(
        metadata: enc(metadata()),
        index: enc(index([s])),
        surahFiles: {'surahs/001.json': enc(s)},
      ),
    );

void main() {
  test('template parses with the app models', () {
    final s = Surah.fromJson(_filledTemplate(), 'template');
    expect(s.contentVersion, 1);
    expect(s.verification.history, isEmpty);
    expect({for (final t in s.teachings) t.type}, TeachingType.values.toSet());
  });

  test('template passes development validation with no errors', () {
    final r = _validate(_filledTemplate(), ValidationMode.development);
    expect(r.errors, isEmpty, reason: r.issues.join('\n'));
    expect(r.has('UNLABELLED_PLACEHOLDER'), isFalse);
  });

  test('template is rejected by production validation', () {
    final r = _validate(_filledTemplate(), ValidationMode.production);
    expect(r.has('PLACEHOLDER_TEXT'), isTrue);
    expect(r.has('NOT_VERIFIED'), isTrue);
  });

  test('template holds no approval and no religious text', () {
    final raw = File('SURAH_CONTENT_TEMPLATE.json').readAsStringSync();
    final v = (jsonDecode(raw) as Map)['verification'] as Map;
    expect(v['reviewedBy'], isNull);
    expect(v['approvedContentHash'], isNull);
    expect(v['aiAssisted'], isFalse);
    // Every text value is a labelled placeholder.
    void visit(Object? node) {
      if (node is Map) {
        for (final e in node.entries) {
          if (const {'title', 'explanation', 'text'}.contains(e.key)) {
            for (final value in (e.value as Map).values) {
              expect(
                ContentValidator.isLabelledPlaceholder(value as String),
                isTrue,
                reason: value,
              );
            }
          } else {
            visit(e.value);
          }
        }
      } else if (node is List) {
        node.forEach(visit);
      }
    }

    visit(jsonDecode(raw));
  });
}
