import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/validators/content_audit.dart';

import 'fixtures.dart';

/// Phase 11: the claim-by-claim audit records and the documents generated
/// from them (CONTENT_VERIFICATION_MATRIX.md, CONTENT_CLAIM_AUDIT.md, …).
void main() {
  Map<String, Object?> record(
    int n, {
    String result = 'verified',
    String refResult = 'verified',
    String auditor = 'AI-assisted audit; not a human review',
    List<String>? ids,
    Map<String, Object?>? correction,
  }) {
    final id = n.toString().padLeft(3, '0');
    return {
      'surah': n,
      'auditDate': '2026-12-18',
      'auditor': auditor,
      'contentVersionAudited': 1,
      'contentVersionAfter': 1,
      'claims': [
        for (final c in ids ?? ['$id-overview', '$id-c01', '$id-p01'])
          {
            'claimId': c,
            'section': c.endsWith('overview')
                ? 'overview'
                : c.contains('-c')
                ? 'commands'
                : 'prohibitions',
            'original': {
              'text': {'ar': 'PLACEHOLDER', 'en': 'PLACEHOLDER'},
            },
            'references': [
              {
                'index': 0,
                'sourceId': 'saadi',
                'cited': '$n:1',
                'location': 'PLACEHOLDER',
                'result': refResult,
                'evidence': 'PLACEHOLDER',
              },
            ],
            'result': result,
            'correction': correction,
          },
      ],
    };
  }

  AuditOutput run(Map<String, Object?> audit) {
    final surahs = {
      for (var n = 1; n <= 114; n++)
        n: enc(surah(number: n, status: 'draft', text: 'PLACEHOLDER $n')),
    };
    final audits = {
      for (var n = 1; n <= 114; n++) n: enc(n == 1 ? audit : record(n)),
    };
    return buildAudit(surahFiles: surahs, auditFiles: audits);
  }

  test('complete, valid records produce no issues and all documents', () {
    final out = run(record(1));
    expect(out.issues, isEmpty, reason: out.issues.join('\n'));
    expect(out.total.claims, 114 * 3);
    expect(out.total.results['verified'], 114 * 3);
    for (final doc in [
      'CONTENT_VERIFICATION_MATRIX.md',
      'CONTENT_CLAIM_AUDIT.md',
      'CONTENT_CORRECTIONS_LOG.md',
      'reports/audit/OPEN_QUESTIONS.md',
      'reports/audit/001.md',
      'reports/audit/114.md',
    ]) {
      expect(
        out.documents[doc],
        contains('not religious approval'),
        reason: doc,
      );
    }
  });

  test('a claim without a record is reported', () {
    final out = run(record(1, ids: ['001-overview', '001-c01']));
    expect(out.issues.single.message, contains('no audit record for 001-p01'));
  });

  test('invalid results and human-review claims are reported', () {
    expect(run(record(1, result: 'approved')).issues, isNotEmpty);
    expect(run(record(1, refResult: 'ok')).issues, isNotEmpty);
    expect(run(record(1, auditor: 'Scholar R-01')).issues, isNotEmpty);
  });

  test('a removed claim must be gone from the Surah file', () {
    final out = run(
      record(1, correction: {'action': 'removed', 'problem': 'PLACEHOLDER'}),
    );
    expect(
      out.issues.map((i) => i.message),
      contains(contains('marked removed but still present')),
    );
  });

  test(
    'the bundled audit records are complete and the documents current',
    () async {
      final r = await Process.run('dart', [
        'run',
        'scripts/content_audit.dart',
        '--check',
      ], runInShell: true);
      expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('the audit never raised a status or recorded a review', () {
    for (var n = 1; n <= 114; n++) {
      final id = n.toString().padLeft(3, '0');
      final s = jsonDecode(
        File('assets/data/surahs/$id.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final v = s['verification']! as Map<String, Object?>;
      expect(v['status'], 'draft', reason: id);
      expect(v['aiAssisted'], isTrue, reason: id);
      expect(v['history'], isEmpty, reason: id);
      expect(v['reviewedBy'], isNull, reason: id);
      expect(v['approvedContentHash'], isNull, reason: id);
      for (final section in ['commands', 'prohibitions']) {
        for (final t in (s[section]! as List).cast<Map<String, Object?>>()) {
          final tv = t['verification']! as Map<String, Object?>;
          expect(tv['status'], 'draft', reason: '${t['id']}');
          for (final r
              in (t['references']! as List).cast<Map<String, Object?>>()) {
            expect(r['status'], 'draft', reason: '${t['id']}');
          }
        }
      }
    }
  });
}
