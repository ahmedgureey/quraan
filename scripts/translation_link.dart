// Links a language's text to the Arabic content it was translated from or
// checked against (DATA_MODEL.md §5.1): sets the translation record to
// `translated` with the current `contentVersion` and `canonicalHash`.
//
// Run it ONLY after the text in that language was actually translated or
// re-checked against the current Arabic (TRANSLATION_REVIEW_GUIDELINES.md
// §6). It is the translator's step, never a review: it refuses to touch a
// language a person has reviewed (language_reviewed and above), and it never
// writes review history.
//
//   dart run scripts/translation_link.dart --languages so,en 1-114
//   dart run scripts/translation_link.dart --list      # stale links only
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/validators/content_hash.dart';

const _dir = 'assets/data/surahs';
const _languages = {'so', 'ar', 'en'};

void main(List<String> args) {
  final files = [
    for (var n = 1; n <= 114; n++)
      File('$_dir/${n.toString().padLeft(3, '0')}.json'),
  ];
  if (args.contains('--list')) {
    var stale = 0;
    for (final f in files) {
      final json = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
      final hash = canonicalHash(json);
      final t = _translations(json);
      for (final l in _languages) {
        final rec = t[l]! as Map<String, Object?>;
        if (rec['status'] != 'not_translated' && rec['sourceHash'] != hash) {
          stale++;
          stdout.writeln('${f.path} $l: ${rec['status']} (Arabic changed)');
        }
      }
    }
    stdout.writeln('$stale stale translation link(s)');
    exitCode = stale == 0 ? 0 : 1;
    return;
  }

  final langIndex = args.indexOf('--languages');
  if (langIndex < 0 || langIndex + 2 > args.length - 1 + 1) {
    stderr.writeln(
      'usage: dart run scripts/translation_link.dart --languages so,en <from>-<to>',
    );
    exitCode = 64;
    return;
  }
  final langs = args[langIndex + 1].split(',');
  if (!langs.every(_languages.contains)) {
    stderr.writeln('languages must be from $_languages');
    exitCode = 64;
    return;
  }
  final range = args.where((a) => RegExp(r'^\d+(-\d+)?$').hasMatch(a)).single;
  final parts = range.split('-').map(int.parse).toList();
  final from = parts.first, to = parts.last;

  const enc = JsonEncoder.withIndent('  ');
  var changed = 0;
  for (var n = from; n <= to; n++) {
    final f = files[n - 1];
    final json = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
    final hash = canonicalHash(json);
    final version = json['contentVersion']! as int;
    final t = _translations(json);
    var touched = false;
    for (final l in langs) {
      final rec = t[l]! as Map<String, Object?>;
      final status = TranslationStatus.byJson[rec['status']];
      if (status == null || status.isHumanReviewed) {
        stderr.writeln(
          '${f.path} $l: ${rec['status']} was set by a reviewer; not changed',
        );
        exitCode = 1;
        continue;
      }
      final next = {
        'status': 'translated',
        'aiAssisted': rec['aiAssisted'] ?? false,
        'sourceContentVersion': version,
        'sourceHash': hash,
      };
      if (jsonEncode(next) != jsonEncode(rec)) {
        t[l] = next;
        touched = true;
      }
    }
    if (touched) {
      f.writeAsStringSync('${enc.convert(json)}\n');
      changed++;
    }
  }
  stdout.writeln('Linked ${langs.join(', ')} in $changed file(s)');
}

Map<String, Object?> _translations(Map<String, Object?> json) =>
    (json['verification']! as Map<String, Object?>)['translations']!
        as Map<String, Object?>;
