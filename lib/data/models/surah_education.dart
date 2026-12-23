import '../content_exception.dart';
import 'json_reader.dart';
import 'localized_text.dart';
import 'reference.dart';
import 'verification.dart';

/// Version of the assets/data/education/NNN.json format.
const int kEducationSchemaVersion = 1;

/// What the Surah is about, what it aims at, and its central message.
final class SurahIntroduction {
  const SurahIntroduction({
    required this.subject,
    required this.purpose,
    required this.message,
    required this.references,
  });

  factory SurahIntroduction.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    LocalizedText text(String key) =>
        LocalizedText.fromJson(r.raw(key), '$path.$key');
    return SurahIntroduction(
      subject: text('subject'),
      purpose: text('purpose'),
      message: text('message'),
      references: r.list('references', TafsirReference.fromJson),
    );
  }

  final LocalizedText subject;
  final LocalizedText purpose;
  final LocalizedText message;
  final List<TafsirReference> references;
}

/// One main theme or one lesson.
final class EducationItem {
  const EducationItem({
    required this.id,
    required this.text,
    required this.verses,
    required this.references,
    this.isExplicit,
  });

  factory EducationItem.theme(Object? json, String path) =>
      EducationItem._parse(json, path, lesson: false);

  factory EducationItem.lesson(Object? json, String path) =>
      EducationItem._parse(json, path, lesson: true);

  factory EducationItem._parse(
    Object? json,
    String path, {
    required bool lesson,
  }) {
    final r = JsonReader(json, path);
    return EducationItem(
      id: r.string('id'),
      text: LocalizedText.fromJson(r.raw('text'), '$path.text'),
      verses: r.list('verses', VerseRange.fromJson),
      references: r.list('references', TafsirReference.fromJson),
      isExplicit: lesson
          ? r.enumValue('basis', const {'explicit': true, 'inferred': false})
          : null,
    );
  }

  /// `NNN-tNN` (theme) or `NNN-lNN` (lesson).
  final String id;
  final LocalizedText text;
  final List<VerseRange> verses;
  final List<TafsirReference> references;

  /// Lessons only: stated in the verses' own wording, or inferred by the
  /// cited Tafsir. `null` for themes.
  final bool? isExplicit;
}

/// How strong a report about the circumstances of revelation is, according
/// to the cited source. Never the app's own judgement.
enum ReportGrade {
  /// The cited source gives it from al-Bukhari or Muslim, quotes a grading of
  /// it as sound, or states it as the known occasion.
  authentic('authentic'),

  /// The cited source gives it without grading it.
  reported('reported'),

  /// The cited source records differing accounts.
  disputed('disputed'),

  /// The cited source calls it weak or doubtful.
  weak('weak');

  const ReportGrade(this.json);

  final String json;

  static const Map<String, ReportGrade> byJson = {
    'authentic': authentic,
    'reported': reported,
    'disputed': disputed,
    'weak': weak,
  };
}

final class RevelationReport {
  const RevelationReport({
    required this.grade,
    required this.text,
    required this.verses,
    required this.references,
  });

  factory RevelationReport.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return RevelationReport(
      grade: r.enumValue('grade', ReportGrade.byJson),
      text: LocalizedText.fromJson(r.raw('text'), '$path.text'),
      verses: r.list('verses', VerseRange.fromJson),
      references: r.list('references', TafsirReference.fromJson),
    );
  }

  final ReportGrade grade;
  final LocalizedText text;
  final List<VerseRange> verses;
  final List<TafsirReference> references;
}

final class RelatedSurah {
  const RelatedSurah({
    required this.number,
    required this.basis,
    required this.references,
  });

  factory RelatedSurah.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return RelatedSurah(
      number: r.integer('number'),
      basis: LocalizedText.fromJson(r.raw('basis'), '$path.basis'),
      references: r.list('references', TafsirReference.fromJson),
    );
  }

  final int number;

  /// Why the two are related.
  final LocalizedText basis;
  final List<TafsirReference> references;
}

/// Educational sections of one Surah (assets/data/education/NNN.json,
/// DATA_MODEL.md §11). Kept apart from the Surah file, so its review record
/// and content fingerprint are separate from those of the teachings.
final class SurahEducation {
  const SurahEducation({
    required this.number,
    required this.contentVersion,
    required this.introduction,
    required this.themes,
    required this.lessons,
    required this.revelationContext,
    required this.relatedSurahs,
    required this.verification,
  });

  factory SurahEducation.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    final version = r.integer('schemaVersion');
    if (version != kEducationSchemaVersion) {
      throw UnsupportedSchemaException(version, path: path);
    }
    return SurahEducation(
      number: r.integer('number'),
      contentVersion: r.integer('contentVersion'),
      introduction: SurahIntroduction.fromJson(
        r.raw('introduction'),
        '$path.introduction',
      ),
      themes: r.list('themes', EducationItem.theme),
      lessons: r.list('lessons', EducationItem.lesson),
      revelationContext: r.list('revelationContext', RevelationReport.fromJson),
      relatedSurahs: r.list('relatedSurahs', RelatedSurah.fromJson),
      verification: Verification.fromJson(
        r.raw('verification'),
        '$path.verification',
      ),
    );
  }

  final int number;
  final int contentVersion;
  final SurahIntroduction introduction;
  final List<EducationItem> themes;
  final List<EducationItem> lessons;

  /// Empty when the sources consulted establish no specific occasion.
  final List<RevelationReport> revelationContext;
  final List<RelatedSurah> relatedSurahs;
  final Verification verification;

  Iterable<TafsirReference> get references => [
    ...introduction.references,
    for (final i in [...themes, ...lessons]) ...i.references,
    for (final c in revelationContext) ...c.references,
    for (final s in relatedSurahs) ...s.references,
  ];

  /// Every localized text with where it stands, for validation.
  Map<String, LocalizedText> get texts => {
    'introduction.subject': introduction.subject,
    'introduction.purpose': introduction.purpose,
    'introduction.message': introduction.message,
    for (final i in [...themes, ...lessons]) i.id: i.text,
    for (final (i, c) in revelationContext.indexed)
      'revelationContext[$i]': c.text,
    for (final s in relatedSurahs) 'relatedSurahs[${s.number}]': s.basis,
  };
}
