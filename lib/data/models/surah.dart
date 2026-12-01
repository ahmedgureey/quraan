import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';

/// Text in the three supported languages.
@immutable
final class LocalizedText {
  const LocalizedText({required this.so, required this.ar, required this.en});

  final String so;
  final String ar;
  final String en;

  String of(AppLanguage language) => switch (language) {
    AppLanguage.so => so,
    AppLanguage.ar => ar,
    AppLanguage.en => en,
  };

  Iterable<String> get all => [so, ar, en];
}

enum RevelationType { makki, madani }

/// Explicit = stated by the verses; derived = lesson drawn by Tafsir.
/// See DATA_MODEL.md §5.2.
enum TeachingType { explicit, derived }

/// A verse-number reference (never verse text).
@immutable
final class VerseRef {
  const VerseRef(this.from, [int? to]) : to = to ?? from;

  final int from;
  final int to;
}

@immutable
final class Teaching {
  const Teaching({
    required this.id,
    required this.type,
    required this.text,
    required this.verses,
    this.sources = const [],
  });

  final String id;
  final TeachingType type;
  final LocalizedText text;
  final List<VerseRef> verses;
  final List<LocalizedText> sources;
}

/// What the Surah list and search need.
@immutable
final class SurahSummary {
  const SurahSummary({
    required this.number,
    required this.names,
    required this.revelation,
    required this.ayahCount,
  });

  final int number;

  /// `names.ar` is the Arabic name; `so`/`en` are transliterations.
  final LocalizedText names;
  final RevelationType revelation;
  final int ayahCount;
}

/// Everything shown on the Surah details screen.
///
/// Temporary in-memory shape for Phase 4. The final JSON-backed model
/// (DATA_MODEL.md §11) replaces it in the data-layer phase.
@immutable
final class SurahDetail {
  const SurahDetail({
    required this.summary,
    required this.overview,
    required this.overviewSources,
    required this.commands,
    required this.prohibitions,
    required this.isSample,
  });

  final SurahSummary summary;

  /// Paragraphs separated by a blank line.
  final LocalizedText overview;
  final List<LocalizedText> overviewSources;
  final List<Teaching> commands;
  final List<Teaching> prohibitions;

  /// True for placeholder content; the UI then shows a sample-content notice.
  final bool isSample;
}
