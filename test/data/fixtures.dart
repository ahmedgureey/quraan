import 'dart:convert';

import 'package:hanuunkaquraanka/data/validators/content_hash.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

/// Builders for in-memory content fixtures. Placeholder text only — never
/// religious content in tests. Reviewer IDs and dates are fictional.

/// Placeholder text per language: Somali and English keep [text] (Somali
/// with a suffix, so the two differ), Arabic is a letter-by-letter
/// transliteration into Arabic script (meaningless, never a real statement),
/// labelled `مؤقت` when [text] is a labelled placeholder.
Map<String, Object?> lt(String text) => {
  'so': '$text so',
  'ar': arabicPlaceholder(text),
  'en': text,
};

String arabicPlaceholder(String text) {
  final b = StringBuffer();
  if (ContentValidator.isLabelledPlaceholder(text)) b.write('مؤقت ');
  for (final c in text.toLowerCase().runes) {
    if (c >= 0x61 && c <= 0x7a) {
      b.writeCharCode(0x0628 + (c - 0x61) % 18);
    } else if (c >= 0x30 && c <= 0x39) {
      b.writeCharCode(0x0660 + c - 0x30);
    } else {
      b.writeCharCode(c);
    }
  }
  return b.toString();
}

Map<String, Object?> ref({
  String sourceId = 'saadi',
  int surah = 1,
  int from = 1,
  int to = 1,
  String status = 'verified',
}) => {
  'sourceId': sourceId,
  'surah': surah,
  'verses': {'from': from, 'to': to},
  'location': {'volume': 1, 'page': 10, 'section': null},
  'edition': null,
  'status': status,
};

Map<String, Object?> teaching(
  String id,
  int order,
  String type, {
  String status = 'verified',
  String text = 'Reviewed test text',
  List<Map<String, Object?>>? verses,
  List<Map<String, Object?>>? references,
  int surah = 1,
  String? nature,
  List<String>? flags,
}) => {
  'id': id,
  'order': order,
  'type': type,
  'title': lt('$text title'),
  'explanation': lt(text),
  'verses':
      verses ??
      [
        {'from': 1, 'to': 1},
      ],
  'references': references ?? [ref(surah: surah)],
  'nature': ?nature,
  'verification': {'status': status, 'flags': ?flags},
};

Map<String, Object?> surah({
  int number = 1,
  int ayahCount = 7,
  String status = 'verified',
  String text = 'Reviewed test text',
  List<Map<String, Object?>>? commands,
  List<Map<String, Object?>>? prohibitions,
  Object? schemaVersion = 2,
  int contentVersion = 1,
  List<String>? emptySections,
}) {
  final id = number.toString().padLeft(3, '0');
  final s = <String, Object?>{
    'schemaVersion': schemaVersion,
    'id': id,
    'number': number,
    'names': {'so': 'Name $number', 'ar': 'اسم $number', 'en': 'Name $number'},
    'revelation': 'makki',
    'ayahCount': ayahCount,
    'contentVersion': contentVersion,
    'emptySections': ?emptySections,
    'overview': {
      'text': lt(text),
      'references': [ref(surah: number)],
    },
    'commands':
        commands ??
        [
          teaching(
            '$id-c01',
            1,
            'explicit_command',
            surah: number,
            status: status,
            text: text,
          ),
        ],
    'prohibitions':
        prohibitions ??
        [
          teaching(
            '$id-p01',
            1,
            'derived_warning',
            surah: number,
            status: status,
            text: text,
          ),
        ],
  };
  s['verification'] = status == 'verified'
      ? approvedRecord(s)
      : {
          'status': status,
          'aiAssisted': false,
          'reviewedBy': null,
          'reviewedAt': null,
          'translations': draftTranslations(s),
        };
  return s;
}

/// A complete, internally consistent approval record for fixture [s]: three
/// language reviews, then the scholar's approval of the current version.
Map<String, Object?> approvedRecord(Map<String, Object?> s) {
  final version = s['contentVersion'];
  return {
    'status': 'verified',
    'aiAssisted': false,
    'reviewedBy': 'R-01',
    'reviewedAt': '2026-12-01',
    'approvedContentVersion': version,
    'approvedContentHash': contentHash(s),
    'translations': {
      for (final l in ['so', 'ar', 'en'])
        l: {
          'status': 'approved',
          'aiAssisted': false,
          'sourceContentVersion': version,
          'sourceHash': canonicalHash(s),
        },
    },
    'history': [
      {
        'date': '2026-11-29',
        'status': 'under_review',
        'reviewerId': 'R-03',
        'role': 'source_checker',
        'contentVersion': version,
      },
      for (final l in ['so', 'ar', 'en'])
        for (final step in [
          'language_reviewed',
          'meaning_reviewed',
          'approved',
        ])
          {
            'date': '2026-11-30',
            'status': step,
            'reviewerId': 'R-02',
            'role': 'language_reviewer',
            'contentVersion': version,
            'language': l,
          },
      {
        'date': '2026-12-01',
        'status': 'verified',
        'reviewerId': 'R-01',
        'role': 'scholar',
        'contentVersion': version,
      },
    ],
  };
}

/// Unreviewed translation records linked to the current Arabic of [s].
Map<String, Object?> draftTranslations(Map<String, Object?> s) => {
  for (final l in ['so', 'ar', 'en'])
    l: {
      'status': 'translated',
      'aiAssisted': false,
      'sourceContentVersion': s['contentVersion'],
      'sourceHash': canonicalHash(s),
    },
};

/// Re-signs a verified fixture after a test edits its content, as a real
/// re-approval would. Use only to build *valid* fixtures.
Map<String, Object?> reapprove(Map<String, Object?> s) =>
    s..['verification'] = approvedRecord(s);

Map<String, Object?> indexEntry(Map<String, Object?> s) => {
  'id': s['id'],
  'number': s['number'],
  'names': s['names'],
  'revelation': s['revelation'],
  'ayahCount': s['ayahCount'],
  'path': 'surahs/${s['id']}.json',
  'status': (s['verification']! as Map)['status'],
};

Map<String, Object?> index(List<Map<String, Object?>> surahs) => {
  'schemaVersion': 2,
  'surahs': [for (final s in surahs) indexEntry(s)],
};

Map<String, Object?> metadata({
  bool withSample = false,
  bool editions = true,
}) => {
  'schemaVersion': 2,
  'contentVersion': 'test',
  'languages': ['so', 'ar', 'en'],
  'numberingStandard': 'hafs',
  'expectedSurahCount': 114,
  'sources': [
    for (final id in ['saadi', 'ibn-kathir', 'muyassar', 'mukhtasar'])
      {
        'id': id,
        'title': lt('Source $id'),
        'author': null,
        'edition': editions ? 'Test edition' : null,
      },
    if (withSample)
      {
        'id': 'sample',
        'placeholder': true,
        'title': lt('Sample source (placeholder)'),
        'author': null,
        'edition': null,
      },
  ],
};

String enc(Object? json) => jsonEncode(json);

/// A pending Surah: index metadata only, no religious text (Phase 6 rule).
/// Since Batch 10.11 no bundled Surah is pending, so tests use this fixture.
Map<String, Object?> pendingSurah({int number = 1}) =>
    surah(number: number, status: 'placeholder', commands: [], prohibitions: [])
      ..['contentStatus'] = 'pending'
      ..['overview'] = {
        'text': {'so': null, 'ar': null, 'en': null},
        'references': <Object>[],
      };

/// Index fixture that also carries `contentStatus`.
Map<String, Object?> indexWithStatus(List<Map<String, Object?>> surahs) => {
  'schemaVersion': 2,
  'surahs': [
    for (final s in surahs)
      {...indexEntry(s), 'contentStatus': s['contentStatus'] ?? 'available'},
  ],
};
