// DEVELOPMENT RESEARCH TOOL — not part of the app (never imported by lib/).
// Helpers for writing AI-assisted DRAFT Surah files in the app schema
// (Phase 10). A batch script in tool/research/drafts/ (git-ignored working
// files) defines one `Draft` per Surah and calls [writeDrafts]. The JSON in
// assets/data/surahs/ is the source of truth once written.
//
// Every reference points at the digital copy actually read
// (TAFSIR_SOURCES.md §4a); `location` stays empty because no printed
// edition was used. Status is always `draft`, `aiAssisted` true, history
// empty: this tool never records a review.
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/models/content_metadata.dart';

const _quranComSlug = {
  'saadi': 'ar-tafseer-al-saddi',
  'ibn-kathir': 'ar-tafsir-ibn-kathir',
  'muyassar': 'ar-tafsir-muyassar',
};
const _sourceName = {
  'saadi': 'Tafsir al-Sa\'di (Arabic), Quran.com',
  'ibn-kathir': 'Tafsir Ibn Kathir (Arabic), Quran.com',
  'muyassar': 'Al-Tafsir al-Muyassar (Arabic), Quran.com',
  'mukhtasar': 'Al-Mukhtasar fi Tafsir al-Quran (Arabic), QuranEnc',
};

/// A reference to the commentary of [src] on verses [from]–[to] of Surah
/// [s], read on [accessed] (YYYY-MM-DD).
Map<String, Object?> ref(
  String src,
  int s,
  int from, {
  int? to,
  required String accessed,
}) {
  final end = to ?? from;
  final url = src == 'mukhtasar'
      ? 'https://quranenc.com/ar/browse/arabic_mokhtasar/$s'
      : 'https://quran.com/$s:$from/tafsirs/${_quranComSlug[src]}';
  final where = from == end ? 'verse $s:$from' : 'verses $s:$from-$end';
  return {
    'sourceId': src,
    'surah': s,
    'verses': {'from': from, 'to': end},
    'location': {'volume': null, 'page': null, 'section': null},
    'edition': null,
    'digitalReference':
        '${_sourceName[src]}: $url ($where; accessed $accessed)',
    'status': 'draft',
  };
}

/// References to al-Mukhtasar, al-Muyassar and al-Sa'di for one passage —
/// the standard set verified for each selected item.
List<Map<String, Object?>> three(
  int s,
  int from, {
  int? to,
  required String accessed,
}) => [
  for (final src in ['mukhtasar', 'muyassar', 'saadi'])
    ref(src, s, from, to: to, accessed: accessed),
];

/// Localized text: Somali, Arabic (canonical), English.
Map<String, Object?> t(String so, String ar, String en) => {
  'so': so,
  'ar': ar,
  'en': en,
};

/// One teaching. [title] and [text] are [so, ar, en]. [note] is prefixed
/// with "AI research note (unreviewed): ".
Map<String, Object?> item(
  String id,
  String type,
  List<String> title,
  List<String> text,
  List<List<int>> verses,
  List<Map<String, Object?>> refs,
  String note, {
  List<String> flags = const [],
  String? nature,
}) => {
  'id': id,
  'order': 0,
  'type': type,
  'nature': nature,
  'title': t(title[0], title[1], title[2]),
  'explanation': t(text[0], text[1], text[2]),
  'verses': [
    for (final v in verses) {'from': v.first, 'to': v.last},
  ],
  'references': refs,
  'verification': {
    'status': 'draft',
    'flags': flags,
    'notes': 'AI research note (unreviewed): $note',
  },
};

typedef Draft = ({
  int number,
  List<String> overview,
  List<Map<String, Object?>> overviewRefs,
  List<Map<String, Object?>> commands,
  List<Map<String, Object?>> prohibitions,
});

/// Writes each draft into `<root>/surahs/NNN.json`, keeping the generated
/// metadata (id, number, names, revelation, ayahCount), then syncs the
/// index statuses.
void writeDrafts(String root, List<Draft> drafts) {
  List<Map<String, Object?>> ordered(List<Map<String, Object?>> items) => [
    for (final (i, it) in items.indexed) {...it, 'order': i + 1},
  ];
  const enc = JsonEncoder.withIndent('  ');
  for (final d in drafts) {
    final id = d.number.toString().padLeft(3, '0');
    final file = File('$root/surahs/$id.json');
    final old = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final out = <String, Object?>{
      'schemaVersion': kContentSchemaVersion,
      'id': old['id'],
      'number': old['number'],
      'names': old['names'],
      'revelation': old['revelation'],
      'ayahCount': old['ayahCount'],
      'contentVersion': 1,
      'contentStatus': 'available',
      'overview': {
        'text': t(d.overview[0], d.overview[1], d.overview[2]),
        'references': d.overviewRefs,
      },
      'commands': ordered(d.commands),
      'prohibitions': ordered(d.prohibitions),
      'verification': {
        'status': 'draft',
        'aiAssisted': true,
        'reviewedBy': null,
        'reviewedAt': null,
        'approvedContentVersion': null,
        'approvedContentHash': null,
        // Stamped with the Arabic source link by translation_link.dart.
        'translations': {
          for (final l in ['so', 'ar', 'en'])
            l: {'status': 'translated', 'aiAssisted': true},
        },
        'history': <Object>[],
      },
    };
    file.writeAsStringSync('${enc.convert(out)}\n');
    stdout.writeln(
      '$id: ${d.commands.length} commands, ${d.prohibitions.length} prohibitions',
    );
  }

  final indexFile = File('$root/surah_index.json');
  final index =
      jsonDecode(indexFile.readAsStringSync()) as Map<String, Object?>;
  for (final e in (index['surahs']! as List).cast<Map<String, Object?>>()) {
    final s = jsonDecode(
      File('$root/${e['path']}').readAsStringSync(),
    ) as Map<String, Object?>;
    e['status'] = (s['verification']! as Map)['status'];
    e['contentStatus'] = s['contentStatus'] ?? 'available';
  }
  indexFile.writeAsStringSync('${enc.convert(index)}\n');
}
