import 'dart:convert';

import '../../core/constants/app_language.dart';
import '../content_exception.dart';
import '../models/localized_text.dart';
import '../models/reference.dart';
import '../models/surah_education.dart';
import '../models/surah_summary.dart';
import 'review_record_check.dart';
import 'surah_validator.dart';

/// Structural checks of assets/data/education/NNN.json (Phase 26). Like
/// [ContentValidator], it cannot judge whether a statement is correct: a
/// qualified person must review it.
final class EducationValidator {
  EducationValidator(this.mode);

  final ValidationMode mode;

  static const int maxThemes = 6;
  static const int maxLessons = 6;
  static const int maxRelated = 3;

  static final RegExp _arabic = RegExp('[\u0621-\u064A]');
  static final RegExp _latin = RegExp('[A-Za-z]');

  final List<ValidationIssue> _issues = [];

  bool get _production => mode == ValidationMode.production;

  void _error(String code, String at, String message) =>
      _issues.add(ValidationIssue(IssueSeverity.error, code, at, message));

  void _prodError(String code, String at, String message) => _issues.add(
    ValidationIssue(
      _production ? IssueSeverity.error : IssueSeverity.warning,
      code,
      at,
      message,
    ),
  );

  /// [files] maps `education/NNN.json` to its raw text.
  ValidationReport validate(SurahIndex index, Map<String, String> files) {
    _issues.clear();
    final expected = {for (final s in index.surahs) 'education/${s.id}.json'};
    for (final name in files.keys) {
      if (!expected.contains(name)) {
        _error('UNEXPECTED_FILE', name, 'no such Surah in the index');
      }
    }
    for (final s in index.surahs) {
      final path = 'education/${s.id}.json';
      final raw = files[path];
      if (raw == null) {
        _prodError('MISSING_EDUCATION', path, 'no educational sections');
        continue;
      }
      try {
        final json = jsonDecode(raw);
        _check(
          SurahEducation.fromJson(json, path),
          json as Map<String, Object?>,
          path,
          s,
          index,
        );
      } on FormatException catch (e) {
        _error('INVALID_JSON', path, e.message);
      } on ContentException catch (e) {
        _error('INVALID_FIELD', e.path ?? path, e.message);
      }
    }
    return ValidationReport([..._issues], files.length);
  }

  void _check(
    SurahEducation e,
    Map<String, Object?> json,
    String path,
    SurahSummary entry,
    SurahIndex index,
  ) {
    if (e.number != entry.number || json['id'] != entry.id) {
      _error('SURAH_MISMATCH', path, 'file is for Surah ${e.number}');
    }
    for (final (key, count, max) in [
      ('themes', e.themes.length, maxThemes),
      ('lessons', e.lessons.length, maxLessons),
    ]) {
      if (count == 0) _error('EMPTY_SECTION', '$path.$key', 'has no items');
      if (count > max) _error('TOO_MANY_ITEMS', '$path.$key', '$count items');
    }
    if (e.relatedSurahs.length > maxRelated) {
      _error('TOO_MANY_ITEMS', '$path.relatedSurahs', 'at most $maxRelated');
    }

    for (final (letter, items) in [('t', e.themes), ('l', e.lessons)]) {
      for (final (i, item) in items.indexed) {
        final id = '${entry.id}-$letter${'${i + 1}'.padLeft(2, '0')}';
        if (item.id != id) _error('INVALID_ID', '$path.${item.id}', 'not $id');
        _verses(item.verses, '$path.${item.id}', entry.ayahCount);
      }
    }
    for (final (i, c) in e.revelationContext.indexed) {
      _verses(c.verses, '$path.revelationContext[$i]', entry.ayahCount);
    }
    final related = <int>{};
    for (final r in e.relatedSurahs) {
      if (r.number == entry.number ||
          index.byNumber(r.number) == null ||
          !related.add(r.number)) {
        _error('INVALID_RELATED', '$path.relatedSurahs', '${r.number}');
      }
    }

    _texts(e, path);
    _references(json, path, index);
    checkReviewRecord(
      e.verification,
      json,
      path,
      contentVersion: e.contentVersion,
      production: _production,
      onError: _error,
    );
  }

  void _verses(List<VerseRange> verses, String at, int ayahCount) {
    if (verses.isEmpty) _error('MISSING_VERSES', at, 'no verse numbers');
    for (final v in verses) {
      if (!v.fitsWithin(ayahCount)) {
        _error('INVALID_VERSE_REF', at, '${v.from}-${v.to} of $ayahCount');
      }
    }
  }

  void _texts(SurahEducation e, String path) {
    final seen = <String, String>{};
    e.texts.forEach((where, LocalizedText text) {
      final at = '$path.$where';
      for (final l in AppLanguage.values) {
        final value = text.of(l);
        if (value == null) {
          _error('MISSING_TRANSLATION', '$at.${l.code}', 'no text');
          continue;
        }
        if (ContentValidator.isLabelledPlaceholder(value)) {
          _prodError('PLACEHOLDER_TEXT', '$at.${l.code}', 'placeholder');
        }
        final wrongScript = l == AppLanguage.ar
            ? _latin.hasMatch(value) || !_arabic.hasMatch(value)
            : _arabic.hasMatch(value);
        if (wrongScript) {
          _error('WRONG_SCRIPT', '$at.${l.code}', 'unexpected script');
        }
        // Repetition inside one Surah's page.
        final first = seen['${l.code}:${value.trim()}'];
        if (first != null) {
          _error('DUPLICATE_CONTENT', '$at.${l.code}', 'same as $first');
        }
        seen['${l.code}:${value.trim()}'] = where;
      }
    });
  }

  /// Every statement needs a traceable reference that names its supporting
  /// passage or topic. Read from the JSON, so nothing is skipped.
  void _references(Map<String, Object?> json, String path, SurahIndex index) {
    void walk(Object? node, String at) {
      if (node is List) {
        for (final (i, v) in node.indexed) {
          walk(v, '$at[$i]');
        }
      } else if (node is Map<String, Object?>) {
        node.forEach((key, value) {
          if (key != 'references') return walk(value, '$at.$key');
          final refs = (value! as List).cast<Map<String, Object?>>();
          if (refs.isEmpty) _error('MISSING_REFERENCE', at, 'no source');
          for (final (i, raw) in refs.indexed) {
            _reference(raw, '$at.references[$i]', index);
          }
        });
      }
    }

    walk(json, path);
  }

  void _reference(Map<String, Object?> raw, String at, SurahIndex index) {
    final r = TafsirReference.fromJson(raw, at);
    if (!ContentValidator.tafsirSourceIds.contains(r.sourceId)) {
      _error('UNKNOWN_SOURCE', at, r.sourceId);
    }
    final surah = index.byNumber(r.surah);
    if (surah == null || !(r.verses?.fitsWithin(surah.ayahCount) ?? false)) {
      _error('INVALID_VERSE_REF', at, 'verses missing or out of range');
    }
    final topic = raw['topic'];
    if (topic is! String || topic.trim().isEmpty) {
      _error('MISSING_TOPIC', at, 'name the supporting passage or topic');
    }
    if ((r.location?.isEmpty ?? true) && r.digitalReference == null) {
      _error('UNTRACEABLE_REFERENCE', at, 'no page and no digital copy');
    }
    if (_production && !r.status.isVerified) {
      _error('UNVERIFIED_REFERENCE', at, r.status.json);
    }
  }
}
