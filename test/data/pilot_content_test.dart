import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/teaching.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

/// Phase 9 pilot drafts (Surahs 1, 2, 103, 112): structure, honesty of the
/// review record, and release gating. These tests cannot judge religious
/// accuracy; that needs the human review in PILOT_REVIEW_MATRIX.md.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, Object?> raw(int n) => jsonDecode(
    File('assets/data/surahs/${n.toString().padLeft(3, '0')}.json')
        .readAsStringSync(),
  ) as Map<String, Object?>;

  Surah parse(int n) => Surah.fromJson(raw(n), '$n');

  // Phase 9 pilot (1, 2, 103, 112) and Batch 10.1–10.11 drafts (3–114).
  const counts = {
    1: (6, 3),
    2: (10, 10),
    3: (10, 10),
    4: (10, 10),
    5: (8, 7),
    6: (8, 10),
    7: (10, 8),
    8: (6, 9),
    9: (9, 4),
    10: (7, 6),
    11: (6, 6),
    12: (6, 4),
    13: (4, 3),
    14: (5, 3),
    15: (2, 2),
    16: (7, 4),
    17: (6, 8),
    18: (4, 5),
    19: (3, 2),
    20: (5, 3),
    21: (6, 4),
    22: (8, 5),
    23: (8, 6),
    24: (8, 6),
    25: (7, 5),
    26: (6, 6),
    27: (6, 5),
    28: (6, 5),
    29: (7, 5),
    30: (6, 5),
    31: (8, 6),
    32: (4, 5),
    33: (10, 7),
    34: (5, 6),
    35: (7, 5),
    36: (5, 6),
    37: (6, 4),
    38: (4, 5),
    39: (6, 6),
    40: (6, 5),
    41: (6, 6),
    42: (6, 4),
    43: (5, 6),
    44: (3, 3),
    45: (4, 4),
    46: (5, 4),
    47: (6, 5),
    48: (4, 3),
    49: (8, 9),
    50: (6, 3),
    51: (6, 2),
    52: (3, 2),
    53: (3, 3),
    54: (1, 3),
    55: (4, 1),
    56: (4, 2),
    57: (5, 4),
    58: (5, 5),
    59: (5, 3),
    60: (3, 4),
    61: (3, 3),
    62: (3, 3),
    63: (2, 3),
    64: (6, 3),
    65: (4, 3),
    66: (3, 1),
    67: (5, 2),
    68: (3, 3),
    69: (3, 3),
    70: (7, 2),
    71: (5, 2),
    72: (3, 4),
    73: (6, 1),
    74: (5, 3),
    75: (2, 3),
    76: (5, 2),
    77: (2, 1),
    78: (1, 1),
    79: (2, 1),
    80: (3, 1),
    81: (2, 1),
    82: (3, 2),
    83: (1, 3),
    84: (2, 2),
    85: (1, 1),
    86: (2, 1),
    87: (4, 1),
    88: (2, 1),
    89: (2, 3),
    90: (4, 1),
    91: (1, 2),
    92: (2, 1),
    93: (1, 2),
    94: (2, 1),
    95: (1, 1),
    96: (3, 2),
    97: (2, 1),
    98: (2, 1),
    99: (2, 1),
    100: (1, 1),
    101: (1, 1),
    102: (1, 1),
    104: (1, 2),
    105: (1, 1),
    106: (1, 1),
    107: (2, 4),
    108: (1, 1),
    109: (1, 1),
    110: (1, 1),
    111: (1, 1),
    113: (1, 1),
    114: (2, 1),
    103: (4, 1),
    112: (2, 2),
  };

  for (final n in counts.keys) {
    group('Surah $n draft', () {
      test('is a draft with an honest, empty review record', () {
        final s = parse(n);
        final v = s.verification;
        expect(s.status, VerificationStatus.draft);
        expect(v.aiAssisted, isTrue);
        expect(v.reviewedBy, isNull);
        expect(v.reviewedAt, isNull);
        expect(v.approvedContentVersion, isNull);
        expect(v.approvedContentHash, isNull);
        expect(v.history, isEmpty, reason: 'no review has taken place');
        for (final t in v.translations.values) {
          expect(
            t.status,
            TranslationStatus.translated,
            reason: 'translations are unreviewed AI-assisted text',
          );
          expect(t.aiAssisted, isTrue);
        }
        for (final t in s.teachings) {
          expect(t.status, VerificationStatus.draft, reason: t.id);
          for (final r in t.references) {
            expect(r.status, VerificationStatus.draft, reason: t.id);
          }
        }
      });

      test('has the drafted number of items, all three languages', () {
        final s = parse(n);
        expect((s.commands.length, s.prohibitions.length), counts[n]);
        expect(s.overview.text.isComplete, isTrue);
        for (final t in s.teachings) {
          expect(t.title.isComplete, isTrue, reason: t.id);
          expect(t.explanation.isComplete, isTrue, reason: t.id);
        }
      });

      test('every item and the overview cite approved, traceable sources', () {
        final s = parse(n);
        const approved = {'saadi', 'ibn-kathir', 'muyassar', 'mukhtasar'};
        final refs = [
          ...s.overview.references,
          for (final t in s.teachings) ...t.references,
        ];
        expect(s.overview.references, isNotEmpty);
        for (final t in s.teachings) {
          expect(t.references, isNotEmpty, reason: t.id);
        }
        for (final r in refs) {
          expect(approved, contains(r.sourceId));
          expect(r.surah, n);
          // Tafsir copies were downloaded per batch: 10.2–10.11 (11–114) on
          // 12-18; pilot and 10.1 references on 12-02, except references the
          // Phase 11 audit added (12-18).
          final batch = n >= 11 && n != 103 && n != 112;
          expect(
            r.digitalReference,
            batch
                // 094-p01 and 097-p01 were read on 2026-12-24.
                ? matches(
                    {94, 97}.contains(n)
                        ? r'accessed 2026-12-(18|24)\)$'
                        : r'accessed 2026-12-18\)$',
                  )
                : anyOf(
                    contains('accessed 2026-12-02'),
                    contains('accessed 2026-12-18'),
                  ),
          );
          // Never a guessed printed location.
          expect(r.location?.isEmpty ?? true, isTrue);
        }
      });

      test('flagged items name at least two different sources', () {
        for (final t in parse(n).teachings) {
          if (t.reviewFlags.contains(ReviewFlag.legalRuling) ||
              t.reviewFlags.contains(ReviewFlag.disputed)) {
            expect(
              t.references.map((r) => r.sourceId).toSet().length,
              greaterThanOrEqualTo(2),
              reason: t.id,
            );
          }
        }
      });

      test('contains no placeholder markers', () {
        final text = jsonEncode([
          raw(n)['overview'],
          raw(n)['commands'],
          raw(n)['prohibitions'],
        ]);
        expect(ContentValidator.isLabelledPlaceholder(text), isFalse);
      });
    });
  }

  test('classification follows the pilot research', () {
    bool anyExplicit(int n) => parse(n).teachings.any((t) => t.type.isExplicit);
    // Al-Fatihah: verse 6 is a supplication, not a command to people.
    expect(anyExplicit(1), isFalse);
    // Al-'Asr: descriptive verses only.
    expect(anyExplicit(103), isFalse);
    // Al-Ikhlas: one explicit command (verse 1); its negations are
    // derived warnings, never explicit prohibitions.
    final ikhlas = parse(112);
    expect(ikhlas.commands.first.type, TeachingType.explicitCommand);
    expect(ikhlas.prohibitions.map((t) => t.type).toSet(), {
      TeachingType.derivedWarning,
    });
  });

  test('release gating refuses every pilot draft', () async {
    final strict = JsonSurahRepository(
      service: LocalJsonService(),
      allowsUnverified: false,
    );
    for (final n in counts.keys) {
      expect(await strict.isAvailable(n), isFalse, reason: '$n');
      await expectLater(
        strict.surah(n),
        throwsA(isA<ContentUnverifiedException>()),
      );
    }
  });
}
