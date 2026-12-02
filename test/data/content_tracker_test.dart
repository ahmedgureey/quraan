import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/validators/content_tracker.dart';

void main() {
  test('batches cover Surahs 1–114 exactly once', () {
    final covered = [
      for (final (_, from, to) in kProductionBatches)
        for (var n = from; n <= to; n++) n,
    ];
    expect(covered, List.generate(114, (i) => i + 1));
    expect(batchOf(1), '10.1');
    expect(batchOf(112), '10.11');
  });

  test('CONTENT_PRODUCTION_TRACKER.md is up to date with the data', () async {
    final r = await Process.run('dart', [
      'run',
      'scripts/content_tracker.dart',
      '--check',
    ], runInShell: true);
    expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('the tracker never reports unverified content as verified', () {
    final text = File('CONTENT_PRODUCTION_TRACKER.md').readAsStringSync();
    expect(text, contains('| Surahs religiously verified | 0 / 114 |'));
    for (final line in text.split('\n').where((l) => l.startsWith('| 1 |'))) {
      expect(line, contains('not reviewed'));
    }
  });
}
