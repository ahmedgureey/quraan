// DEVELOPMENT RESEARCH TOOL — not part of the app (Phase 11 audit).
// Finds Arabic content text that repeats Quranic wording. The verse text is
// taken from the { … } and ( … ) segments that al-Sa'di and Ibn Kathir quote
// in the cached Tafsir (tool/research/cache/{S}_saadi.txt and
// {S}_ibn-kathir.txt); the app never contains it. Phase 12 added Ibn Kathir
// and parentheses: al-Sa'di's braces alone missed many verse runs, because he
// often splits a verse into short quoted pieces. Words are
// compared without diacritics and with common letter variants unified.
//
//   dart run tool/research/verse_overlap.dart [minWords] [surah...]
//
// Prints one line per finding: claim, field, run length, and the shared
// wording (for the auditor only; never copy it into content).
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final min = args.isNotEmpty ? int.parse(args.first) : 4;
  final only = args.skip(1).map(int.parse).toSet();
  final reminders =
      ((jsonDecode(File('assets/data/reminders.json').readAsStringSync())
                  as Map<String, dynamic>)['items']
              as List)
          .cast<Map<String, dynamic>>();
  var total = 0;
  for (var n = 1; n <= 114; n++) {
    if (only.isNotEmpty && !only.contains(n)) continue;
    final id = n.toString().padLeft(3, '0');
    final caches = [
      for (final source in ['saadi', 'ibn-kathir'])
        File('tool/research/cache/${n}_$source.txt'),
    ].where((f) => f.existsSync()).toList();
    if (caches.isEmpty) continue;
    final verses = <List<String>>[
      for (final cache in caches)
        for (final m in RegExp(
          r'[({]([^(){}]*)[)}]',
        ).allMatches(cache.readAsStringSync()))
          words(m[1]!),
    ];
    final grams = <String>{};
    for (final v in verses) {
      for (var i = 0; i + min <= v.length; i++) {
        grams.add(v.sublist(i, i + min).join(' '));
      }
    }
    final s = jsonDecode(
      File('assets/data/surahs/$id.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    void scan(String claim, String field, String? text) {
      if (text == null) return;
      final w = words(text);
      var i = 0;
      while (i + min <= w.length) {
        if (!grams.contains(w.sublist(i, i + min).join(' '))) {
          i++;
          continue;
        }
        var j = i + min;
        while (j < w.length &&
            grams.contains(w.sublist(j - min + 1, j + 1).join(' '))) {
          j++;
        }
        stdout.writeln(
          '$claim\t$field\t${j - i}\t${w.sublist(i, j).join(' ')}',
        );
        total++;
        i = j;
      }
    }

    final ov = s['overview'] as Map<String, dynamic>;
    scan('$id-overview', 'text', (ov['text'] as Map)['ar'] as String?);
    for (final r in reminders) {
      if (!(r['teaching'] as String).startsWith(id)) continue;
      scan(
        'reminder ${r['teaching']}',
        'text',
        (r['text'] as Map)['ar'] as String?,
      );
    }
    for (final section in ['commands', 'prohibitions']) {
      for (final t in (s[section] as List).cast<Map<String, dynamic>>()) {
        scan('${t['id']}', 'title', (t['title'] as Map)['ar'] as String?);
        scan(
          '${t['id']}',
          'explanation',
          (t['explanation'] as Map)['ar'] as String?,
        );
      }
    }
  }
  stderr.writeln('$total finding(s) with ≥ $min shared words');
}

final _diacritics = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');

List<String> words(String text) => text
    .replaceAll(_diacritics, '')
    .replaceAll(RegExp('[إأآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'[^ء-ي\s]'), ' ')
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .toList();
