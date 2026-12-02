// Regenerates CONTENT_PRODUCTION_TRACKER.md from assets/data, the research
// documents in content/ and content/tracker_notes.json.
//
//   dart run scripts/content_tracker.dart            # write the file
//   dart run scripts/content_tracker.dart --check    # exit 1 if out of date
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/validators/content_tracker.dart';

const trackerPath = 'CONTENT_PRODUCTION_TRACKER.md';

String generateTracker() {
  const root = 'assets/data';
  final files = <String, String>{
    for (final f in Directory('$root/surahs').listSync().whereType<File>())
      if (f.path.endsWith('.json'))
        'surahs/${f.uri.pathSegments.last}': f.readAsStringSync(),
  };
  final notesFile = File('content/tracker_notes.json');
  final notesJson = notesFile.existsSync()
      ? jsonDecode(notesFile.readAsStringSync()) as Map<String, Object?>
      : <String, Object?>{};
  final notes = <int, List<String>>{
    for (final e
        in (notesJson['issues'] as Map<String, Object?>? ?? {}).entries)
      int.parse(e.key): (e.value! as List).cast<String>(),
  };
  return buildProductionTracker(
    indexJson: File('$root/surah_index.json').readAsStringSync(),
    metadataJson: File('$root/metadata.json').readAsStringSync(),
    files: files,
    researchNotes: researchNoteSurahs(),
    notes: notes,
  );
}

/// Surahs with a research document: content/pilot/NNN-*.md or
/// content/research/NNN-*.md.
Set<int> researchNoteSurahs() => {
  for (final dir in ['content/pilot', 'content/research'])
    if (Directory(dir).existsSync())
      for (final f in Directory(dir).listSync().whereType<File>())
        if (RegExp(r'^(\d{3})-.*\.md$').firstMatch(f.uri.pathSegments.last)
            case final m?)
          int.parse(m[1]!),
};

void main(List<String> args) {
  final text = generateTracker();
  final file = File(trackerPath);
  if (args.contains('--check')) {
    final current = file.existsSync() ? file.readAsStringSync() : '';
    if (current.replaceAll('\r\n', '\n') != text) {
      stderr.writeln(
        '$trackerPath is out of date: run scripts/content_tracker.dart',
      );
      exitCode = 1;
    } else {
      stdout.writeln('$trackerPath is up to date');
    }
    return;
  }
  file.writeAsStringSync(text);
  stdout.writeln('Wrote $trackerPath');
}
