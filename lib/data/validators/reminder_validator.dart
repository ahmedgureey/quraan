import 'dart:convert';

import '../../core/constants/app_language.dart';
import '../content_exception.dart';
import '../models/reference.dart';
import '../models/reminder.dart';
import '../models/surah.dart';
import '../models/teaching.dart';
import 'review_record_check.dart';
import 'surah_validator.dart';

/// Structural checks of assets/data/reminders.json. Each reminder must
/// shorten a teaching of a Surah file, with the same verse numbers and the
/// same basis (stated by the verses, or drawn from them), and no two may say
/// the same. Whether the wording is right, a qualified person must judge.
final class ReminderValidator {
  ReminderValidator(this.mode);

  final ValidationMode mode;

  /// Longest text, in characters: a reminder is read at a glance.
  static const int maxLength = 55;

  static final RegExp _arabic = RegExp('[\u0621-\u064A]');
  static final RegExp _latin = RegExp('[A-Za-z]');

  /// [raw] is the file's text, or null when it is missing. [surahFiles]
  /// maps `surahs/NNN.json` to its text.
  ValidationReport validate(String? raw, Map<String, String> surahFiles) {
    const path = 'reminders.json';
    final issues = <ValidationIssue>[];
    void error(String code, String at, String message) =>
        issues.add(ValidationIssue(IssueSeverity.error, code, at, message));

    if (raw == null) {
      error('MISSING_FILE', path, 'the file is missing');
      return ValidationReport(issues, 0);
    }
    final Map<String, Object?> json;
    final ReminderFile file;
    try {
      final decoded = jsonDecode(raw);
      file = ReminderFile.fromJson(decoded, path);
      json = decoded as Map<String, Object?>;
    } on FormatException catch (e) {
      error('INVALID_JSON', path, e.message);
      return ValidationReport(issues, 0);
    } on ContentException catch (e) {
      error('INVALID_FIELD', e.path ?? path, e.message);
      return ValidationReport(issues, 0);
    }

    final seen = <String>{};
    final texts = <String>{};
    for (final r in file.items) {
      final at = '$path.${r.teaching}';
      if (!seen.add(r.teaching)) error('DUPLICATE_ID', at, 'appears twice');
      final teaching = _teaching(r, surahFiles);
      if (teaching == null) {
        error('UNKNOWN_TEACHING', at, 'no such teaching in the Surah file');
      } else {
        if (teaching.type.isExplicit != r.isExplicit) {
          error('BASIS_MISMATCH', at, 'not the basis of the teaching');
        }
        if (_label(teaching.verses) != _label(r.verses)) {
          error('INVALID_VERSE_REF', at, 'not the verses of the teaching');
        }
      }
      for (final l in AppLanguage.values) {
        final text = r.text.of(l);
        if (text == null) {
          error('MISSING_TRANSLATION', '$at.${l.code}', 'no text');
          continue;
        }
        if (!texts.add(text)) {
          error('DUPLICATE_TEXT', '$at.${l.code}', 'another one says the same');
        }
        if (text.length > maxLength) {
          error('TEXT_TOO_LONG', '$at.${l.code}', '${text.length} characters');
        }
        final wrongScript = l == AppLanguage.ar
            ? _latin.hasMatch(text) || !_arabic.hasMatch(text)
            : _arabic.hasMatch(text);
        if (wrongScript) {
          error('WRONG_SCRIPT', '$at.${l.code}', 'unexpected script');
        }
      }
    }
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

  static String _label(List<VerseRange> verses) =>
      verses.map((v) => '${v.from}-${v.to}').join(',');

  /// Null when missing; an unreadable Surah file is reported by its own
  /// validator.
  static Teaching? _teaching(Reminder r, Map<String, String> surahFiles) {
    final path = 'surahs/${r.teaching.substring(0, 3)}.json';
    try {
      final surah = Surah.fromJson(jsonDecode(surahFiles[path] ?? ''), path);
      return [
        ...surah.commands,
        ...surah.prohibitions,
      ].where((t) => t.id == r.teaching).firstOrNull;
    } on FormatException {
      return null;
    } on ContentException {
      return null;
    }
  }
}
