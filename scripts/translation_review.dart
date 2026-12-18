// Phase 12: checks the cross-language review records
// (content/translation/review/) against assets/data and regenerates
// TRANSLATION_VERIFICATION_MATRIX.md, TRANSLATION_ISSUES_LOG.md and
// reports/translation/*.md. Also lists glossary forms to avoid
// (content/translation/glossary.json) still found in the text.
//
//   dart run scripts/translation_review.dart            # check, then write
//   dart run scripts/translation_review.dart --check    # exit 1 if a record
//                                                       # is missing/invalid
//                                                       # or a document is
//                                                       # out of date
//   dart run scripts/translation_review.dart --stats    # totals as JSON
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/translation_review.dart';

import 'proofreading.dart' show readProofFiles;

TranslationOutput runReview() {
  final surahs = <int, String>{};
  final reviews = <int, String>{};
  for (var n = 1; n <= 114; n++) {
    final id = n.toString().padLeft(3, '0');
    final s = File('assets/data/surahs/$id.json');
    if (s.existsSync()) surahs[n] = s.readAsStringSync();
    final r = File('content/translation/review/$id.json');
    if (r.existsSync()) reviews[n] = r.readAsStringSync();
  }
  final g = File('content/translation/glossary.json');
  return buildTranslationReview(
    surahFiles: surahs,
    reviewFiles: reviews,
    glossary: g.existsSync() ? g.readAsStringSync() : null,
    proofFiles: readProofFiles(),
  );
}

void main(List<String> args) {
  final out = runReview();
  for (final i in out.issues) {
    stderr.writeln('TRANSLATION $i');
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
        'document(s): run scripts/translation_review.dart',
      );
      exitCode = 1;
    } else {
      stdout.writeln('Translation records complete; documents up to date');
    }
    return;
  }
  stdout.writeln(
    'Wrote ${out.documents.length} documents ($stale changed); '
    '${out.issues.length} record issue(s)',
  );
  if (out.issues.isNotEmpty) exitCode = 1;
}
