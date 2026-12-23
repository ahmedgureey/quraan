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

import 'src/content_io.dart';

void main(List<String> args) {
  final root = rootFrom(args);
  final mode = args.contains('--production')
      ? ValidationMode.production
      : ValidationMode.development;
  final files = readDataFiles(root);
  final report = validateContent(files, mode);

  stdout.writeln('Content validation — ${mode.name} mode — $root');
  stdout.writeln('Surahs in index: ${report.surahCount}');
  stdout.writeln(
    'Education files: '
    '${files.keys.where((p) => p.startsWith('education/')).length}',
  );
  for (final issue in report.issues) {
    stdout.writeln(issue);
  }
  stdout.writeln(
    '${report.errors.length} error(s), ${report.warnings.length} warning(s): '
    '${report.passed ? 'PASSED' : 'FAILED'}',
  );
  exitCode = report.passed ? 0 : 1;
}
