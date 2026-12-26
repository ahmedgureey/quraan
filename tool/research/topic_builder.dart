import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/models/topic.dart';
import 'package:hanuunkaquraanka/data/validators/content_hash.dart';

typedef _Json = Map<String, Object?>;

/// Builds assets/data/topics.json from content/topics/topics.txt
/// (`id|so|ar|en|teaching IDs` per line). Always writes an unreviewed
/// AI-assisted draft, and refuses to overwrite a file that has a review
/// record.
///
///   dart run tool/research/topic_builder.dart
void main() {
  final target = File('assets/data/topics.json');
  final old = target.existsSync()
      ? jsonDecode(target.readAsStringSync()) as _Json
      : null;
  final record = old?['verification'] as _Json?;
  if (record != null &&
      ((record['history']! as List).isNotEmpty ||
          record['status'] != 'draft')) {
    stderr.writeln('topics.json has a review record: edit it by hand.');
    exitCode = 1;
    return;
  }

  final topics = <_Json>[];
  for (final line in File(
    'content/topics/topics.txt',
  ).readAsLinesSync().where((l) => l.trim().isNotEmpty)) {
    final [id, so, ar, en, teachings] = line.split('|');
    topics.add({
      'id': id,
      'name': {'so': so, 'ar': ar, 'en': en},
      'teachings': teachings.split(' '),
    });
  }

  final changed = jsonEncode(topics) != jsonEncode(old?['topics']);
  final version = (old?['contentVersion'] as int? ?? 0) + (changed ? 1 : 0);
  final json = <String, Object?>{
    'schemaVersion': kTopicsSchemaVersion,
    'contentVersion': version,
    'topics': topics,
  };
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
      for (final language in ['so', 'ar', 'en'])
        language: {
          'status': 'translated',
          'aiAssisted': true,
          'sourceContentVersion': version,
          'sourceHash': hash,
        },
    },
  };
  target.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(json)}\n',
  );
  stdout.writeln('${topics.length} topics, version $version');
}
