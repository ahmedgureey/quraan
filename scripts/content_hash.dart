// Prints the content fingerprint of Surah files, for the approving reviewer
// to record in `verification.approvedContentHash` (CONTENT_VERIFICATION_
// WORKFLOW.md §6). Only a person completing a real approval records it.
//
//   dart run scripts/content_hash.dart assets/data/surahs/103.json [...]
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/content_hash.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: dart run scripts/content_hash.dart <surah.json>...');
    exitCode = 64;
    return;
  }
  for (final path in args) {
    final json = jsonDecode(File(path).readAsStringSync());
    stdout.writeln('${contentHash(json as Map<String, Object?>)}  $path');
  }
}
