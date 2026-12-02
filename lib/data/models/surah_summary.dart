import 'content_metadata.dart';
import 'json_reader.dart';
import 'localized_text.dart';
import 'verification.dart';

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

  static String idFor(int number) => number.toString().padLeft(3, '0');
}

/// assets/data/surah_index.json.
final class SurahIndex {
  const SurahIndex(this.surahs);

  factory SurahIndex.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    checkSchemaVersion(r);
    return SurahIndex(r.list('surahs', SurahSummary.fromJson));
  }

  /// In canonical order (validated).
  final List<SurahSummary> surahs;

  SurahSummary? byNumber(int number) {
    for (final s in surahs) {
      if (s.number == number) return s;
    }
    return null;
  }
}
