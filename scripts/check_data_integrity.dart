// Checks that the bundled content files are complete, readable and match
// the JSON schemas in schemas/ (JSON_SCHEMA_VALIDATION_REPORT.md).
//
//   dart run scripts/check_data_integrity.dart
//   dart run scripts/check_data_integrity.dart --root=path/to/data
//
// Read-only. Exits with code 1 when a problem is found.
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/data_integrity.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'src/content_io.dart';

void main(List<String> args) {
  final root = rootFrom(args);
  final files = readDataFiles(root);
  final report = checkDataIntegrity(files, readSchemas());

  stdout.writeln('Data integrity — $root — ${report.filesRead} files read');
  for (final check in IntegrityCheck.values) {
    final issues = report.of(check).toList();
    stdout.writeln(
      '${issues.isEmpty ? 'OK  ' : 'FAIL'} ${check.label}'
      '${issues.isEmpty ? '' : ': ${issues.length}'}',
    );
    for (final i in issues) {
      stdout.writeln('       ${i.file}: ${i.message}');
    }
  }

  // Rules a schema cannot express (verse ranges, matching statuses, hashes).
  final rules = validateContent(files, ValidationMode.development);
  stdout.writeln(
    '${rules.passed ? 'OK  ' : 'FAIL'} Content rules: '
    '${rules.errors.length} error(s), ${rules.warnings.length} warning(s)',
  );
  for (final i in rules.errors) {
    stdout.writeln('       $i');
  }
  final passed = report.passed && rules.passed;
  stdout.writeln(passed ? 'PASSED' : 'FAILED');
  exitCode = passed ? 0 : 1;
}
