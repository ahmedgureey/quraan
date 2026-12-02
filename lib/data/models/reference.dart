import 'json_reader.dart';
import 'verification.dart';

/// A verse-number reference (never verse text). JSON: `{"from": 4, "to": 6}`.
final class VerseRange {
  const VerseRange(this.from, [int? to]) : to = to ?? from;

  factory VerseRange.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return VerseRange(r.integer('from'), r.integer('to'));
  }

  final int from;
  final int to;

  bool get isSingle => from == to;

  bool fitsWithin(int ayahCount) => from >= 1 && to >= from && to <= ayahCount;
}

/// Where in a printed/digital edition the point is discussed. Filled in only
/// after a reviewer has checked the actual book; never guessed.
final class SourceLocation {
  const SourceLocation({this.volume, this.page, this.section});

  factory SourceLocation.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return SourceLocation(
      volume: r.optInt('volume'),
      page: r.optInt('page'),
      section: r.optString('section'),
    );
  }

  final int? volume;
  final int? page;
  final String? section;

  bool get isEmpty => volume == null && page == null && section == null;
}

/// A Tafsir reference supporting an overview or teaching. Several may be
/// attached to one item.
///
/// JSON:
/// ```json
/// {"sourceId": "saadi", "surah": 2, "verses": {"from": 4, "to": 6},
///  "location": {"volume": 1, "page": 34, "section": null},
///  "edition": null, "status": "verified"}
/// ```
final class TafsirReference {
  const TafsirReference({
    required this.sourceId,
    required this.surah,
    required this.status,
    this.verses,
    this.location,
    this.edition,
    this.digitalReference,
  });

  factory TafsirReference.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return TafsirReference(
      sourceId: r.string('sourceId'),
      surah: r.integer('surah'),
      verses: r.optObject('verses') == null
          ? null
          : VerseRange.fromJson(r.raw('verses'), '$path.verses'),
      location: r.optObject('location') == null
          ? null
          : SourceLocation.fromJson(r.raw('location'), '$path.location'),
      edition: r.optString('edition'),
      digitalReference: r.optString('digitalReference'),
      status: r.enumValue('status', VerificationStatus.byJson),
    );
  }

  /// One of the IDs in metadata.json `sources`.
  final String sourceId;

  /// Surah the referenced passage belongs to (normally the same Surah).
  final int surah;
  final VerseRange? verses;
  final SourceLocation? location;

  /// Overrides the source's default edition, when a different copy was used.
  final String? edition;

  /// Digital copy used (title + URL or identifier), when the reviewer
  /// worked from an authentic digital edition. Never a guessed link.
  final String? digitalReference;
  final VerificationStatus status;
}
