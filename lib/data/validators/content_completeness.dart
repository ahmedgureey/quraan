import '../../core/constants/app_language.dart';
import '../models/localized_text.dart';
import '../models/surah.dart';
import '../models/surah_education.dart';
import '../models/verification.dart';

/// What one Surah still lacks. The three lists answer different questions
/// and must not be mixed: text that is [missing] has to be written, an
/// [undecided] section needs a reviewer's decision, and [unapproved] content
/// exists but no qualified person has approved it.
final class SurahCompleteness {
  SurahCompleteness(this.number);

  final int number;
  final List<String> missing = [];
  final List<String> undecided = [];
  final List<String> unapproved = [];

  bool get isComplete => missing.isEmpty && undecided.isEmpty;
  bool get isApproved => unapproved.isEmpty;
}

/// Checks one Surah. A `null` argument means that the file is missing or
/// cannot be read (scripts/check_data_integrity.dart says why). It only
/// reports: it never writes content and never changes a status.
SurahCompleteness checkCompleteness(
  int number, {
  required Surah? surah,
  required SurahEducation? education,
  required Map<String, Object?>? proofreading,
}) {
  final result = SurahCompleteness(number);
  if (surah == null) {
    result.missing.add('Surah file');
  } else {
    _surah(surah, result);
  }
  if (education == null) {
    result.missing.add('educational sections');
  } else {
    _education(education, result);
  }
  _proofreading(proofreading, result);
  return result;
}

void _text(String where, LocalizedText text, SurahCompleteness out) {
  for (final AppLanguage language in text.missing) {
    out.missing.add('$where: ${language.code} text');
  }
}

void _references(String where, List<Object> references, SurahCompleteness out) {
  if (references.isEmpty) out.missing.add('$where: references');
}

void _surah(Surah surah, SurahCompleteness out) {
  _text('overview', surah.overview.text, out);
  _references('overview', surah.overview.references, out);
  for (final (name, items) in [
    ('commands', surah.commands),
    ('prohibitions', surah.prohibitions),
  ]) {
    if (items.isEmpty && !surah.reviewedEmptySections.contains(name)) {
      // Perhaps the Surah has none: only a reviewer can say so.
      out.undecided.add('$name: empty, and no reviewer has confirmed it');
    }
    for (final t in items) {
      _text('${t.id} title', t.title, out);
      _text('${t.id} explanation', t.explanation, out);
      _references(t.id, t.references, out);
    }
  }
  _approval('Surah', surah.verification, out);
  final waiting = surah.teachings.where((t) => !t.status.isVerified).length;
  if (waiting > 0) out.unapproved.add('$waiting teaching(s)');
}

void _education(SurahEducation education, SurahCompleteness out) {
  education.texts.forEach((where, text) => _text(where, text, out));
  _references('introduction', education.introduction.references, out);
  for (final (name, items) in [
    ('themes', education.themes),
    ('lessons', education.lessons),
  ]) {
    if (items.isEmpty) out.missing.add(name);
    for (final item in items) {
      _references(item.id, item.references, out);
    }
  }
  if (education.relatedSurahs.isEmpty) out.missing.add('related Surahs');
  for (final r in education.relatedSurahs) {
    _references('related Surah ${r.number}', r.references, out);
  }
  // No revelation report is a valid answer: the page then says that no
  // verified context is available.
  for (final (i, c) in education.revelationContext.indexed) {
    _references('revelation report ${i + 1}', c.references, out);
  }
  _approval('educational sections', education.verification, out);
  // The records in content/proofreading/ (Phase 13) predate these sections.
  out.unapproved.add('educational sections: no proofreading record');
}

void _approval(String what, Verification v, SurahCompleteness out) {
  if (!v.status.isVerified) out.unapproved.add('$what: ${v.status.json}');
  for (final language in AppLanguage.values) {
    final status = v.translations[language]!.status;
    if (!status.isApproved) {
      out.unapproved.add('$what, ${language.code}: ${status.json}');
    }
  }
}

void _proofreading(Map<String, Object?>? record, SurahCompleteness out) {
  final status = record?['status'];
  if (status is! Map<String, Object?>) {
    out.missing.add('proofreading record');
    return;
  }
  for (final track in ['so', 'ar', 'en', 'crossLanguage']) {
    if (const [null, 'pending'].contains(status[track])) {
      out.missing.add('proofreading: $track not done');
    }
  }
  for (final track in ['languageReview', 'meaningReview']) {
    if (status[track] != 'approved') {
      out.unapproved.add('proofreading $track: ${status[track]}');
    }
  }
}
