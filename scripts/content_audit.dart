// Phase 11: checks the claim-by-claim audit records (content/audit/claims/)
// against assets/data and regenerates the audit documents from them:
// CONTENT_VERIFICATION_MATRIX.md, CONTENT_CLAIM_AUDIT.md,
// CONTENT_CORRECTIONS_LOG.md and reports/audit/*.md.
//
//   dart run scripts/content_audit.dart            # check, then write
//   dart run scripts/content_audit.dart --check    # exit 1 if a record is
//                                                  # missing/invalid or a
//                                                  # document is out of date
//   dart run scripts/content_audit.dart --stats    # print totals as JSON
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/content_audit.dart';

import 'proofreading.dart' show readProofFiles;

AuditOutput runAudit() {
  final surahs = <int, String>{};
  final audits = <int, String>{};
  for (var n = 1; n <= 114; n++) {
    final id = n.toString().padLeft(3, '0');
    final s = File('assets/data/surahs/$id.json');
    if (s.existsSync()) surahs[n] = s.readAsStringSync();
    final a = File('content/audit/claims/$id.json');
    if (a.existsSync()) audits[n] = a.readAsStringSync();
  }
  return buildAudit(
    surahFiles: surahs,
    auditFiles: audits,
    proofFiles: readProofFiles(),
  );
}

void main(List<String> args) {
  final out = runAudit();
  for (final i in out.issues) {
    stderr.writeln('AUDIT $i');
  }
  if (args.contains('--stats')) {
    final t = out.total;
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert({
        'claims': t.claims,
        'overviews': t.overviews,
        'commands': t.commands,
        'prohibitions': t.prohibitions,
        'results': t.results,
        'references': t.references,
        'actions': t.actions,
        'corrections': t.corrections,
        'scholarQuestions': t.scholarQuestions,
        'sourceDifferences': t.sourceDifferences,
        'materialDifferences': t.materialDifferences,
        'classificationIssues': t.classificationIssues,
        'contextIssues': t.contextIssues,
        'repetitionIssues': t.repetitionIssues,
        'unresolved': t.unresolved,
      }),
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
        '${out.issues.length} audit issue(s), $stale out-of-date document(s): '
        'run scripts/content_audit.dart',
      );
      exitCode = 1;
    } else {
      stdout.writeln('Audit records complete; documents up to date');
    }
    return;
  }
  stdout.writeln(
    'Wrote ${out.documents.length} documents ($stale changed); '
    '${out.issues.length} audit issue(s)',
  );
  if (out.issues.isNotEmpty) exitCode = 1;
}
