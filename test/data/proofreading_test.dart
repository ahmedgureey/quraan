import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/validators/content_hash.dart';
import 'package:hanuunkaquraanka/data/validators/proofreading.dart';

import 'fixtures.dart';

Map<String, Object?> overviewText(Map<String, Object?> s) =>
    (s['overview']! as Map<String, Object?>)['text']! as Map<String, Object?>;

/// Phase 13: proofreading records and the documents generated from them.
/// All data is fictional.
void main() {
  Map<String, Object?> item(
    String claimId, {
    Map<String, Object?>? result,
    List<Map<String, Object?>> edits = const [],
    List<Map<String, Object?>> findings = const [],
  }) => {
    'claimId': claimId,
    'result':
        result ??
        {'so': 'ok', 'ar': 'ok', 'en': 'ok', 'crossLanguage': 'consistent'},
    'edits': edits,
    'findings': findings,
  };

  Map<String, Object?> status([Map<String, String> over = const {}]) => {
    'so': 'corrected',
    'ar': 'corrected',
    'en': 'corrected',
    'crossLanguage': 'corrected',
    'languageReview': 'pending',
    'meaningReview': 'pending',
    ...over,
  };

  Map<String, Object?> record(
    int n, {
    String reviewer = 'AI-assisted proofreading; not a human review',
    Map<String, Object?>? st,
    List<Map<String, Object?>>? items,
  }) {
    final id = n.toString().padLeft(3, '0');
    return {
      'surah': n,
      'reviewDate': '2026-12-18',
      'reviewer': reviewer,
      'status': st ?? status(),
      'items':
          items ??
          [
            for (final c in ['overview', 'c01', 'p01']) item('$id-$c'),
          ],
    };
  }

  final surahs = {
    for (var n = 1; n <= 114; n++)
      n: surah(number: n, status: 'draft', text: 'PLACEHOLDER $n'),
  };

  ProofOutput run({
    Map<int, Map<String, Object?>> override = const {},
    Map<int, Map<String, Object?>> surahOverride = const {},
  }) => buildProofreading(
    surahFiles: {
      for (final e in surahs.entries)
        e.key: enc(surahOverride[e.key] ?? e.value),
    },
    proofFiles: {
      for (var n = 1; n <= 114; n++) n: enc(override[n] ?? record(n)),
    },
  );

  Map<String, Object?> edit({
    String language = 'en',
    String before = 'PLACEHOLDER old',
    required String after,
  }) => {
    'language': language,
    'field': 'text',
    'types': ['grammar'],
    'severity': 'minor',
    'before': before,
    'after': after,
    'note': 'PLACEHOLDER note',
  };

  Map<String, Object?> withEdit(Map<String, Object?> e, {String lang = 'en'}) =>
      record(
        1,
        items: [
          item(
            '001-overview',
            edits: [e],
            result: {
              'so': lang == 'so' ? 'corrected' : 'ok',
              'ar': lang == 'ar' ? 'corrected' : 'ok',
              'en': lang == 'en' ? 'corrected' : 'ok',
              'crossLanguage': 'consistent',
            },
          ),
          item('001-c01'),
          item('001-p01'),
        ],
      );

  test('complete records produce no issues and all documents', () {
    final out = run();
    expect(out.issues, isEmpty, reason: out.issues.join('\n'));
    expect(out.documents.keys, contains('LANGUAGE_CORRECTIONS_LOG.md'));
    expect(out.documents.keys, contains('reports/proofreading/114.md'));
    expect(out.total.items, 342);
  });

  test('missing record and missing item are reported', () {
    final out = buildProofreading(
      surahFiles: {for (final e in surahs.entries) e.key: enc(e.value)},
      proofFiles: {
        for (var n = 2; n <= 114; n++) n: enc(record(n)),
        1: enc(record(1, items: [item('001-overview')])),
      },
    );
    expect(out.issues.map((i) => i.message), contains('no item for 001-c01'));
    final missing = Map.of(surahs.map((k, v) => MapEntry(k, enc(v))));
    final none = buildProofreading(surahFiles: missing, proofFiles: const {});
    expect(
      none.issues.where((i) => i.message == 'no proofreading record'),
      hasLength(114),
    );
  });

  test('the reviewer must be declared as AI, not a human', () {
    final out = run(override: {1: record(1, reviewer: 'Editor')});
    expect(out.issues.any((i) => i.message.contains('AI')), isTrue);
  });

  test('AI may not set a status above corrected or any human track', () {
    for (final over in [
      {'so': 'language_reviewed'},
      {'ar': 'approved'},
      {'languageReview': 'corrected'},
      {'meaningReview': 'meaning_reviewed'},
    ]) {
      final out = run(override: {1: record(1, st: status(over))});
      expect(
        out.issues.any((i) => i.message.contains('human reviewer')),
        isTrue,
        reason: '$over',
      );
    }
    final bad = run(
      override: {
        1: record(1, st: status({'en': 'done'})),
      },
    );
    expect(bad.issues.any((i) => i.message.contains('invalid status')), isTrue);
  });

  test('a human status needs a real reviewer entry', () {
    final r = record(1, st: status({'languageReview': 'language_reviewed'}))
      ..['humanReview'] = {
        'languageReview': {'reviewerId': 'R-01', 'date': '2027-01-05'},
      };
    expect(run(override: {1: r}).issues, isEmpty);
  });

  test('an edit must end at the current text', () {
    final s = surahs[1]!;
    final current = overviewText(s)['en']! as String;
    expect(run(override: {1: withEdit(edit(after: current))}).issues, isEmpty);
    final stale = run(override: {1: withEdit(edit(after: 'PLACEHOLDER x'))});
    expect(stale.issues.any((i) => i.message.contains('current text')), isTrue);
  });

  test('edits in one field must form a chain', () {
    final current = overviewText(surahs[1]!)['en']! as String;
    final r = withEdit(edit(after: 'PLACEHOLDER mid'));
    final items = (r['items']! as List).cast<Map<String, Object?>>();
    (items.first['edits']! as List).add(
      edit(before: 'PLACEHOLDER other', after: current),
    );
    final out = run(override: {1: r});
    expect(out.issues.any((i) => i.message.contains('continue')), isTrue);
  });

  test('results must agree with edits and findings', () {
    final current = overviewText(surahs[1]!)['en']! as String;
    final r = withEdit(edit(after: current));
    final items = (r['items']! as List).cast<Map<String, Object?>>();
    (items.first['result']! as Map)['en'] = 'ok';
    expect(
      run(override: {1: r}).issues.any((i) => i.message.contains('edits say')),
      isTrue,
    );
    final f = record(
      1,
      items: [
        item(
          '001-overview',
          findings: [
            {'kind': 'semantic', 'language': 'so', 'note': 'PLACEHOLDER'},
          ],
        ),
        item('001-c01'),
        item('001-p01'),
      ],
    );
    expect(
      run(override: {1: f}).issues.any((i) => i.message.contains('findings')),
      isTrue,
    );
  });

  test('baselines restore the pre-proofreading Arabic for the audit hash', () {
    final s = surahs[1]!;
    final before = canonicalHash(s);
    final original = overviewText(s)['ar']! as String;
    final edited = jsonDecode(enc(s)) as Map<String, Object?>;
    overviewText(edited)['ar'] = 'مؤقت معدل';
    expect(canonicalHash(edited), isNot(before));
    final r = withEdit(
      edit(language: 'ar', before: original, after: 'مؤقت معدل'),
      lang: 'ar',
    );
    final baselines = proofBaselines([enc(r)]);
    expect(canonicalHash(revertProofreading(edited, baselines, 'ar')), before);
  });

  test('Phase 13 records claim no human review', () {
    for (var n = 1; n <= 114; n++) {
      final f = File(
        'content/proofreading/${n.toString().padLeft(3, '0')}.json',
      );
      if (!f.existsSync()) continue;
      final r = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
      expect(r.containsKey('humanReview'), isFalse, reason: '$n');
      final st = r['status']! as Map;
      expect(st['languageReview'], 'pending', reason: '$n');
      expect(st['meaningReview'], 'pending', reason: '$n');
    }
  });

  test('the real proofreading records are complete and documents current', () {
    final result = Process.runSync('dart', [
      'run',
      'scripts/proofreading.dart',
      '--check',
    ], runInShell: true);
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
  });
}
