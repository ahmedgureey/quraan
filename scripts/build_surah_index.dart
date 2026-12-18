// Builds assets/data/surah_index.json (114 entries) and creates "pending"
// Surah files for every Surah that has no file yet, from two independent
// metadata sources. Existing Surah files keep their content; only their
// names, revelation type and ayah count are synced to the verified metadata.
//
// Sources (download first; see SURAH_INDEX_REPORT.md §2):
//   Tanzil:     https://tanzil.net/res/text/metadata/quran-data.xml  (CC BY)
//   Quran.com:  https://api.quran.com/api/v4/chapters?language=en
//
//   dart run scripts/build_surah_index.dart <quran-data.xml> <chapters.json>
//
// Refuses to write anything if the two sources disagree on any Surah's
// number, ayah count, Arabic name or Makki/Madani classification.
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/models/content_metadata.dart';

const root = 'assets/data';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'usage: dart run scripts/build_surah_index.dart <tanzil.xml> <chapters.json>',
    );
    exitCode = 64;
    return;
  }
  final tanzil = _readTanzil(args[0]);
  final qurancom = _readQuranCom(args[1]);
  final problems = _crossCheck(tanzil, qurancom);
  if (problems.isNotEmpty) {
    stderr.writeln(
      'Sources disagree; nothing written:\n${problems.join('\n')}',
    );
    exitCode = 1;
    return;
  }

  const enc = JsonEncoder.withIndent('  ');
  final entries = <Map<String, Object?>>[];
  var created = 0;
  var synced = 0;
  for (var n = 1; n <= 114; n++) {
    final t = tanzil[n]!;
    final q = qurancom[n]!;
    final id = n.toString().padLeft(3, '0');
    final names = {
      'so': somaliName(n, q.complex, t.arabic),
      'ar': t.arabic,
      'en': q.simple,
    };
    final revelation = t.type == 'Meccan' ? 'makki' : 'madani';
    final path = 'surahs/$id.json';
    final file = File('$root/$path');

    Map<String, Object?> surah;
    if (file.existsSync()) {
      surah = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      surah
        ..['names'] = names
        ..['revelation'] = revelation
        ..['ayahCount'] = t.ayas;
      synced++;
    } else {
      surah = _pendingSurah(id, n, names, revelation, t.ayas);
      created++;
    }
    file.writeAsStringSync('${enc.convert(surah)}\n');

    entries.add({
      'id': id,
      'number': n,
      'names': names,
      'revelation': revelation,
      'ayahCount': t.ayas,
      'path': path,
      'status': (surah['verification']! as Map)['status'],
      'contentStatus': surah['contentStatus'] ?? 'available',
    });
  }

  File('$root/surah_index.json').writeAsStringSync(
    '${enc.convert({'schemaVersion': kContentSchemaVersion, 'surahs': entries})}\n',
  );
  stdout.writeln(
    'Index: ${entries.length} Surahs · created $created pending files · synced $synced existing files',
  );
}

/// A Surah file with no religious text: empty overview and sections.
Map<String, Object?> _pendingSurah(
  String id,
  int number,
  Map<String, String> names,
  String revelation,
  int ayahCount,
) => {
  'schemaVersion': kContentSchemaVersion,
  'id': id,
  'number': number,
  'names': names,
  'revelation': revelation,
  'ayahCount': ayahCount,
  'contentVersion': 1,
  'contentStatus': 'pending',
  'overview': {
    'text': {'so': null, 'ar': null, 'en': null},
    'references': <Object>[],
  },
  'commands': <Object>[],
  'prohibitions': <Object>[],
  'verification': {
    'status': 'placeholder',
    'aiAssisted': false,
    'reviewedBy': null,
    'reviewedAt': null,
    'translations': {
      for (final l in ['so', 'ar', 'en'])
        l: {'status': 'not_translated', 'aiAssisted': false},
    },
  },
};

// ---------------------------------------------------------------------------
// Somali naming convention (SURAH_INDEX_REPORT.md §3). Derived from the
// Quran.com scholarly transliteration (`name_complex`), which marks long
// vowels and the letters Somali writes differently:
//   ā ī ū á → aa ii uu aa   (long vowels doubled, as in Somali)
//   ĥ (ح)   → x             (Somali x, e.g. Raxmaan, Muxammad)
//   ` (ع)   → c             (Somali c, e.g. Cimraan, Casr)
//   ş ţ đ   → s t d         (emphatic letters written plain)
//   initial ' (hamza on alif) dropped: Al-'Ikhlāş → Al-Ikhlaas
//   internal ' (hamza) kept:           Al-Mā'idah → Al-Maa'idah
//   kh, sh, dh, th, gh, q, j kept; assimilated articles kept (An-Naas)
//   names ending in ة end in -ah (Al-Mujaadilah)
//   spaces become hyphens (Aali-Cimraan)
// Proposed spellings: a native Somali speaker must review them (Phase 7).
// ---------------------------------------------------------------------------

/// Corrections where the source transliteration is incomplete.
const Map<int, String> somaliOverrides = {
  // name_complex "Al-'Anbyā" omits the i of الأنبياء (al-anbiyāʾ).
  21: 'Al-Anbiyaa',
};

String somaliName(int number, String complex, String arabic) {
  final override = somaliOverrides[number];
  if (override != null) return override;

  String convertSegment(String seg) {
    var s = seg;
    if (s.startsWith("'")) s = s.substring(1); // initial hamza
    // Initial ʿayn: `Imrān → Cimraan (the following letter becomes lower case).
    if (s.startsWith('`') && s.length > 1) {
      s = 'C${s[1].toLowerCase()}${s.substring(2)}';
    }
    s = s.replaceAll('`', 'c');
    // Short a + alif maqṣūra (Shūraá, Đuĥaá) is one long vowel, not three a's.
    s = s.replaceAll('aá', 'á');
    const map = {
      'ā': 'aa',
      'ī': 'ii',
      'ū': 'uu',
      'á': 'aa',
      'Ā': 'Aa',
      'Ī': 'Ii',
      'Ū': 'Uu',
      'ĥ': 'x',
      'Ĥ': 'X',
      'ş': 's',
      'Ş': 'S',
      'ţ': 't',
      'Ţ': 'T',
      'đ': 'd',
      'Đ': 'D',
    };
    final out = StringBuffer();
    for (final ch in s.split('')) {
      out.write(map[ch] ?? ch);
    }
    final word = out.toString();
    return word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);
  }

  var name = complex.split(RegExp(r'[ -]')).map(convertSegment).join('-');
  if (arabic.endsWith('ة') && !name.endsWith('h')) name = '${name}h';
  return name;
}

// ---------------------------------------------------------------------------

typedef _Tanzil = ({int ayas, String arabic, String type});
typedef _QuranCom = ({
  String simple,
  String complex,
  String arabic,
  int ayas,
  String place,
});

Map<int, _Tanzil> _readTanzil(String path) {
  final xml = File(path).readAsStringSync();
  final re = RegExp(
    r'<sura index="(\d+)" ayas="(\d+)" start="\d+" name="([^"]+)" tname="[^"]+" ename="[^"]+" type="(\w+)"',
  );
  return {
    for (final m in re.allMatches(xml))
      int.parse(m[1]!): (ayas: int.parse(m[2]!), arabic: m[3]!, type: m[4]!),
  };
}

Map<int, _QuranCom> _readQuranCom(String path) {
  final json =
      jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
  return {
    for (final c in (json['chapters']! as List).cast<Map<String, Object?>>())
      c['id']! as int: (
        simple: c['name_simple']! as String,
        complex: c['name_complex']! as String,
        arabic: c['name_arabic']! as String,
        ayas: c['verses_count']! as int,
        place: c['revelation_place']! as String,
      ),
  };
}

List<String> _crossCheck(Map<int, _Tanzil> t, Map<int, _QuranCom> q) {
  String norm(String s) => s.replaceAll(RegExp('[ً-ٰٟـ]'), '').trim();
  final problems = <String>[
    if (t.length != 114) 'Tanzil has ${t.length} Surahs',
    if (q.length != 114) 'Quran.com has ${q.length} Surahs',
  ];
  var total = 0;
  for (var n = 1; n <= 114; n++) {
    final a = t[n];
    final b = q[n];
    if (a == null || b == null) {
      problems.add('Surah $n missing from a source');
      continue;
    }
    total += a.ayas;
    if (a.ayas != b.ayas) problems.add('$n: ayah count ${a.ayas} vs ${b.ayas}');
    if (norm(a.arabic) != norm(b.arabic)) {
      problems.add('$n: Arabic name differs');
    }
    final place = a.type == 'Meccan' ? 'makkah' : 'madinah';
    if (place != b.place) problems.add('$n: revelation type differs');
  }
  if (total != 6236) problems.add('ayah total is $total, not 6236');
  return problems;
}
