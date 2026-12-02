import 'json_reader.dart';
import 'localized_text.dart';
import 'reference.dart';
import 'verification.dart';

/// Classification of a teaching (DATA_MODEL.md §5.2). Explicit = stated by
/// the wording of the cited verses; derived = a lesson the cited Tafsir draws.
/// An inferred lesson must never be classified as an explicit command.
enum TeachingType {
  explicitCommand('explicit_command', isCommand: true, isExplicit: true),
  derivedGuidance('derived_guidance', isCommand: true, isExplicit: false),
  explicitProhibition(
    'explicit_prohibition',
    isCommand: false,
    isExplicit: true,
  ),
  derivedWarning('derived_warning', isCommand: false, isExplicit: false);

  const TeachingType(
    this.json, {
    required this.isCommand,
    required this.isExplicit,
  });

  final String json;
  final bool isCommand;
  final bool isExplicit;

  static const Map<String, TeachingType> byJson = {
    'explicit_command': explicitCommand,
    'derived_guidance': derivedGuidance,
    'explicit_prohibition': explicitProhibition,
    'derived_warning': derivedWarning,
  };

  static Map<String, TeachingType> forSection({required bool commands}) => {
    for (final e in byJson.entries)
      if (e.value.isCommand == commands) e.key: e.value,
  };
}

/// One command/guidance or prohibition/warning.
final class Teaching {
  const Teaching({
    required this.id,
    required this.order,
    required this.type,
    required this.title,
    required this.explanation,
    required this.verses,
    required this.references,
    required this.status,
  });

  /// Parses an item of the `commands` or `prohibitions` array; the type must
  /// belong to that section.
  factory Teaching.fromJson(
    Object? json,
    String path, {
    required bool commandSection,
  }) {
    final r = JsonReader(json, path);
    return Teaching(
      id: r.string('id'),
      order: r.integer('order'),
      type: r.enumValue(
        'type',
        TeachingType.forSection(commands: commandSection),
      ),
      title: LocalizedText.fromJson(r.raw('title'), '$path.title'),
      explanation: LocalizedText.fromJson(
        r.raw('explanation'),
        '$path.explanation',
      ),
      verses: r.list('verses', VerseRange.fromJson),
      references: r.list('references', TafsirReference.fromJson),
      status: r
          .object('verification')
          .enumValue('status', VerificationStatus.byJson),
    );
  }

  /// Stable ID: `NNN-cNN` (command) or `NNN-pNN` (prohibition).
  final String id;

  /// 1-based display order within its section.
  final int order;
  final TeachingType type;

  /// Short heading of the teaching.
  final LocalizedText title;

  /// 1–3 sentence explanation.
  final LocalizedText explanation;

  /// Verse numbers in this Surah that the teaching rests on.
  final List<VerseRange> verses;

  /// Tafsir references (required for derived items before verification).
  final List<TafsirReference> references;
  final VerificationStatus status;
}
