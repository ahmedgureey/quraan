import '../content_exception.dart';
import 'content_metadata.dart';
import 'json_reader.dart';
import 'localized_text.dart';
import 'reference.dart';
import 'surah_summary.dart';
import 'teaching.dart';
import 'verification.dart';

/// General overview of a Surah with its supporting references.
final class Overview {
  const Overview({required this.text, required this.references});

  factory Overview.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return Overview(
      text: LocalizedText.fromJson(r.raw('text'), '$path.text'),
      references: r.list('references', TafsirReference.fromJson),
    );
  }

  /// Paragraphs separated by a blank line.
  final LocalizedText text;
  final List<TafsirReference> references;
}

/// A full Surah file (assets/data/surahs/NNN.json), schema version 1.
/// See DATA_MODEL.md §5 for the JSON shape.
final class Surah {
  const Surah({
    required this.id,
    required this.number,
    required this.names,
    required this.revelation,
    required this.ayahCount,
    required this.overview,
    required this.commands,
    required this.prohibitions,
    required this.verification,
    required this.contentVersion,
    this.contentStatus = ContentStatus.available,
    this.reviewedEmptySections = const {},
  });

  factory Surah.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    checkSchemaVersion(r);
    List<Teaching> section(String key, {required bool commands}) {
      final items = r.list(
        key,
        (v, p) => Teaching.fromJson(v, p, commandSection: commands),
      );
      return items..sort((a, b) => a.order.compareTo(b.order));
    }

    return Surah(
      id: r.string('id'),
      number: r.integer('number'),
      names: LocalizedText.fromJson(r.raw('names'), '$path.names'),
      revelation: r.enumValue('revelation', RevelationType.byJson),
      ayahCount: r.integer('ayahCount'),
      overview: Overview.fromJson(r.raw('overview'), '$path.overview'),
      commands: section('commands', commands: true),
      prohibitions: section('prohibitions', commands: false),
      verification: Verification.fromJson(
        r.raw('verification'),
        '$path.verification',
      ),
      contentVersion: r.integer('contentVersion'),
      contentStatus: r.optEnum(
        'contentStatus',
        ContentStatus.byJson,
        ContentStatus.available,
      ),
      reviewedEmptySections: {
        ...r.optList('emptySections', (v, p) {
          if (v == 'commands' || v == 'prohibitions') return v! as String;
          throw ContentFormatException(
            'expected "commands" or "prohibitions"',
            path: p,
          );
        }),
      },
    );
  }

  final String id;
  final int number;
  final LocalizedText names;
  final RevelationType revelation;
  final int ayahCount;
  final Overview overview;

  /// Commands and guidance, 0–10, in display order.
  final List<Teaching> commands;

  /// Prohibitions and warnings, 0–10, in display order.
  final List<Teaching> prohibitions;
  final Verification verification;

  /// Incremented on every content change (text, references, items). An
  /// approval is valid only for the version it names.
  final int contentVersion;

  /// `pending`: no teachings written yet (see [ContentStatus]).
  final ContentStatus contentStatus;

  /// Sections a reviewer examined and found to contain no teachings of that
  /// kind (`"emptySections": ["prohibitions"]`). An empty section that is
  /// not listed here is unfinished, not "none".
  final Set<String> reviewedEmptySections;

  bool get isPending => contentStatus == ContentStatus.pending;

  VerificationStatus get status => verification.status;

  Iterable<Teaching> get teachings => [...commands, ...prohibitions];
}
