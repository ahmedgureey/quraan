// DEVELOPMENT RESEARCH TOOL — not part of the app (Phase 11 audit).
// Prints every claim of one Surah (overview and teachings) next to the
// cached Tafsir entries its references cite, so an auditor reads the actual
// source text for each reference. Needs tool/research/cache (fetch_tafsir.dart).
//
//   dart run tool/research/audit_packet.dart <surah> [perVerseChars] [perRefChars]
//   dart run tool/research/audit_packet.dart 2 700 2500
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: audit_packet.dart <surah> [perVerse] [perRef]');
    exitCode = 64;
    return;
  }
  final n = int.parse(args[0]);
  final perVerse = args.length > 1 ? int.parse(args[1]) : 700;
  final perRef = args.length > 2 ? int.parse(args[2]) : 2500;
  final id = n.toString().padLeft(3, '0');
  final s = jsonDecode(
    File('assets/data/surahs/$id.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final cache = <String, Map<int, String>>{};
  Map<int, String> blocks(String src, int surah) => cache.putIfAbsent(
    '$surah/$src',
    () => _load('tool/research/cache/${surah}_$src.txt', surah),
  );

  final names = s['names'] as Map<String, dynamic>;
  stdout.writeln(
    '##### Surah $n ${names['en']} (${names['ar']}), '
    '${s['ayahCount']} verses, contentVersion ${s['contentVersion']}',
  );

  void claim(String claimId, String section, Map<String, dynamic> c) {
    stdout.writeln('\n===== $claimId [$section] =====');
    if (c['type'] != null) {
      final v = c['verification'] as Map<String, dynamic>;
      stdout
        ..writeln(
          'type: ${c['type']}  nature: ${c['nature']}  '
          'flags: ${(v['flags'] as List).join(',')}',
        )
        ..writeln(
          'verses: ${(c['verses'] as List).map((r) => _range(r as Map<dynamic, dynamic>)).join(', ')}',
        )
        ..writeln('TITLE en: ${(c['title'] as Map)['en']}')
        ..writeln('TITLE ar: ${(c['title'] as Map)['ar']}')
        ..writeln('note: ${v['notes']}');
    }
    final text = (c['explanation'] ?? c['text']) as Map<String, dynamic>;
    stdout
      ..writeln('TEXT en: ${text['en']}')
      ..writeln('TEXT ar: ${text['ar']}');
    final refs = c['references'] as List;
    for (var i = 0; i < refs.length; i++) {
      final r = refs[i] as Map<String, dynamic>;
      final src = r['sourceId'] as String;
      final surah = r['surah'] as int;
      final vr = r['verses'] as Map<String, dynamic>;
      final from = vr['from'] as int;
      final to = vr['to'] as int;
      stdout.writeln('--- ref[$i] $src $surah:${_range(vr)}');
      final b = blocks(src, surah);
      if (b.isEmpty) {
        stdout.writeln('    (SOURCE FILE NOT AVAILABLE in cache)');
        continue;
      }
      final out = StringBuffer();
      for (var a = from; a <= to && out.length < perRef; a++) {
        final t = b[a];
        if (t == null) {
          final prev = [
            for (final k in b.keys)
              if (k < a) k,
          ];
          final p = prev.isEmpty ? null : prev.reduce((x, y) => x > y ? x : y);
          out.writeln(
            '    [$surah:$a] (no entry; nearest earlier entry is '
            '${p == null ? 'none' : '$surah:$p'}'
            '${p != null && a == from ? ': ${_cut(b[p]!, perVerse)}' : ''})',
          );
          continue;
        }
        if (a > from && t == b[a - 1]) {
          out.writeln('    [$surah:$a] (same text as $surah:${a - 1})');
          continue;
        }
        out.writeln('    [$surah:$a] ${_cut(t, perVerse)}');
      }
      stdout.write(
        out.length > perRef ? '${out.toString().substring(0, perRef)}…\n' : out,
      );
    }
  }

  claim('$id-overview', 'overview', s['overview'] as Map<String, dynamic>);
  for (final section in ['commands', 'prohibitions']) {
    for (final t in s[section] as List) {
      final m = t as Map<String, dynamic>;
      claim(m['id'] as String, section, m);
    }
  }
}

String _range(Map<dynamic, dynamic> r) =>
    r['from'] == r['to'] ? '${r['from']}' : '${r['from']}-${r['to']}';

String _cut(String t, int max) {
  final x = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  return x.length > max ? '${x.substring(0, max)}…' : x;
}

Map<int, String> _load(String path, int surah) {
  final f = File(path);
  if (!f.existsSync()) return {};
  final out = <int, StringBuffer>{};
  StringBuffer? cur;
  for (final line in f.readAsLinesSync()) {
    if (line.startsWith('### ')) {
      final key = line.substring(4).trim().split(':');
      cur = key.length == 2 && int.tryParse(key[0]) == surah
          ? out.putIfAbsent(int.parse(key[1]), StringBuffer.new)
          : null;
    } else {
      cur?.writeln(line);
    }
  }
  return {for (final e in out.entries) e.key: e.value.toString()};
}
