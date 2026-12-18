// Phase 13: checks the proofreading records (content/proofreading/) against
// assets/data and regenerates LANGUAGE_CORRECTIONS_LOG.md and
// reports/proofreading/*.md.
//
//   dart run scripts/proofreading.dart            # check, then write
//   dart run scripts/proofreading.dart --check    # exit 1 if a record is
//                                                 # missing/invalid or a
//                                                 # document is out of date
//   dart run scripts/proofreading.dart --stats    # totals as JSON
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/proofreading.dart';

/// Proofreading records by Surah number (also used by the audit and
/// translation scripts, which compare against the pre-proofreading text).
Map<int, String> readProofFiles() => {
  for (var n = 1; n <= 114; n++)
    if (File('content/proofreading/${n.toString().padLeft(3, '0')}.json')
        case final f when f.existsSync())
      n: f.readAsStringSync(),
};

ProofOutput runProofreading() {
  final surahs = <int, String>{};
  for (var n = 1; n <= 114; n++) {
    final s = File('assets/data/surahs/${n.toString().padLeft(3, '0')}.json');
    if (s.existsSync()) surahs[n] = s.readAsStringSync();
  }
  return buildProofreading(surahFiles: surahs, proofFiles: readProofFiles());
}

void main(List<String> args) {
  final out = runProofreading();
  for (final i in out.issues) {
    stderr.writeln('PROOFREADING $i');
  }
  if (args.contains('--stats')) {
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert(out.total.toJson()),
    );
    return;
  }
  var stale = 0;
  for (final e in out.documents.entries) {
    final f = File(e.key);
    final current = f.existsSync()
        ? f.readAsStringSync().replaceAll('\r\n', '\n')
        : null;
    if (current == e.value) continue;
    stale++;
    if (!args.contains('--check')) {
      f.parent.createSync(recursive: true);
      f.writeAsStringSync(e.value);
    }
  }
  if (args.contains('--check')) {
    if (out.issues.isNotEmpty || stale > 0) {
      stderr.writeln(
        '${out.issues.length} record issue(s), $stale out-of-date '
        'document(s): run scripts/proofreading.dart',
      );
      exitCode = 1;
    } else {
      stdout.writeln('Proofreading records complete; documents up to date');
    }
    return;
  }
  stdout.writeln(
    'Wrote ${out.documents.length} documents ($stale changed); '
    '${out.issues.length} record issue(s)',
  );
  if (out.issues.isNotEmpty) exitCode = 1;
}
