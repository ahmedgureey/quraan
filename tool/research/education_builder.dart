// DEVELOPMENT RESEARCH TOOL — not part of the app (Phase 26).
// Builds assets/data/education/NNN.json from the hand-written sheets in
// content/education/*.txt, always as AI-assisted `draft` with no review
// fields. It refuses a reference whose passage is not in the Tafsir copy
// that was read (tool/research/cache), and Arabic text that repeats four or
// more words of quoted verse wording.
//
//   dart run tool/research/education_builder.dart [surah...]
//   dart run tool/research/education_builder.dart --show <surah>...
//     prints each statement beside the passages it cites, for checking
//
// Sheet format (fields separated by " | ", references after " || "):
//   @93
//   S/P/M so | ar | en                    subject, purpose, message
//   I refs                             references of the introduction
//   T 1-5 so | ar | en || refs            theme
//   L e|i 9,10 so | ar | en || refs       lesson: explicit or inferred
//   C authentic|reported|disputed|weak 1-3 so | ar | en || refs
//   R 94 so | ar | en || refs             related Surah
// refs: "s1-3 k94:1 = topic"; m mukhtasar, y muyassar, s saadi, k ibn-kathir
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/content_hash.dart';

import 'draft_builder.dart' show ref;

const _sources = {
  'm': 'mukhtasar',
  'y': 'muyassar',
  's': 'saadi',
  'k': 'ibn-kathir',
};
final _problems = <String>[];
final _cache = <String, Map<int, String>>{};

Map<int, String> _passages(String source, int surah) =>
    _cache.putIfAbsent('$source$surah', () {
      final blocks = <int, String>{};
      final text = File('tool/research/cache/${surah}_$source.txt')
          .readAsStringSync();
      for (final b in text.split(RegExp('^### ', multiLine: true)).skip(1)) {
        final nl = b.indexOf('\n');
        final key = (nl < 0 ? b : b.substring(0, nl)).trim();
        final body = nl < 0 ? '' : b.substring(nl + 1).trim();
        if (body.isNotEmpty) blocks[int.parse(key.split(':')[1])] = body;
      }
      return blocks;
    });

/// The day the copy that was read was downloaded (`fetch_tafsir.dart`).
String _downloaded(String source, int surah) =>
    File('tool/research/cache/${surah}_$source.txt')
        .lastModifiedSync()
        .toIso8601String()
        .substring(0, 10);

/// A reviewed file is never rebuilt: that would drop the review record.
bool _isReviewed(File file) {
  if (!file.existsSync()) return false;
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  final v = json['verification']! as Map<String, Object?>;
  return v['status'] != 'draft' || (v['history']! as List).isNotEmpty;
}

/// Some copies explain several verses under the first of them.
String? _passage(String source, int surah, int verse) {
  final p = _passages(source, surah);
  for (var v = verse; v > 0; v--) {
    if (p[v] != null) return p[v];
  }
  return null;
}

List<(int, int)> _ranges(String s) => [
  for (final part in s.split(','))
    if (part.split('-') case final b) (int.parse(b.first), int.parse(b.last)),
];

List<Map<String, Object?>> _refs(String s, int surah) {
  final [list, topic] = s.split(' = ');
  return [
    for (final token in list.trim().split(RegExp(r'\s+')))
      _reference(token, surah, topic.trim()),
  ];
}

Map<String, Object?> _reference(String token, int surah, String topic) {
  final m = RegExp(r'^([mysk])(?:(\d+):)?(\d+)(?:-(\d+))?$').firstMatch(token);
  if (m == null) throw FormatException('reference "$token"');
  final source = _sources[m[1]]!;
  final cited = int.parse(m[2] ?? '$surah');
  return {
    ...ref(
      source,
      cited,
      int.parse(m[3]!),
      to: int.parse(m[4] ?? m[3]!),
      accessed: _downloaded(source, cited),
    ),
    'topic': topic,
  };
}

Map<String, Object?> _text(String s) {
  final parts = s.split(' | ');
  if (parts.length != 3) throw FormatException('need so | ar | en', s);
  return {'so': parts[0].trim(), 'ar': parts[1].trim(), 'en': parts[2].trim()};
}

List<String> _words(String s) => s
    .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640\u06D6-\u06ED]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp('[^\u0621-\u064A ]'), ' ')
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .toList();

void _checkOverlap(int surah, Iterable<String> texts) {
  final grams = <String>{};
  for (final src in ['saadi', 'ibn-kathir']) {
    for (final p in _passages(src, surah).values) {
      for (final m in RegExp(r'[({]([^(){}]*)[)}]').allMatches(p)) {
        final w = _words(m[1]!);
        for (var i = 0; i + 4 <= w.length; i++) {
          grams.add(w.sublist(i, i + 4).join(' '));
        }
      }
    }
  }
  for (final t in texts) {
    final w = _words(t);
    for (var i = 0; i + 4 <= w.length; i++) {
      final g = w.sublist(i, i + 4).join(' ');
      if (grams.contains(g)) _problems.add('$surah: verse wording: $g');
    }
  }
}

void main(List<String> args) {
  final show = args.isNotEmpty && args.first == '--show';
  final only = args.skip(show ? 1 : 0).map(int.parse).toSet();
  final sheets =
      Directory('content/education')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.txt'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final seen = <int>{};
  var written = 0;
  for (final sheet in sheets) {
    final blocks = sheet
        .readAsStringSync()
        .replaceAll('\r', '')
        .split(RegExp(r'^@', multiLine: true));
    for (final block in blocks.skip(1)) {
      final lines = block.split('\n').where((l) => l.trim().isNotEmpty);
      final n = int.parse(lines.first.trim());
      if (!seen.add(n)) _problems.add('$n: written twice');
      if (only.isNotEmpty && !only.contains(n)) continue;
      final id = '$n'.padLeft(3, '0');
      final intro = <String, Object?>{};
      final themes = <Object?>[];
      final lessons = <Object?>[];
      final context = <Object?>[];
      final related = <Object?>[];
      for (final line in lines.skip(1)) {
        try {
          final kind = line[0];
          final [body, ...rest] = line.substring(1).trim().split('||');
          List<Object?> refs([String? own]) => _refs(own ?? rest.single, n);
          (String, String) head() {
            final i = body.indexOf(' ');
            return (body.substring(0, i), body.substring(i + 1));
          }

          List<Object?> verses(String s) => [
            for (final (a, b) in _ranges(s)) {'from': a, 'to': b},
          ];
          switch (kind) {
            case 'S':
              intro['subject'] = _text(body);
            case 'P':
              intro['purpose'] = _text(body);
            case 'M':
              intro['message'] = _text(body);
            case 'I':
              intro['references'] = refs(body);
            case 'T':
              final (v, t) = head();
              themes.add({
                'id': '$id-t${'${themes.length + 1}'.padLeft(2, '0')}',
                'text': _text(t),
                'verses': verses(v),
                'references': refs(),
              });
            case 'L':
              final (basis, tail) = head();
              final i = tail.indexOf(' ');
              lessons.add({
                'id': '$id-l${'${lessons.length + 1}'.padLeft(2, '0')}',
                'basis': const {'e': 'explicit', 'i': 'inferred'}[basis]!,
                'text': _text(tail.substring(i + 1)),
                'verses': verses(tail.substring(0, i)),
                'references': refs(),
              });
            case 'C':
              final (grade, tail) = head();
              final i = tail.indexOf(' ');
              context.add({
                'grade': grade,
                'text': _text(tail.substring(i + 1)),
                'verses': verses(tail.substring(0, i)),
                'references': refs(),
              });
            case 'R':
              final (number, t) = head();
              related.add({
                'number': int.parse(number),
                'basis': _text(t),
                'references': refs(),
              });
            default:
              throw FormatException('unknown line "$kind"');
          }
        } on Object catch (e) {
          _problems.add(
            '$n: $e\n    in: ${line.substring(0, line.length.clamp(0, 90))}',
          );
        }
      }
      final json = <String, Object?>{
        'schemaVersion': 1,
        'id': id,
        'number': n,
        'contentVersion': 1,
        'introduction': intro,
        'themes': themes,
        'lessons': lessons,
        'revelationContext': context,
        'relatedSurahs': related,
      };
      _collect(n, json, show: show);
      final hash = canonicalHash(json);
      json['verification'] = {
        'status': 'draft',
        'aiAssisted': true,
        'reviewedBy': null,
        'reviewedAt': null,
        'approvedContentVersion': null,
        'approvedContentHash': null,
        'history': <Object?>[],
        'translations': {
          for (final l in ['so', 'ar', 'en'])
            l: {
              'status': 'translated',
              'aiAssisted': true,
              'sourceContentVersion': 1,
              'sourceHash': hash,
            },
        },
      };
      if (!show && _problems.isEmpty) {
        final file = File('assets/data/education/$id.json');
        if (_isReviewed(file)) {
          _problems.add('$n: has a review record, not rebuilt');
          continue;
        }
        file.writeAsStringSync(
          '${const JsonEncoder.withIndent(' ').convert(json)}\n',
        );
        written++;
      }
    }
  }
  _problems.forEach(stderr.writeln);
  if (!show) stdout.writeln('$written file(s) written');
  if (_problems.isNotEmpty) exitCode = 1;
}

/// Checks every cited passage exists; with [show], prints it.
void _collect(int n, Map<String, Object?> json, {required bool show}) {
  final arabic = <String>[];
  void walk(Object? node) {
    if (node is List) return node.forEach(walk);
    if (node is! Map<String, Object?>) return;
    if (node['ar'] case final String ar) arabic.add(ar);
    if (show && node['references'] != null) {
      final t = node['text'] ?? node['basis'] ?? node['message'];
      stdout.writeln('\n[$n] ${(t as Map?)?['en']}');
    }
    for (final e in node.entries) {
      if (e.key != 'references') {
        walk(e.value);
        continue;
      }
      for (final r in (e.value! as List).cast<Map<String, Object?>>()) {
        final src = r['sourceId']! as String;
        final s = r['surah']! as int;
        final v = r['verses']! as Map;
        final texts = <String>{
          for (var i = v['from'] as int; i <= (v['to'] as int); i++)
            ?_passage(src, s, i),
        };
        if (texts.isEmpty) _problems.add('$n: $src $s:$v not in the copy');
        if (show) {
          final t = texts.join(' ¶ ').replaceAll('\n', ' ');
          stdout.writeln(
            '  $src $s:${v['from']}: '
            '${t.substring(0, t.length.clamp(0, 500))}',
          );
        }
      }
    }
  }

  walk(json);
  _checkOverlap(n, arabic);
}
