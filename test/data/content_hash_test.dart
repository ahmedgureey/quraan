import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/validators/content_hash.dart';

import 'fixtures.dart';

void main() {
  test('matches an independent 64-bit FNV-1a implementation', () {
    expect(_reference(''), 'cbf29ce484222325'); // published offset basis
    expect(_reference('a'), 'af63dc4c8601ec8c'); // published test vector
    expect(contentHash({}), 'fnv1a64:${_reference('{}')}');
    final sample = {'z': 'PLACEHOLDER مؤقت', 'a': 1};
    expect(
      contentHash(sample),
      'fnv1a64:${_reference('{"a":1,"z":"PLACEHOLDER مؤقت"}')}',
    );
  });

  test('is stable under key order and ignores review fields', () {
    final a = surah(status: 'draft');
    final b = {for (final k in a.keys.toList().reversed) k: a[k]};
    expect(contentHash(b), contentHash(a));
    expect(contentHash(surah(status: 'verified')), contentHash(a));
    expect(contentHash({...a, 'contentVersion': 9}), contentHash(a));
  });

  test('changes when reviewable content changes', () {
    final base = contentHash(surah());
    expect(contentHash(surah(text: 'Other test text')), isNot(base));
    expect(contentHash(surah(ayahCount: 8)), isNot(base));
    final moved = surah()
      ..['commands'] = [
        teaching(
          '001-c01',
          1,
          'explicit_command',
          verses: [
            {'from': 2, 'to': 2},
          ],
        ),
      ];
    expect(contentHash(moved), isNot(base));
    final otherPage = surah()
      ..['overview'] = {
        'text': lt('Reviewed test text'),
        'references': [
          {
            ...ref(),
            'location': {'volume': 1, 'page': 11, 'section': null},
          },
        ],
      };
    expect(contentHash(otherPage), isNot(base));
  });
}

/// Reference FNV-1a 64, written independently with BigInt.
String _reference(String s) {
  final mask = (BigInt.one << 64) - BigInt.one;
  var h = BigInt.parse('cbf29ce484222325', radix: 16);
  final p = BigInt.parse('100000001b3', radix: 16);
  for (final c in utf8.encode(s)) {
    h = ((h ^ BigInt.from(c)) * p) & mask;
  }
  return h.toRadixString(16).padLeft(16, '0');
}
