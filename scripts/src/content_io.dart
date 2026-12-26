// Shared file reading of the content scripts.
import 'dart:convert';
import 'dart:io';

import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/validators/education_validator.dart';
import 'package:hanuunkaquraanka/data/validators/json_schema.dart';
import 'package:hanuunkaquraanka/data/validators/reminder_validator.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';
import 'package:hanuunkaquraanka/data/validators/topic_validator.dart';

String rootFrom(List<String> args) =>
    args
        .where((a) => a.startsWith('--root='))
        .firstOrNull
        ?.substring('--root='.length) ??
    'assets/data';

/// Every file under [root], by its path relative to it.
Map<String, List<int>> readDataFiles(String root) {
  final base = Directory(root).absolute.uri.toFilePath(windows: false);
  final files = Directory(root)
      .listSync(recursive: true)
      .whereType<File>()
      .toList();
  return {
    for (final f in files)
      f.absolute.uri.toFilePath(windows: false).substring(base.length): f
          .readAsBytesSync(),
  };
}

JsonSchemaSet readSchemas() {
  final documents = [
    for (final f in Directory('schemas').listSync().whereType<File>())
      jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
  ];
  return JsonSchemaSet({for (final d in documents) d[r'$id']! as String: d});
}

/// The content rules of the app's own validators.
ValidationReport validateContent(
  Map<String, List<int>> files,
  ValidationMode mode,
) {
  String? text(String path) => files.containsKey(path)
      ? utf8.decode(files[path]!, allowMalformed: true)
      : null;
  Map<String, String> folder(String name) => {
    for (final path in files.keys)
      if (path.startsWith('$name/') && path.endsWith('.json'))
        path: text(path)!,
  };

  final index = text('surah_index.json');
  final report = ContentValidator(mode).validate(
    ContentFiles(
      metadata: text('metadata.json'),
      index: index,
      surahFiles: folder('surahs'),
    ),
  );
  if (index == null) return report;
  // Educational sections (Phase 26), reminders and topics. A broken index is
  // reported above.
  try {
    final education = EducationValidator(mode).validate(
      SurahIndex.fromJson(jsonDecode(index), 'surah_index.json'),
      folder('education'),
    );
    final reminders = ReminderValidator(mode)
        .validate(text('reminders.json'), folder('surahs'));
    final topics = TopicValidator(mode)
        .validate(text('topics.json'), folder('surahs'));
    return ValidationReport([
      ...report.issues,
      ...education.issues,
      ...reminders.issues,
      ...topics.issues,
    ], report.surahCount);
  } on FormatException {
    return report;
  } on ContentException {
    return report;
  }
}
