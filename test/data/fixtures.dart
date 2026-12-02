import 'dart:convert';

/// Builders for in-memory content fixtures. Placeholder text only — never
/// religious content in tests.

Map<String, Object?> lt(String text) => {'so': text, 'ar': text, 'en': text};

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
  'verification': {'status': status},
};

Map<String, Object?> surah({
  int number = 1,
  int ayahCount = 7,
  String status = 'verified',
  String text = 'Reviewed test text',
  List<Map<String, Object?>>? commands,
  List<Map<String, Object?>>? prohibitions,
  Object? schemaVersion = 1,
}) {
  final id = number.toString().padLeft(3, '0');
  return {
    'schemaVersion': schemaVersion,
    'id': id,
    'number': number,
    'names': {'so': 'Name $number', 'ar': 'اسم $number', 'en': 'Name $number'},
    'revelation': 'makki',
    'ayahCount': ayahCount,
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
    'verification': {
      'status': status,
      'aiAssisted': false,
      'reviewedBy': status == 'verified' ? 'R-01' : null,
      'reviewedAt': status == 'verified' ? '2026-12-01' : null,
      'translations': {'so': status, 'ar': status, 'en': status},
    },
  };
}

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
  'schemaVersion': 1,
  'surahs': [for (final s in surahs) indexEntry(s)],
};

Map<String, Object?> metadata({
  bool withSample = false,
  bool editions = true,
}) => {
  'schemaVersion': 1,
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
