import '../../core/utils/text_normalizer.dart';
import '../models/surah.dart';
import '../sample/sample_surahs.dart';

/// Source of Surah data for the screens. Phase 4 uses [SampleSurahRepository];
/// the data-layer phase adds a JSON-backed implementation with the same API.
abstract interface class SurahRepository {
  Future<List<SurahSummary>> listSurahs();

  /// `null` when the Surah is not available in this build.
  Future<SurahDetail?> surah(int number);
}

/// In-memory sample data: four real Surah names/numbers with clearly labelled
/// placeholder teachings. Never presented as religious content.
class SampleSurahRepository implements SurahRepository {
  const SampleSurahRepository();

  @override
  Future<List<SurahSummary>> listSurahs() async => [
    for (final s in sampleSurahs) s.summary,
  ];

  @override
  Future<SurahDetail?> surah(int number) async {
    for (final s in sampleSurahs) {
      if (s.summary.number == number) return s;
    }
    return null;
  }
}

/// Matches Surahs by number (exact) or by name in any of the three languages
/// (normalised substring). Basic version; full search comes later.
List<SurahSummary> searchSurahs(List<SurahSummary> surahs, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return const [];
  final number = int.tryParse(q);
  return [
    for (final s in surahs)
      if (number != null
          ? s.number == number
          : s.names.all.any((n) => normalizeForSearch(n).contains(q)))
        s,
  ];
}
