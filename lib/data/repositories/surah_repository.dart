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
          : s.names.present.any((n) => normalizeForSearch(n).contains(q)))
        s,
  ];
}
