import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every UI string must exist, non-empty, in all three languages (NFR-12).
void main() {
  const dir = 'lib/core/localization/arb';
  final placeholderPattern = RegExp(r'\{(\w+)\}');

  Map<String, Object?> read(String code) =>
      jsonDecode(File('$dir/app_$code.arb').readAsStringSync())
          as Map<String, Object?>;

  Set<String> messageKeys(Map<String, Object?> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  Set<String> placeholders(String message) =>
      placeholderPattern.allMatches(message).map((m) => m.group(1)!).toSet();

  final template = read('en');
  final templateKeys = messageKeys(template);

  for (final code in ['ar', 'so']) {
    test('app_$code.arb has the same keys and placeholders as app_en.arb', () {
      final arb = read(code);
      expect(messageKeys(arb), templateKeys);
      for (final key in templateKeys) {
        final value = arb[key];
        expect(value, isA<String>(), reason: '$code.$key');
        final message = value! as String;
        expect(message.trim(), isNotEmpty, reason: '$code.$key');
        expect(
          placeholders(message),
          placeholders(template[key]! as String),
          reason: 'placeholders differ in $code.$key',
        );
      }
    });
  }

  test('every template message has a description', () {
    for (final key in templateKeys) {
      final meta = template['@$key'];
      expect(meta, isA<Map<String, Object?>>(), reason: '@$key missing');
      expect(
        (meta! as Map<String, Object?>)['description'],
        isA<String>(),
        reason: '@$key',
      );
    }
  });
}
