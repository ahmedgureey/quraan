// Pure Dart (no Flutter import), like surah_search_index.dart.
import '../../core/utils/text_normalizer.dart';
import '../models/reference.dart';

/// Where a searchable text sits in a Surah.
enum TeachingSection { overview, commands, prohibitions }

/// One searchable text: a Surah's overview or one teaching, in one language.
final class TeachingDocument {
  const TeachingDocument({
    required this.surahNumber,
    required this.section,
    required this.text,
    this.itemId,
    this.title,
    this.verses = const [],
  });

  final int surahNumber;
  final TeachingSection section;

  /// The teaching's ID; null for the overview.
  final String? itemId;
  final String? title;
  final String text;

  /// The teaching's verse numbers; empty for the overview.
  final List<VerseRange> verses;
}

/// A match: the document and where the query was found, as offsets in the
/// original (not normalised) [TeachingDocument.title] or
/// [TeachingDocument.text], so the screen can highlight it.
final class TeachingHit {
  const TeachingHit({
    required this.document,
    required this.inTitle,
    required this.start,
    required this.end,
  });

  final TeachingDocument document;
  final bool inTitle;
  final int start;
  final int end;
}

/// Text search over the teachings of one language (SCREEN_FLOW.md §2.5).
/// Matching uses the same [normalizeForSearch] as Surah names: case,
/// Arabic diacritics, letter variants, spaces and punctuation are ignored.
final class TeachingSearchIndex {
  TeachingSearchIndex(
    Iterable<TeachingDocument> documents, {
    this.unreadable = const {},
  }) : _entries = [
         for (final d in documents)
           (
             document: d,
             title: d.title == null ? null : _Normalized(d.title!),
             text: _Normalized(d.text),
           ),
       ];

  /// Shorter queries would match almost every text.
  static const int minQueryLength = 3;

  /// Surahs whose file could not be read, so their text is not searched.
  final Set<int> unreadable;

  final List<
    ({TeachingDocument document, _Normalized? title, _Normalized text})
  >
  _entries;

  int get length => _entries.length;

  /// The teachings with these [ids], in the order of the index. Those that
  /// this build may not show, or could not read, are left out.
  List<TeachingDocument> teachings(Set<String> ids) => [
    for (final e in _entries)
      if (ids.contains(e.document.itemId)) e.document,
  ];

  /// Every matching document once (title first), in Surah and reading order.
  List<TeachingHit> search(String query) {
    final q = normalizeForSearch(query);
    if (q.length < minQueryLength) return const [];
    return [
      for (final e in _entries)
        if (e.title?.find(q) case (final s, final end))
          TeachingHit(document: e.document, inTitle: true, start: s, end: end)
        else if (e.text.find(q) case (final s, final end))
          TeachingHit(document: e.document, inTitle: false, start: s, end: end),
    ];
  }
}

/// A text and its normalised form, with each normalised code unit mapped
/// back to its place in the original.
final class _Normalized {
  _Normalized(this._original) {
    final original = _original;
    final buffer = StringBuffer();
    final it = original.runes.iterator;
    while (it.moveNext()) {
      // normalizeForSearch works rune by rune, so normalising one rune at a
      // time gives the same result and keeps the offsets.
      final n = normalizeForSearch(it.currentAsString);
      for (var i = 0; i < n.length; i++) {
        _starts.add(it.rawIndex);
        _ends.add(it.rawIndex + it.currentSize);
      }
      buffer.write(n);
    }
    _text = buffer.toString();
  }

  final String _original;
  late final String _text;
  final List<int> _starts = [];
  final List<int> _ends = [];

  /// The original range of the first match of normalised [query], widened
  /// to whole words, or null. Whole words keep Arabic vowel marks with their
  /// letter, and an Arabic word is never split into differently styled
  /// pieces (its letters would lose their joins).
  (int, int)? find(String query) {
    final i = _text.indexOf(query);
    if (i < 0) return null;
    var start = _starts[i];
    var end = _ends[i + query.length - 1];
    while (start > 0 && _isWordPart(_original.codeUnitAt(start - 1))) {
      start--;
    }
    while (end < _original.length && _isWordPart(_original.codeUnitAt(end))) {
      end++;
    }
    return (start, end);
  }

  /// Letters, digits and Arabic marks; not spaces or punctuation. (Code
  /// units: the app's texts use no letters outside the BMP.)
  static bool _isWordPart(int unit) =>
      normalizeForSearch(String.fromCharCode(unit)).isNotEmpty ||
      (unit >= 0x064B && unit <= 0x065F) ||
      unit == 0x0670 ||
      unit == 0x0640;
}
