// Validates the bundled content in assets/data.
//
//   dart run scripts/validate_content.dart                # development mode
//   dart run scripts/validate_content.dart --production   # release gate
//   dart run scripts/validate_content.dart --root=path/to/data
//
// Exits with code 1 when any error is found. Structural checks only: it does
// not replace human verification of religious content.
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/validators/education_validator.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

void main(List<String> args) {
  final production = args.contains('--production');
  final rootArg = args.where((a) => a.startsWith('--root=')).firstOrNull;
  final root = rootArg?.substring('--root='.length) ?? 'assets/data';

  String? read(String path) {
    final file = File('$root/$path');
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  Map<String, String> jsonFiles(String folder) {
    final dir = Directory('$root/$folder');
    return {
      if (dir.existsSync())
        for (final f in dir.listSync().whereType<File>())
          if (f.path.endsWith('.json'))
            '$folder/${f.uri.pathSegments.last}': f.readAsStringSync(),
    };
  }

  final index = read('surah_index.json');

  final mode = production
      ? ValidationMode.production
      : ValidationMode.development;
  var report = ContentValidator(mode).validate(
    ContentFiles(
      metadata: read('metadata.json'),
      index: index,
      surahFiles: jsonFiles('surahs'),
    ),
  );

  // Educational sections (Phase 26). A broken index is reported above.
  final educationFiles = jsonFiles('education');
  if (index != null) {
    try {
      final education = EducationValidator(mode).validate(
        SurahIndex.fromJson(jsonDecode(index), 'surah_index.json'),
        educationFiles,
      );
      report = ValidationReport([
        ...report.issues,
        ...education.issues,
      ], report.surahCount);
    } on FormatException {
      // Already an error of the content report.
    } on ContentException {
      // Already an error of the content report.
    }
  }

  stdout.writeln('Content validation — ${mode.name} mode — $root');
  stdout.writeln('Surahs in index: ${report.surahCount}');
  stdout.writeln('Education files: ${educationFiles.length}');
  for (final issue in report.issues) {
    stdout.writeln(issue);
  }
  stdout.writeln(
    '${report.errors.length} error(s), ${report.warnings.length} warning(s): '
    '${report.passed ? 'PASSED' : 'FAILED'}',
  );
  exitCode = report.passed ? 0 : 1;
}
