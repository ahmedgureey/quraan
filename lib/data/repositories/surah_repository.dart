import 'dart:async';
import 'dart:collection';

import '../../core/constants/app_language.dart';
import '../../core/utils/text_normalizer.dart';
import '../content_exception.dart';
import '../models/content_metadata.dart';
import '../models/surah.dart';
import '../models/surah_summary.dart';
import '../models/verification.dart';
import '../services/local_json_service.dart';

/// The only way screens get content. Screens never read or parse JSON.
abstract interface class SurahRepository {
  /// Whether this build may display unverified content (dev builds only).
  bool get allowsUnverified;

  /// All Surahs in the index, in canonical order (index file only).
  Future<List<SurahSummary>> listSurahs();

  /// Full content of one Surah. Throws [ContentNotFoundException] when it is
  /// not in this build, [ContentUnverifiedException] when gated, and
  /// [ContentFormatException]/[UnsupportedSchemaException] for bad files.
  Future<Surah> surah(int number);

  /// True when the Surah is bundled and may be opened in this build.
  Future<bool> isAvailable(int number);

  /// Verification status from the index, or null if not bundled.
  Future<VerificationStatus?> verificationStatus(int number);

  /// Tafsir sources from metadata.json, by ID.
  Future<TafsirSource?> source(String id);

  /// Whether [surah]'s text may be shown in [language]. A verified Surah is
  /// approved as a whole, but each language is approved separately
  /// (DATA_MODEL.md §5.3): in a build that shows only verified content, a
  /// language whose translation is not `approved` is shown as unavailable,
  /// never replaced by another language.
  bool languageApproved(Surah surah, AppLanguage language);
}

/// [SurahRepository] backed by bundled JSON assets.
///
/// Performance: start-up reads only the small index and metadata files.
/// Surah files load on demand and are cached in a small LRU cache;
/// concurrent requests for the same Surah share one load.
class JsonSurahRepository implements SurahRepository {
  JsonSurahRepository({
    required this.service,
    required this.allowsUnverified,
    this.cacheSize = 8,
  });

  final LocalJsonService service;

  @override
  final bool allowsUnverified;

  /// Maximum number of parsed Surahs kept in memory.
  final int cacheSize;

  Future<SurahIndex>? _index;
  Future<ContentMetadata>? _metadata;
  final LinkedHashMap<int, Future<Surah>> _surahs = LinkedHashMap();

  // Small files loaded once; a failed load is forgotten so Retry works.
  Future<SurahIndex> _loadIndex() => _index ??= service.loadIndex().then(
    (index) => index,
    onError: (Object e, StackTrace s) {
      _index = null;
      Error.throwWithStackTrace(e, s);
    },
  );

  Future<ContentMetadata> _loadMetadata() =>
      _metadata ??= service.loadMetadata().then(
        (metadata) => metadata,
        onError: (Object e, StackTrace s) {
          _metadata = null;
          Error.throwWithStackTrace(e, s);
        },
      );

  /// Verified content opens everywhere. Pending Surahs contain no religious
  /// text, so they open everywhere too (showing "being prepared"). Other
  /// unverified content opens only when [allowsUnverified].
  bool _canOpen(SurahSummary s) =>
      allowsUnverified || s.status.isVerified || s.isPending;

  @override
  Future<List<SurahSummary>> listSurahs() async => (await _loadIndex()).surahs;

  @override
  Future<bool> isAvailable(int number) async {
    final entry = (await _loadIndex()).byNumber(number);
    return entry != null && _canOpen(entry);
  }

  @override
  Future<VerificationStatus?> verificationStatus(int number) async =>
      (await _loadIndex()).byNumber(number)?.status;

  @override
  Future<TafsirSource?> source(String id) async =>
      (await _loadMetadata()).source(id);

  @override
  bool languageApproved(Surah surah, AppLanguage language) =>
      allowsUnverified ||
      surah.isPending ||
      (surah.verification.translations[language]?.status.isApproved ?? false);

  @override
  Future<Surah> surah(int number) async {
    final entry = (await _loadIndex()).byNumber(number);
    if (entry == null) {
      throw ContentNotFoundException('Surah $number is not in this build');
    }
    if (!_canOpen(entry)) {
      throw ContentUnverifiedException(
        'Surah $number is ${entry.status.json}; this build shows only '
        'verified content',
        path: entry.path,
      );
    }

    final cached = _surahs.remove(number);
    if (cached != null) {
      _surahs[number] = cached; // mark as most recently used
      return cached;
    }
    final future = service.loadSurah(entry);
    _surahs[number] = future;
    if (_surahs.length > cacheSize) {
      // Evict the least recently used entry (its future is simply dropped).
      _surahs.remove(_surahs.keys.first)?.ignore();
    }
    try {
      final surah = await future;
      // The index status must match; never show content as more verified
      // than its file says.
      if (!allowsUnverified && !surah.status.isVerified && !surah.isPending) {
        throw ContentUnverifiedException(
          'Surah $number file is ${surah.status.json}',
          path: entry.path,
        );
      }
      return surah;
    } on Object {
      _surahs.remove(number)?.ignore(); // do not cache failures
      rethrow;
    }
  }
}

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

  List<SurahSummary> search(String query) {
    final q = normalizeForSearch(query);
    if (q.isEmpty) return const [];
    final number = int.tryParse(q);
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
