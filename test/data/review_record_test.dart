import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/teaching.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'fixtures.dart';

/// Phase 8 rules: versions, approvals, review history, empty sections,
/// teaching nature and cross-check flags. All data is fictional.

ValidationReport check(
  List<Map<String, Object?>> surahs, {
  ValidationMode mode = ValidationMode.development,
}) => ContentValidator(mode).validate(
  ContentFiles(
    metadata: enc(metadata()),
    index: enc(index(surahs)),
    surahFiles: {for (final s in surahs) 'surahs/${s['id']}.json': enc(s)},
  ),
);

void expectCode(ValidationReport r, String code, {bool error = true}) {
  final match = r.issues.where((i) => i.code == code).toList();
  expect(
    match,
    isNotEmpty,
    reason: 'expected $code in:\n${r.issues.join('\n')}',
  );
  expect(
    match.any((i) => i.isError == error),
    isTrue,
    reason: '$code should be ${error ? 'an error' : 'a warning'}',
  );
}

Map<String, Object?> v(Map<String, Object?> s) =>
    s['verification']! as Map<String, Object?>;

List<Map<String, Object?>> history(Map<String, Object?> s) =>
    (v(s)['history']! as List).cast<Map<String, Object?>>();

Map<String, Object?> event({
  String status = 'under_review',
  String role = 'source_checker',
  String reviewerId = 'R-03',
  String date = '2026-11-29',
  int contentVersion = 1,
  String? language,
  List<String>? corrections,
}) => {
  'date': date,
  'status': status,
  'reviewerId': reviewerId,
  'role': role,
  'contentVersion': contentVersion,
  'language': ?language,
  'corrections': ?corrections,
};

Map<String, Object?> draftWith(
  List<Map<String, Object?>> events, {
  String status = 'draft',
}) {
  final s = surah(status: 'draft');
  v(s)
    ..['status'] = status
    ..['history'] = events;
  return s;
}

void main() {
  test('a complete approval record passes, also in production', () {
    final r = check([surah()]);
    expect(r.errors, isEmpty, reason: r.issues.join('\n'));
    // Production adds only collection-level errors for a 1-Surah fixture.
    final p = check([surah()], mode: ValidationMode.production);
    expect(p.errors.map((e) => e.code).toSet(), {
      'INCOMPLETE_COLLECTION',
    }, reason: p.errors.join('\n'));
  });

  group('changes that invalidate an approval', () {
    test('editing approved text without re-review', () {
      final s = surah();
      (s['overview']! as Map)['text'] = lt('Edited test text');
      expectCode(check([s]), 'APPROVAL_INVALIDATED');
    });

    test('changing a verse number without re-review', () {
      final s = surah();
      ((s['commands']! as List).first as Map)['verses'] = [
        {'from': 2, 'to': 2},
      ];
      expectCode(check([s]), 'APPROVAL_INVALIDATED');
    });

    test('bumping the version without a new approval', () {
      final s = surah()..['contentVersion'] = 2;
      final r = check([s]);
      expectCode(r, 'APPROVAL_OUTDATED');
      expectCode(r, 'MISSING_APPROVAL_RECORD');
    });

    test('a translation reviewed for an older version is outdated', () {
      final s = surah(contentVersion: 2);
      history(s).lastWhere(
        (e) => e['language'] == 'so' && e['status'] == 'approved',
      )['contentVersion'] = 1;
      expectCode(check([s]), 'APPROVAL_OUTDATED');
    });

    test('review-status changes alone do not invalidate the approval', () {
      final s = surah();
      ((s['commands']! as List).first as Map)['verification'] = {
        'status': 'verified',
        'notes': 'PLACEHOLDER reviewer note',
      };
      expect(check([s]).errors, isEmpty);
    });
  });

  group('missing approval information', () {
    test('no approved hash/version', () {
      final s = surah();
      v(s).remove('approvedContentHash');
      expectCode(check([s]), 'MISSING_APPROVAL_RECORD');
    });

    test('no scholar entry matching reviewedBy/reviewedAt', () {
      final s = surah();
      v(s)['reviewedAt'] = '2026-12-02';
      expectCode(check([s]), 'MISSING_APPROVAL_RECORD');
    });

    test('approval by a non-scholar role', () {
      final s = surah();
      history(s).last['role'] = 'source_checker';
      expectCode(check([s]), 'MISSING_APPROVAL_RECORD');
    });

    test('no source check for the approved version', () {
      final s = surah();
      history(s).removeAt(0);
      expectCode(check([s]), 'MISSING_SOURCE_CHECK');
    });

    test('verified translation without a review entry', () {
      final s = surah();
      history(s).removeWhere((e) => e['language'] == 'ar');
      expectCode(check([s]), 'MISSING_APPROVAL_RECORD');
    });

    test('the author cannot approve their own version', () {
      final s = surah();
      history(s).insert(
        0,
        event(
          status: 'draft',
          role: 'author',
          reviewerId: 'R-01',
          date: '2026-11-01',
        ),
      );
      expectCode(check([s]), 'SELF_APPROVAL');
    });

    test('approval fields left on unverified content', () {
      final s = surah(status: 'draft');
      v(s)['reviewedBy'] = 'R-01';
      expectCode(check([s]), 'STALE_APPROVAL');
    });
  });

  group('review history', () {
    test('reviewer IDs must be pseudonymous', () {
      final s = draftWith([event(reviewerId: 'Ahmed')], status: 'under_review');
      expectCode(check([s]), 'INVALID_REVIEWER_ID');
    });

    test('dates must be real YYYY-MM-DD dates', () {
      final s = draftWith([event(date: '2026-02-30')], status: 'under_review');
      expectCode(check([s]), 'INVALID_DATE');
    });

    test('history cannot refer to a future content version', () {
      final s = draftWith([event(contentVersion: 3)], status: 'under_review');
      expectCode(check([s]), 'INCONSISTENT_VERSION');
    });

    test('history versions cannot go backwards', () {
      final s = draftWith([
        event(),
        event(contentVersion: 0, date: '2026-11-30'),
      ], status: 'under_review');
      expectCode(check([s]), 'INCONSISTENT_VERSION');
    });

    test('content version must be at least 1', () {
      expectCode(
        check([surah(status: 'draft', contentVersion: 0)]),
        'INCONSISTENT_VERSION',
      );
    });

    test('entries must be in date order', () {
      final s = draftWith([
        event(date: '2026-11-29'),
        event(date: '2026-11-01'),
      ], status: 'under_review');
      expectCode(check([s]), 'HISTORY_ORDER');
    });

    test('status must match the latest review step', () {
      final s = draftWith([event()], status: 'draft');
      expectCode(check([s]), 'STATUS_HISTORY_MISMATCH');
    });

    test('translation status must match its latest step', () {
      final s = draftWith([
        event(
          role: 'language_reviewer',
          status: 'language_reviewed',
          language: 'so',
        ),
      ]);
      expectCode(check([s]), 'STATUS_HISTORY_MISMATCH');
    });

    test('translation steps must name a language', () {
      final s = draftWith([event(role: 'translator')], status: 'under_review');
      expectCode(check([s]), 'INVALID_FIELD');
    });

    test('revision_required must list corrections', () {
      final s = draftWith([
        event(status: 'revision_required', role: 'scholar', reviewerId: 'R-01'),
      ], status: 'revision_required');
      expectCode(check([s]), 'MISSING_CORRECTIONS');
    });

    test('revision_required without any history entry', () {
      expectCode(
        check([draftWith([], status: 'revision_required')]),
        'MISSING_CORRECTIONS',
      );
    });

    test('a recorded revision request with corrections is valid', () {
      final s = draftWith([
        event(),
        event(
          status: 'revision_required',
          role: 'scholar',
          reviewerId: 'R-01',
          date: '2026-11-30',
          corrections: ['PLACEHOLDER correction 1'],
        ),
      ], status: 'revision_required');
      expect(check([s]).errors, isEmpty, reason: check([s]).issues.join('\n'));
    });

    test('unknown reviewer role is rejected', () {
      final s = draftWith([event(role: 'ai')], status: 'under_review');
      expect(check([s]).passed, isFalse);
    });
  });

  group('empty sections', () {
    test('undeclared empty section: warning in draft', () {
      final s = surah(status: 'draft', prohibitions: []);
      expectCode(check([s]), 'EMPTY_SECTION_UNDECLARED', error: false);
    });

    test('undeclared empty section: error when verified', () {
      final s = reapprove(surah(prohibitions: []));
      expectCode(check([s]), 'EMPTY_SECTION_UNDECLARED');
    });

    test('declared empty section in a verified Surah passes', () {
      final s = reapprove(surah(commands: [], emptySections: ['commands']));
      expect(check([s]).errors, isEmpty, reason: check([s]).issues.join('\n'));
    });

    test('declared empty section that has items', () {
      final s = reapprove(surah(emptySections: ['commands']));
      expectCode(check([s]), 'EMPTY_SECTION_CONFLICT');
    });

    test('a Surah may have both sections reviewed-empty (no minimum)', () {
      final s = reapprove(
        surah(
          commands: [],
          prohibitions: [],
          emptySections: ['commands', 'prohibitions'],
        ),
      );
      expect(check([s]).errors, isEmpty, reason: check([s]).issues.join('\n'));
    });

    test('unknown section name is rejected', () {
      final s = surah(status: 'draft', emptySections: ['overview']);
      expectCode(check([s]), 'INVALID_FIELD');
    });
  });

  group('teaching nature and flags', () {
    test('nature must fit the section', () {
      final s = surah(
        status: 'draft',
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            status: 'draft',
            nature: 'prohibition',
          ),
        ],
      );
      expectCode(check([s]), 'INVALID_NATURE');
    });

    test('moral lessons fit either section', () {
      final s = surah(
        status: 'draft',
        prohibitions: [
          teaching(
            '001-p01',
            1,
            'derived_warning',
            status: 'draft',
            nature: 'moral_lesson',
          ),
        ],
      );
      expect(check([s]).has('INVALID_NATURE'), isFalse);
    });

    test('disputed item with one source: warning in draft', () {
      final s = surah(
        status: 'draft',
        commands: [
          teaching(
            '001-c01',
            1,
            'derived_guidance',
            status: 'draft',
            flags: ['disputed'],
          ),
        ],
      );
      expectCode(check([s]), 'CROSS_CHECK_REQUIRED', error: false);
    });

    test('legal ruling with one source: error when verified', () {
      final s = reapprove(
        surah(
          commands: [
            teaching('001-c01', 1, 'explicit_command', flags: ['legal_ruling']),
          ],
        ),
      );
      expectCode(check([s]), 'CROSS_CHECK_REQUIRED');
    });

    test('legal ruling with two different sources passes', () {
      final s = reapprove(
        surah(
          commands: [
            teaching(
              '001-c01',
              1,
              'explicit_command',
              flags: ['legal_ruling'],
              references: [
                ref(),
                ref(sourceId: 'ibn-kathir'),
              ],
            ),
          ],
        ),
      );
      expect(check([s]).errors, isEmpty, reason: check([s]).issues.join('\n'));
    });

    test('unknown flag is rejected', () {
      final s = surah(
        status: 'draft',
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            status: 'draft',
            flags: ['urgent'],
          ),
        ],
      );
      expect(check([s]).passed, isFalse);
    });
  });

  test('pending Surahs may not carry review records or empty sections', () {
    final s = surah(status: 'placeholder', commands: [], prohibitions: [])
      ..['contentStatus'] = 'pending'
      ..['overview'] = {
        'text': {'so': null, 'ar': null, 'en': null},
        'references': <Object>[],
      }
      ..['emptySections'] = ['commands'];
    v(s)['history'] = [event()];
    final idx = index([s]);
    ((idx['surahs']! as List).first as Map)['contentStatus'] = 'pending';
    final r = ContentValidator(ValidationMode.development).validate(
      ContentFiles(
        metadata: enc(metadata()),
        index: enc(idx),
        surahFiles: {'surahs/001.json': enc(s)},
      ),
    );
    expectCode(r, 'PENDING_HAS_CONTENT');
    expectCode(r, 'INVALID_VERIFICATION_STATE');
  });

  test('models parse the new fields', () {
    final raw = surah(
      commands: [
        teaching(
          '001-c01',
          1,
          'explicit_command',
          nature: 'obligation',
          flags: ['context_sensitive'],
        ),
      ],
      prohibitions: [],
      emptySections: ['prohibitions'],
      contentVersion: 3,
    );
    reapprove(raw);
    final s = Surah.fromJson(raw, 'x');
    expect(s.contentVersion, 3);
    expect(s.reviewedEmptySections, {'prohibitions'});
    expect(s.commands.single.nature, TeachingNature.obligation);
    expect(s.commands.single.reviewFlags, {ReviewFlag.contextSensitive});
    expect(s.verification.approvedContentVersion, 3);
    expect(s.verification.approvedContentHash, startsWith('fnv1a64:'));
    expect(s.verification.history.last.role, ReviewerRole.scholar);
    expect(s.verification.history.first.role, ReviewerRole.sourceChecker);
  });

  test('the same teaching title twice in one section is rejected', () {
    final s = surah(
      status: 'draft',
      commands: [
        teaching('001-c01', 1, 'explicit_command', status: 'draft'),
        teaching('001-c02', 2, 'derived_guidance', status: 'draft'),
      ],
    );
    expectCode(check([s]), 'DUPLICATE_TEACHING');
  });

  group('traceable references (Phase 9)', () {
    Map<String, Object?> untraceable() => {
      ...ref(status: 'draft'),
      'location': null,
      'digitalReference': null,
    };

    test('a draft reference with no location or digital copy: warning', () {
      final s = surah(
        status: 'draft',
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            status: 'draft',
            references: [untraceable()],
          ),
        ],
      );
      expectCode(check([s]), 'UNTRACEABLE_REFERENCE', error: false);
    });

    test('an untraceable reference in verified content: error', () {
      final s = reapprove(
        surah(
          commands: [
            teaching(
              '001-c01',
              1,
              'explicit_command',
              references: [
                {...untraceable(), 'status': 'verified'},
              ],
            ),
          ],
        ),
      );
      expectCode(check([s]), 'UNTRACEABLE_REFERENCE');
    });

    test('a digital copy alone makes a reference traceable', () {
      final s = surah(
        status: 'draft',
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            status: 'draft',
            references: [
              {
                ...untraceable(),
                'digitalReference': 'PLACEHOLDER digital copy',
              },
            ],
          ),
        ],
      );
      expect(check([s]).has('UNTRACEABLE_REFERENCE'), isFalse);
    });

    test('a drafted explicit item without any reference: warning', () {
      final s = surah(
        status: 'draft',
        commands: [
          teaching(
            '001-c01',
            1,
            'explicit_command',
            status: 'draft',
            references: [],
          ),
        ],
      );
      expectCode(check([s]), 'MISSING_REFERENCES', error: false);
    });

    test('a drafted overview without any reference: warning', () {
      final s = surah(status: 'draft');
      (s['overview']! as Map)['references'] = <Object>[];
      expectCode(check([s]), 'MISSING_REFERENCES', error: false);
    });
  });
}
