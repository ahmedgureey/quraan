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

/// What kind of instruction a teaching is, as established by the cited
/// Tafsir (CONTENT_GUIDELINES.md §7). Separate from [TeachingType]: an
/// explicit command in the text is not automatically an obligation.
/// Optional; filled in only when the sources make it clear.
enum TeachingNature {
  obligation('obligation', commands: true),
  recommendation('recommendation', commands: true),
  belief('belief', commands: true),
  prohibition('prohibition', commands: false),
  disliked('disliked', commands: false),
  warning('warning', commands: false),
  moralLesson('moral_lesson', commands: null);

  const TeachingNature(this.json, {required this.commands});

  final String json;

  /// true: commands section only; false: prohibitions only; null: either.
  final bool? commands;

  static const Map<String, TeachingNature> byJson = {
    'obligation': obligation,
    'recommendation': recommendation,
    'belief': belief,
    'prohibition': prohibition,
    'disliked': disliked,
    'warning': warning,
    'moral_lesson': moralLesson,
  };
}

/// Marks a teaching that needs extra scrutiny before approval
/// (CONTENT_GUIDELINES.md §9). Flagged items need references from at least
/// two different approved sources and a qualified scholar's review.
enum ReviewFlag {
  disputed('disputed'),
  legalRuling('legal_ruling'),
  contextSensitive('context_sensitive');

  const ReviewFlag(this.json);

  final String json;

  static const Map<String, ReviewFlag> byJson = {
    'disputed': disputed,
    'legal_ruling': legalRuling,
    'context_sensitive': contextSensitive,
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
    this.nature,
    this.reviewFlags = const {},
    this.reviewNotes,
  });

  /// Parses an item of the `commands` or `prohibitions` array; the type must
  /// belong to that section.
  factory Teaching.fromJson(
    Object? json,
    String path, {
    required bool commandSection,
  }) {
    final r = JsonReader(json, path);
    final v = r.object('verification');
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
      status: v.enumValue('status', VerificationStatus.byJson),
      nature: r.optEnum<TeachingNature?>('nature', TeachingNature.byJson, null),
      reviewFlags: {
        ...v.optList(
          'flags',
          (f, p) =>
              JsonReader({'flag': f}, p).enumValue('flag', ReviewFlag.byJson),
        ),
      },
      reviewNotes: v.optString('notes'),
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

  /// Ruling/kind per the cited Tafsir, when clear (optional).
  final TeachingNature? nature;

  /// Items needing extra scrutiny (two-source cross-check, scholar review).
  final Set<ReviewFlag> reviewFlags;

  /// Reviewer notes for this item (not shown to users).
  final String? reviewNotes;
}
