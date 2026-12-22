// Pure Dart (no Flutter import), so tool/perf/benchmark.dart can measure it
// in an AOT build.
import '../../core/utils/text_normalizer.dart';
import '../models/surah_summary.dart';

/// In-memory search over the 114 index entries (Surah numbers and names in
/// so/ar/en). Names are normalised once when the index is built, so a
/// keystroke only compares short strings; no JSON is read while searching.
///
/// Matching (all offline):
/// - a number matches that Surah exactly (Western or Arabic-Indic digits);
/// - otherwise the query matches any name as a substring after
///   [normalizeForSearch] (case, spaces, hyphens, apostrophes, Arabic
///   diacritics and letter variants ignored), or after [looseLatinKey]
///   (Somali and English spellings: "Cimraan" / "Imran", "Faatixa" / "Fatiha").
///
/// Ranking: exact number, then names that start with the query (also after
/// the article al-/ال), then other matches; ties stay in Quran order.
final class SurahSearchIndex {
  SurahSearchIndex(List<SurahSummary> surahs)
    : _entries = [
        for (final s in surahs)
          (
            surah: s,
            keys: [
              for (final n in s.names.present) ...{
                normalizeForSearch(n),
                looseLatinKey(normalizeForSearch(n)),
              },
            ],
          ),
      ];

  final List<({SurahSummary surah, List<String> keys})> _entries;

  /// The indexed Surah with this number, or null.
  SurahSummary? byNumber(int number) {
    for (final e in _entries) {
      if (e.surah.number == number) return e.surah;
    }
    return null;
  }

  List<SurahSummary> search(String query) {
    final text = _withoutSurahWord(query).trim();
    final q = normalizeForSearch(text);
    if (q.isEmpty) return const [];
    // Digits only (any digit set): "2.5" or "-1" is not a Surah number
    // (Phase 22, BUG-02).
    final number = _digitsOnly.hasMatch(text) ? int.tryParse(q) : null;
    if (number != null) {
      return [
        for (final e in _entries)
          if (e.surah.number == number) e.surah,
      ];
    }
    final loose = looseLatinKey(q);
    final ranked = <(int, SurahSummary)>[];
    for (final e in _entries) {
      int? rank;
      for (final key in e.keys) {
        final needle = key.contains(q)
            ? q
            : (key.contains(loose) ? loose : null);
        if (needle == null) continue;
        final r = _startsWith(key, needle) ? 0 : 1;
        if (rank == null || r < rank) rank = r;
      }
      if (rank != null) ranked.add((rank, e.surah));
    }
    // List.sort is not stable: compare by number on ties.
    ranked.sort(
      (a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2.number - b.$2.number,
    );
    return [for (final (_, s) in ranked) s];
  }

  /// Loose keys of the word "Surah" in en/so/ar spellings. Users often type
  /// "Surah Yasin" or «سورة البقرة», but no index name contains the word
  /// (Phase 22, BUG-01). Only a leading word followed by more text is
  /// dropped, so "Sura" alone still searches as typed.
  static const _surahWords = {
    'surah', 'surat', 'sura', 'suratu', 'surad', 'surada', 'suradda', //
    'سوره', 'سورت',
  };

  static final _digitsOnly = RegExp(r'^[0-9\u0660-\u0669\u06F0-\u06F9]+$');

  static String _withoutSurahWord(String query) {
    final words = query.trim().split(RegExp(r'\s+'));
    if (words.length < 2) return query;
    final first = looseLatinKey(normalizeForSearch(words.first));
    return _surahWords.contains(first) ? words.skip(1).join(' ') : query;
  }

  static bool _startsWith(String key, String needle) =>
      key.startsWith(needle) || (_hasArticle(key) && key.startsWith(needle, 2));

  /// al-/ال, or the assimilated Latin forms an-, at-, as-, ad-, ar- …
  /// (normalised "annisa": "a" followed by a doubled consonant).
  static bool _hasArticle(String key) =>
      key.startsWith('al') ||
      key.startsWith('ال') ||
      (key.length > 3 && key[0] == 'a' && key[1] == key[2] && key[1] != 'a');
}

/// One-off search (builds a temporary index). Screens keep a
/// [SurahSearchIndex] instead.
List<SurahSummary> searchSurahs(List<SurahSummary> surahs, String query) =>
    SurahSearchIndex(surahs).search(query);
