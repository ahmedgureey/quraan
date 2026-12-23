import '../content_exception.dart';
import 'content_metadata.dart';
import 'json_reader.dart';
import 'localized_text.dart';
import 'verification.dart';

/// Whether a Surah's teachings have been written yet. `pending` files hold
/// no religious text at all (empty overview and sections); the UI shows
/// "being prepared" instead of "no items", so missing content is never read
/// as "this Surah has no commands or prohibitions".
enum ContentStatus {
  available('available'),
  pending('pending');

  const ContentStatus(this.json);

  final String json;

  static const Map<String, ContentStatus> byJson = {
    'available': available,
    'pending': pending,
  };
}

enum RevelationType {
  makki('makki'),
  madani('madani');

  const RevelationType(this.json);

  final String json;

  static const Map<String, RevelationType> byJson = {
    'makki': makki,
    'madani': madani,
  };
}

/// One entry of surah_index.json: everything the list and search need,
/// without loading the Surah's detailed file.
final class SurahSummary {
  const SurahSummary({
    required this.id,
    required this.number,
    required this.names,
    required this.revelation,
    required this.ayahCount,
    required this.path,
    required this.status,
    this.contentStatus = ContentStatus.available,
  });

  factory SurahSummary.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return SurahSummary(
      id: r.string('id'),
      number: r.integer('number'),
      names: LocalizedText.fromJson(r.raw('names'), '$path.names'),
      revelation: r.enumValue('revelation', RevelationType.byJson),
      ayahCount: r.integer('ayahCount'),
      path: r.string('path'),
      status: r.enumValue('status', VerificationStatus.byJson),
      contentStatus: r.optEnum(
        'contentStatus',
        ContentStatus.byJson,
        ContentStatus.available,
      ),
    );
  }

  /// Zero-padded number, e.g. "001".
  final String id;
  final int number;

  /// `names.ar` is the Arabic name; `so`/`en` are transliterations.
  final LocalizedText names;
  final RevelationType revelation;
  final int ayahCount;

  /// Asset path relative to assets/data, e.g. "surahs/001.json".
  final String path;

  /// Copy of the Surah file's verification status (kept in sync by the
  /// validator) so the list can show availability without loading files.
  final VerificationStatus status;

  /// Copy of the file's `contentStatus` (defaults to `available`).
  final ContentStatus contentStatus;

  bool get isPending => contentStatus == ContentStatus.pending;

  static String idFor(int number) => number.toString().padLeft(3, '0');
}

/// assets/data/surah_index.json.
final class SurahIndex {
  const SurahIndex(this.surahs, {this.problems = const []});

  factory SurahIndex.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    checkSchemaVersion(r);
    return SurahIndex(r.list('surahs', SurahSummary.fromJson));
  }

  /// For the running app: one damaged entry must not take the whole app down.
  /// Entries that cannot be trusted are left out and named in [problems];
  /// each Surah is listed at most once, in canonical order. Throws when
  /// nothing is readable. The validator uses the strict [SurahIndex.fromJson].
  factory SurahIndex.tolerant(Object? json, String path) {
    final r = JsonReader(json, path);
    checkSchemaVersion(r);
    final problems = <ContentException>[];
    final byNumber = <int, SurahSummary>{};
    for (final (i, entry) in r.list('surahs', (v, _) => v).indexed) {
      final at = '$path.surahs[$i]';
      try {
        final s = SurahSummary.fromJson(entry, at);
        if (s.number < 1 ||
            s.id != SurahSummary.idFor(s.number) ||
            s.path != 'surahs/${s.id}.json') {
          throw ContentFormatException(
            'number ${s.number}, id "${s.id}" and path "${s.path}" disagree',
            path: at,
          );
        }
        if (byNumber.containsKey(s.number)) {
          throw ContentFormatException(
            'Surah ${s.number} is listed twice',
            path: at,
          );
        }
        byNumber[s.number] = s;
      } on ContentException catch (e) {
        problems.add(e);
      }
    }
    if (byNumber.isEmpty && problems.isNotEmpty) throw problems.first;
    return SurahIndex([
      for (final n in byNumber.keys.toList()..sort()) byNumber[n]!,
    ], problems: problems);
  }

  /// In canonical order (validated).
  final List<SurahSummary> surahs;

  /// Entries left out by [SurahIndex.tolerant].
  final List<ContentException> problems;

  SurahSummary? byNumber(int number) {
    for (final s in surahs) {
      if (s.number == number) return s;
    }
    return null;
  }
}
