// Validates the UI translations (lib/core/localization/arb/*.arb) and scans
// lib/ for hard-coded user-facing strings.
//
//   dart run scripts/validate_l10n.dart                # development mode
//   dart run scripts/validate_l10n.dart --production   # release gate
//
// Exits with code 1 when any error is found. Religious content is validated
// separately by scripts/validate_content.dart.
import 'dart:io';

import 'package:hanuunkaquraanka/core/localization/arb_validator.dart';

void main(List<String> args) {
  final production = args.contains('--production');

  final arbDir = Directory('lib/core/localization/arb');
  final arbFiles = {
    for (final f in arbDir.listSync().whereType<File>())
      if (f.path.endsWith('.arb'))
        f.uri.pathSegments.last: f.readAsStringSync(),
  };
  final sources = {
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart'))
        f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
  };

  final mode = production ? L10nMode.production : L10nMode.development;
  final report = ArbValidator(mode: mode)
      .validate(arbFiles, dartSources: sources);

  stdout.writeln('Localization validation — ${mode.name} mode');
  stdout.writeln('Locales: ${arbFiles.keys.join(', ')}');
  for (final issue in report.issues) {
    stdout.writeln(issue);
  }
  stdout.writeln(
    '${report.errors.length} error(s), ${report.warnings.length} warning(s): '
    '${report.passed ? 'PASSED' : 'FAILED'}',
  );
  exitCode = report.passed ? 0 : 1;
}
