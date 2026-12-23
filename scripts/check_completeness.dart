// Shows, for all 114 Surahs, what is missing and what is written but not
// approved. The two are never mixed. Nothing is generated or changed.
//
//   dart run scripts/check_completeness.dart               # summary
//   dart run scripts/check_completeness.dart --details     # every Surah
//   dart run scripts/check_completeness.dart --production  # also requires approval
//
// Exits with code 1 when content is missing (with --production also when
// anything is undecided or unapproved).
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/surah_education.dart';
import 'package:hanuunkaquraanka/data/validators/content_completeness.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'src/content_io.dart';

void main(List<String> args) {
  final root = rootFrom(args);
  final rows = readCompleteness(root);

  stdout.writeln('Content completeness — $root — ${rows.length} Surahs');
  void group(String title, List<String> Function(SurahCompleteness) items) {
    final affected = rows.where((r) => items(r).isNotEmpty).toList();
    stdout.writeln('$title: ${affected.length} of ${rows.length} Surahs');
    final counts = <String, int>{};
    for (final r in affected) {
      for (final item in items(r)) {
        final kind = item.replaceAll(RegExp(r'\d+(-[a-z]\d+)?'), '…');
        counts[kind] = (counts[kind] ?? 0) + 1;
      }
    }
    counts.forEach((kind, n) => stdout.writeln('  $n × $kind'));
    if (!args.contains('--details')) return;
    for (final r in affected) {
      stdout.writeln('  Surah ${r.number}: ${items(r).join('; ')}');
    }
  }

  group('MISSING (must be written)', (r) => r.missing);
  group('UNDECIDED (a reviewer must decide)', (r) => r.undecided);
  group('NOT APPROVED (written, waiting for people)', (r) => r.unapproved);

  final missing = rows.any((r) => r.missing.isNotEmpty);
  final open = rows.any((r) => !r.isComplete || !r.isApproved);
  final failed = args.contains('--production') ? open : missing;
  stdout.writeln(failed ? 'FAILED' : 'PASSED');
  exitCode = failed ? 1 : 0;
}

/// Reads all 114 Surahs. A file that cannot be read counts as missing.
List<SurahCompleteness> readCompleteness(String root) {
  T? read<T>(String path, T Function(Object? json) parse) {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      return parse(jsonDecode(file.readAsStringSync()));
    } on FormatException {
      return null;
    } on ContentException {
      return null;
    } on FileSystemException {
      return null; // not UTF-8
    }
  }

  return [
    for (var n = 1; n <= ContentValidator.surahCount; n++)
      if ('$n'.padLeft(3, '0') case final id)
        checkCompleteness(
          n,
          surah: read('$root/surahs/$id.json', (j) => Surah.fromJson(j, id)),
          education: read(
            '$root/education/$id.json',
            (j) => SurahEducation.fromJson(j, id),
          ),
          proofreading: read(
            'content/proofreading/$id.json',
            (j) => j! as Map<String, Object?>,
          ),
        ),
  ];
}
