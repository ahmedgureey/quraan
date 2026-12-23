import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/models/reminder.dart';
import 'package:hanuunkaquraanka/data/validators/content_hash.dart';

typedef _Json = Map<String, Object?>;

/// Builds assets/data/reminders.json from content/reminders/reminders.txt
/// (`teaching ID|so|ar|en` per line). Verse numbers and the basis come from
/// the Surah files. Always writes an unreviewed AI-assisted draft, and
/// refuses to overwrite a file that has a review record.
///
///   dart run tool/research/reminder_builder.dart
void main() {
  final target = File('assets/data/reminders.json');
  final old = jsonDecode(target.readAsStringSync()) as _Json;
  final record = old['verification']! as _Json;
  if ((record['history']! as List).isNotEmpty || record['status'] != 'draft') {
    stderr.writeln('reminders.json has a review record: edit it by hand.');
    exitCode = 1;
    return;
  }

  final items = <_Json>[];
  for (final line in File(
    'content/reminders/reminders.txt',
  ).readAsLinesSync().where((l) => l.trim().isNotEmpty)) {
    final [id, so, ar, en] = line.split('|');
    final surah = jsonDecode(
      File('assets/data/surahs/${id.substring(0, 3)}.json').readAsStringSync(),
    ) as _Json;
    final teaching = [
      ...surah['commands']! as List,
      ...surah['prohibitions']! as List,
    ].cast<_Json>().singleWhere((t) => t['id'] == id);
    items.add({
      'teaching': id,
      'basis': (teaching['type']! as String).startsWith('explicit')
          ? ReminderBasis.explicit.name
          : ReminderBasis.derived.name,
      'verses': teaching['verses'],
      'text': {'so': so, 'ar': ar, 'en': en},
    });
  }

  final changed = jsonEncode(items) != jsonEncode(old['items']);
  final version = (old['contentVersion']! as int) + (changed ? 1 : 0);
  final json = <String, Object?>{
    'schemaVersion': kRemindersSchemaVersion,
    'contentVersion': version,
    'items': items,
  };
  final hash = canonicalHash(json);
  json['verification'] = {
    ...record,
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
  stdout.writeln('${items.length} reminders, version $version');
}
