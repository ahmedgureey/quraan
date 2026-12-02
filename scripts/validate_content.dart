// Validates the bundled content in assets/data.
//
//   dart run scripts/validate_content.dart                # development mode
//   dart run scripts/validate_content.dart --production   # release gate
//   dart run scripts/validate_content.dart --root=path/to/data
//
// Exits with code 1 when any error is found. Structural checks only: it does
// not replace human verification of religious content.
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

void main(List<String> args) {
  final production = args.contains('--production');
  final rootArg = args.where((a) => a.startsWith('--root=')).firstOrNull;
  final root = rootArg?.substring('--root='.length) ?? 'assets/data';

  String? read(String path) {
    final file = File('$root/$path');
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  final surahDir = Directory('$root/surahs');
  final surahFiles = <String, String>{
    if (surahDir.existsSync())
      for (final f in surahDir.listSync().whereType<File>())
        if (f.path.endsWith('.json'))
          'surahs/${f.uri.pathSegments.last}': f.readAsStringSync(),
  };

  final mode = production
      ? ValidationMode.production
      : ValidationMode.development;
  final report = ContentValidator(mode).validate(
    ContentFiles(
      metadata: read('metadata.json'),
      index: read('surah_index.json'),
      surahFiles: surahFiles,
    ),
  );

  stdout.writeln('Content validation — ${mode.name} mode — $root');
  stdout.writeln('Surahs in index: ${report.surahCount}');
  for (final issue in report.issues) {
    stdout.writeln(issue);
  }
  stdout.writeln(
    '${report.errors.length} error(s), ${report.warnings.length} warning(s): '
    '${report.passed ? 'PASSED' : 'FAILED'}',
  );
  exitCode = report.passed ? 0 : 1;
}
