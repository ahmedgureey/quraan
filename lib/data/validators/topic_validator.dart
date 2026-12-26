import 'dart:convert';

import '../../core/constants/app_language.dart';
import '../content_exception.dart';
import '../models/surah.dart';
import '../models/topic.dart';
import 'review_record_check.dart';
import 'surah_validator.dart';

/// Structural checks of assets/data/topics.json: every topic is named in all
/// languages and lists existing teachings once, in order. Whether a teaching
/// belongs to a topic, a qualified person must judge.
final class TopicValidator {
  TopicValidator(this.mode);

  final ValidationMode mode;

  /// A teaching in more topics than this says little about any of them.
  static const int maxTopicsPerTeaching = 3;

  /// [raw] is the file's text, or null when it is missing. [surahFiles]
  /// maps `surahs/NNN.json` to its text.
  ValidationReport validate(String? raw, Map<String, String> surahFiles) {
    const path = 'topics.json';
    final issues = <ValidationIssue>[];
    void error(String code, String at, String message) =>
        issues.add(ValidationIssue(IssueSeverity.error, code, at, message));

    if (raw == null) {
      error('MISSING_FILE', path, 'the file is missing');
      return ValidationReport(issues, 0);
    }
    final Map<String, Object?> json;
    final TopicFile file;
    try {
      final decoded = jsonDecode(raw);
      file = TopicFile.fromJson(decoded, path);
      json = decoded as Map<String, Object?>;
    } on FormatException catch (e) {
      error('INVALID_JSON', path, e.message);
      return ValidationReport(issues, 0);
    } on ContentException catch (e) {
      error('INVALID_FIELD', e.path ?? path, e.message);
      return ValidationReport(issues, 0);
    }

    final order = _teachingOrder(surahFiles);
    final ids = <String>{};
    final names = <String>{};
    final uses = <String, int>{};
    for (final topic in file.topics) {
      final at = '$path.${topic.id}';
      if (!ids.add(topic.id)) error('DUPLICATE_ID', at, 'appears twice');
      for (final l in AppLanguage.values) {
        final name = topic.name.of(l);
        if (name == null) {
          error('MISSING_TRANSLATION', '$at.${l.code}', 'no name');
        } else if (!names.add('${l.code} $name')) {
          error('DUPLICATE_TEXT', '$at.${l.code}', 'another has this name');
        }
      }
      if (topic.teachings.isEmpty) error('EMPTY_TOPIC', at, 'no teachings');
      var last = -1;
      for (final id in topic.teachings) {
        final place = order[id];
        if (place == null) {
          error('UNKNOWN_TEACHING', '$at.$id', 'no such teaching');
          continue;
        }
        if (place <= last) {
          error('WRONG_ORDER', '$at.$id', 'repeated or out of order');
        }
        last = place;
        uses[id] = (uses[id] ?? 0) + 1;
      }
    }
    uses.forEach((id, count) {
      if (count > maxTopicsPerTeaching) {
        error('TOO_MANY_TOPICS', '$path.$id', 'in $count topics');
      }
    });

    checkReviewRecord(
      file.verification,
      json,
      path,
      contentVersion: file.contentVersion,
      production: mode == ValidationMode.production,
      onError: error,
    );
    return ValidationReport(issues, 0);
  }

  /// Every teaching's place in reading order. An unreadable Surah file is
  /// reported by its own validator.
  static Map<String, int> _teachingOrder(Map<String, String> surahFiles) {
    final ids = <String>[];
    for (final path in surahFiles.keys.toList()..sort()) {
      try {
        final surah = Surah.fromJson(jsonDecode(surahFiles[path]!), path);
        ids.addAll([
          for (final t in [...surah.commands, ...surah.prohibitions]) t.id,
        ]);
      } on FormatException {
        continue;
      } on ContentException {
        continue;
      }
    }
    return {for (final (i, id) in ids.indexed) id: i};
  }
}
