import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/validators/translation_review.dart';

import 'fixtures.dart';

/// Phase 12: the cross-language review records and the documents generated
/// from them (TRANSLATION_VERIFICATION_MATRIX.md, TRANSLATION_ISSUES_LOG.md).
/// All data is fictional.
void main() {
  Map<String, Object?> item(
    String claimId, {
    Map<String, Object?>? result,
    List<Map<String, Object?>> issues = const [],
  }) => {
    'claimId': claimId,
    'unresolvedReligious': false,
    'result': result ?? {'so': 'equivalent', 'en': 'equivalent', 'ar': 'ok'},
    'issues': issues,
  };

  Map<String, Object?> record(
    int n, {
    String reviewer = 'AI-assisted translation review; not a human review',
    List<Map<String, Object?>>? items,
  }) {
    final id = n.toString().padLeft(3, '0');
    return {
      'surah': n,
      'reviewDate': '2026-12-18',
      'reviewer': reviewer,
      'sourceLanguage': 'ar',
      'items':
          items ??
          [
            for (final c in ['overview', 'c01', 'p01']) item('$id-$c'),
          ],
      'surahNotes': <Object>[],
    };
  }

  final surahs = {
    for (var n = 1; n <= 114; n++)
      n: surah(number: n, status: 'draft', text: 'PLACEHOLDER $n'),
  };

  TranslationOutput run({
    Map<int, Map<String, Object?>> override = const {},
    Map<int, Map<String, Object?>> surahOverride = const {},
    String? glossary,
  }) => buildTranslationReview(
    surahFiles: {
      for (final e in surahs.entries)
        e.key: enc(surahOverride[e.key] ?? e.value),
    },
    reviewFiles: {
      for (var n = 1; n <= 114; n++) n: enc(override[n] ?? record(n)),
    },
    glossary: glossary,
  );

  Map<String, Object?> fixedIssue({
    String before = 'PLACEHOLDER old',
    required String after,
  }) => {
    'language': 'en',
    'field': 'text',
    'types': ['mistranslation'],
    'severity': 'major',
    'status': 'fixed',
    'before': before,
    'after': after,
    'note': 'PLACEHOLDER note',
  };

  test('complete records produce no issues and all documents', () {
    final out = run();
    expect(out.issues, isEmpty, reason: out.issues.join('\n'));
    expect(out.total.items, 114 * 3);
    expect(
      out.documents.keys,
      containsAll([
        'TRANSLATION_VERIFICATION_MATRIX.md',
        'TRANSLATION_ISSUES_LOG.md',
        'reports/translation/001.md',
        'reports/translation/114.md',
      ]),
    );
    expect(
      out.documents['TRANSLATION_VERIFICATION_MATRIX.md'],
      contains('not a human review'),
    );
  });

  test('a missing claim item is reported', () {
    final out = run(
      override: {
        5: record(5, items: [item('005-overview'), item('005-c01')]),
      },
    );
    expect(
      out.issues.map((i) => i.message),
      contains('no review item for 005-p01'),
    );
  });

  test('the reviewer must be declared as AI, not a human', () {
    final out = run(override: {7: record(7, reviewer: 'R-02 language review')});
    expect(out.issues, isNotEmpty);
  });

  test('a fixed issue must match the current text', () {
    final current = surahs[3]!;
    final text =
        ((current['overview']! as Map)['text']! as Map)['en']! as String;
    final ok = run(
      override: {
        3: record(
          3,
          items: [
            item(
              '003-overview',
              result: {'so': 'equivalent', 'en': 'corrected', 'ar': 'ok'},
              issues: [fixedIssue(after: text)],
            ),
            item('003-c01'),
            item('003-p01'),
          ],
        ),
      },
    );
    expect(ok.issues, isEmpty, reason: ok.issues.join('\n'));
    final stale = run(
      override: {
        3: record(
          3,
          items: [
            item(
              '003-overview',
              result: {'so': 'equivalent', 'en': 'corrected', 'ar': 'ok'},
              issues: [fixedIssue(after: 'PLACEHOLDER other')],
            ),
            item('003-c01'),
            item('003-p01'),
          ],
        ),
      },
    );
    expect(
      stale.issues.map((i) => i.message).join(),
      contains('text changed after the review'),
    );
  });

  test('result must agree with the issues', () {
    final out = run(
      override: {
        4: record(
          4,
          items: [
            item(
              '004-overview',
              issues: [
                {
                  'language': 'so',
                  'field': 'text',
                  'types': ['grammar'],
                  'severity': 'minor',
                  'status': 'open',
                  'note': 'PLACEHOLDER',
                },
              ],
            ),
            item('004-c01'),
            item('004-p01'),
          ],
        ),
      },
    );
    expect(
      out.issues.map((i) => i.message),
      contains('result.so is equivalent but its issues say open'),
    );
  });

  test(
    'Arabic meaning problems may not be fixed by the translation review',
    () {
      final out = run(
        override: {
          2: record(
            2,
            items: [
              item(
                '002-overview',
                result: {
                  'so': 'equivalent',
                  'en': 'equivalent',
                  'ar': 'corrected',
                },
                issues: [
                  {
                    ...fixedIssue(after: 'مؤقت'),
                    'language': 'ar',
                    'types': ['added_interpretation'],
                  },
                ],
              ),
              item('002-c01'),
              item('002-p01'),
            ],
          ),
        },
      );
      expect(
        out.issues.map((i) => i.message).join(),
        contains('meaning problems stay open'),
      );
    },
  );

  test('glossary forms to avoid are listed', () {
    final s = surah(number: 9, status: 'draft', text: 'PLACEHOLDER zakat');
    final out = run(
      surahOverride: {9: s},
      glossary: jsonEncode({
        'terms': [
          {
            'id': 'T03',
            'so': 'sakada',
            'en': 'zakah',
            'avoid': {
              'so': <String>[],
              'en': ['zakat'],
            },
          },
        ],
      }),
    );
    expect(out.perSurah[9]!.terminology, greaterThan(0));
    expect(out.documents['TRANSLATION_ISSUES_LOG.md'], contains('"zakat"'));
  });

  test('the real review records are complete and the documents current', () {
    final result = Process.runSync('dart', [
      'run',
      'scripts/translation_review.dart',
      '--check',
    ], runInShell: true);
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
  });

  test('Phase 12 recorded no human translation review', () {
    for (var n = 1; n <= 114; n++) {
      final id = n.toString().padLeft(3, '0');
      final s = jsonDecode(
        File('assets/data/surahs/$id.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final v = s['verification']! as Map<String, Object?>;
      expect(v['history'], isEmpty, reason: id);
      for (final l in ['so', 'ar', 'en']) {
        final t = (v['translations']! as Map)[l]! as Map;
        expect(t['status'], 'translated', reason: '$id $l');
        expect(t['aiAssisted'], isTrue, reason: '$id $l');
      }
    }
  });
}
