import 'dart:async';
import 'dart:collection';

import '../../core/constants/app_language.dart';
import '../content_exception.dart';
import '../models/content_metadata.dart';
import '../models/reminder.dart';
import '../models/surah.dart';
import '../models/surah_education.dart';
import '../models/surah_summary.dart';
import '../models/topic.dart';
import '../models/verification.dart';
import '../services/local_json_service.dart';
import 'teaching_search_index.dart';

export 'surah_search_index.dart';
export 'teaching_search_index.dart';

/// The only way screens get content. Screens never read or parse JSON.
abstract interface class SurahRepository {
  /// Whether this build may display unverified content (dev builds only).
  bool get allowsUnverified;

  /// All Surahs in the index, in canonical order (index file only).
  Future<List<SurahSummary>> listSurahs();

  /// Index entries that could not be read and are missing from [listSurahs].
  /// Screens must tell the reader when there are any.
  Future<List<ContentException>> indexProblems();

  /// Full content of one Surah. Throws [ContentNotFoundException] when it is
  /// not in this build, [ContentUnverifiedException] when gated, and
  /// [ContentFormatException]/[UnsupportedSchemaException] for bad files.
  Future<Surah> surah(int number);

  /// The Surah's educational sections (introduction, themes, lessons …), or
  /// `null` when there are none, or when this build may not show them. They
  /// have their own review record: an approved Surah does not approve them.
  Future<SurahEducation?> education(int number);

  /// Like [languageApproved], for the educational sections.
  bool educationLanguageApproved(
    SurahEducation education,
    AppLanguage language,
  );

  /// The short reminders that this build may show in [language], in file
  /// order. Empty until they are approved: the file, the language and the
  /// Surah each reminder comes from all pass the usual gates.
  Future<List<Reminder>> reminders(AppLanguage language);

  /// The topics that this build may show in [language], in file order. Empty
  /// until the file and the language are approved; topics without a Surah
  /// that may be opened are left out. The teachings themselves come from
  /// [teachingSearchIndex], with its gates.
  Future<List<Topic>> topics(AppLanguage language);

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

  /// Text search over the overviews and teachings in [language]: only what
  /// this build may show (the same gates as [surah] and
  /// [languageApproved]). Built on first use and kept for the session.
  Future<TeachingSearchIndex> teachingSearchIndex(AppLanguage language);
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
  final Map<AppLanguage, Future<TeachingSearchIndex>> _teachingIndexes = {};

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
  Future<List<ContentException>> indexProblems() async =>
      (await _loadIndex()).problems;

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
  Future<SurahEducation?> education(int number) async {
    final entry = (await _loadIndex()).byNumber(number);
    if (entry == null || !_canOpen(entry)) return null;
    final SurahEducation education;
    try {
      education = await service.loadEducation(entry);
    } on ContentNotFoundException {
      return null; // not written yet
    }
    return allowsUnverified || education.verification.status.isVerified
        ? education
        : null;
  }

  @override
  bool educationLanguageApproved(
    SurahEducation education,
    AppLanguage language,
  ) =>
      allowsUnverified ||
      (education.verification.translations[language]?.status.isApproved ??
          false);

  /// The gate of a file that has one review record for all its texts.
  bool _fileApproved(Verification v, AppLanguage language) =>
      allowsUnverified ||
      (v.status.isVerified &&
          (v.translations[language]?.status.isApproved ?? false));

  @override
  Future<List<Topic>> topics(AppLanguage language) async {
    final file = await service.loadTopics();
    if (!_fileApproved(file.verification, language)) return const [];
    final open = {
      for (final s in (await _loadIndex()).surahs)
        if (_canOpen(s)) s.id,
    };
    return [
      for (final t in file.topics)
        if (t.name.of(language) != null &&
            t.teachings.any((id) => open.contains(id.substring(0, 3))))
          t,
    ];
  }

  @override
  Future<List<Reminder>> reminders(AppLanguage language) async {
    final file = await service.loadReminders();
    if (!_fileApproved(file.verification, language)) return const [];
    final index = await _loadIndex();
    return [
      for (final r in file.items)
        if (index.byNumber(r.surahNumber) case final surah?
            when _canOpen(surah) && r.text.of(language) != null)
          r,
    ];
  }

  @override
  Future<TeachingSearchIndex> teachingSearchIndex(AppLanguage language) =>
      _teachingIndexes[language] ??= _buildTeachingIndex(language).then(
        (index) {
          // Incomplete: try the unreadable files again next time.
          if (index.unreadable.isNotEmpty) _teachingIndexes.remove(language);
          return index;
        },
        onError: (Object e, StackTrace s) {
          _teachingIndexes.remove(language); // so Retry works
          Error.throwWithStackTrace(e, s);
        },
      );

  /// Reads every Surah file once (about 48 ms for all 114 in AOT, Phase 20)
  /// without filling the LRU cache, and keeps only the text of [language].
  /// A file that cannot be read is left out and named in the index.
  Future<TeachingSearchIndex> _buildTeachingIndex(AppLanguage language) async {
    final entries = [
      for (final e in (await _loadIndex()).surahs)
        if (_canOpen(e) && !e.isPending) e,
    ];
    final unreadable = <int>{};
    final loaded = await Future.wait(
      entries.map((entry) async {
        try {
          return await service.loadSurah(entry);
        } on ContentException {
          unreadable.add(entry.number);
          return null;
        }
      }),
    );
    final surahs = loaded.nonNulls;
    if (surahs.isEmpty && unreadable.isNotEmpty) {
      throw const ContentFormatException('no Surah file could be read');
    }
    return TeachingSearchIndex([
      for (final surah in surahs)
        if ((allowsUnverified || surah.status.isVerified) &&
            languageApproved(surah, language)) ...[
          if (surah.overview.text.of(language) case final text?)
            TeachingDocument(
              surahNumber: surah.number,
              section: TeachingSection.overview,
              text: text,
            ),
          for (final (section, items) in [
            (TeachingSection.commands, surah.commands),
            (TeachingSection.prohibitions, surah.prohibitions),
          ])
            for (final t in items)
              if (t.explanation.of(language) case final text?)
                TeachingDocument(
                  surahNumber: surah.number,
                  section: section,
                  itemId: t.id,
                  title: t.title.of(language),
                  verses: t.verses,
                  text: text,
                ),
        ],
    ], unreadable: unreadable);
  }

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
