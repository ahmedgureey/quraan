// DEVELOPMENT RESEARCH TOOL — not part of the app (never imported by lib/).
// Downloads the Arabic text of the four approved Tafsir works for the given
// Surahs into plain-text files, one block per verse (`### S:A`), so a
// researcher can read the actual commentary before drafting
// (CONTENT_VERIFICATION_WORKFLOW.md §4, TAFSIR_SOURCES.md §4a).
//
//   dart run tool/research/fetch_tafsir.dart <surah>...   # e.g. 3 4 5
//
// Output: tool/research/cache/<S>_<source>.txt (git-ignored: the texts are
// third-party works and must not be committed or bundled).
// The app itself stays fully offline; this script runs only on a
// developer's machine during research.
import 'dart:convert';
import 'dart:io';

const _quranCom = {'saadi': 91, 'ibn-kathir': 14, 'muyassar': 16};
const _outDir = 'tool/research/cache';

Future<Object?> _getJson(HttpClient client, String url) async {
  final req = await client.getUrl(Uri.parse(url));
  final res = await req.close();
  if (res.statusCode != 200) {
    throw HttpException('HTTP ${res.statusCode}', uri: Uri.parse(url));
  }
  return jsonDecode(await res.transform(utf8.decoder).join());
}

String _strip(String html) => html
    .replaceAll(RegExp(r'<br\s*/?>|</p>|</h\d>|</div>'), '\n')
    .replaceAll(RegExp('<[^>]+>'), ' ')
    .replaceAll('&nbsp;', ' ')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .replaceAll(RegExp(r'\n\s*\n+'), '\n')
    .trim();

Future<void> main(List<String> args) async {
  final surahs = args.map(int.tryParse).whereType<int>().toList();
  if (surahs.isEmpty || surahs.any((s) => s < 1 || s > 114)) {
    stderr.writeln(
      'usage: dart run tool/research/fetch_tafsir.dart <1-114>...',
    );
    exitCode = 64;
    return;
  }
  Directory(_outDir).createSync(recursive: true);
  final client = HttpClient();
  try {
    for (final s in surahs) {
      for (final e in _quranCom.entries) {
        final buf = StringBuffer();
        int? page = 1;
        while (page != null) {
          final j = await _getJson(
            client,
            'https://api.quran.com/api/v4/tafsirs/${e.value}'
            '/by_chapter/$s?per_page=50&page=$page',
          ) as Map<String, Object?>;
          for (final t
              in (j['tafsirs']! as List).cast<Map<String, Object?>>()) {
            buf
              ..writeln('### ${t['verse_key']}')
              ..writeln(_strip(t['text']! as String));
          }
          page = (j['pagination']! as Map)['next_page'] as int?;
        }
        File('$_outDir/${s}_${e.key}.txt').writeAsStringSync('$buf');
      }
      final m = await _getJson(
        client,
        'https://quranenc.com/api/v1/translation/sura/arabic_mokhtasar/$s',
      ) as Map<String, Object?>;
      final buf = StringBuffer();
      for (final a in (m['result']! as List).cast<Map<String, Object?>>()) {
        buf
          ..writeln('### $s:${a['aya']}')
          ..writeln(_strip(a['translation']! as String));
        if (a['footnotes'] != null) {
          buf.writeln('[footnotes] ${_strip(a['footnotes']! as String)}');
        }
      }
      File('$_outDir/${s}_mukhtasar.txt').writeAsStringSync('$buf');
      stdout.writeln('Surah $s: 4 sources saved to $_outDir');
    }
  } finally {
    client.close();
  }
}
