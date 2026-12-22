import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// A place in a Surah that survives a change of text size, screen width or
/// language: a block of the page (its ID) and how far into that block.
typedef ReadingPosition = ({String anchor, double fraction});

/// The Surah's unique ID, as in surah_index.json: 2 → "002".
String surahIdOf(int number) => number.toString().padLeft(3, '0');

/// The number of a valid Surah ID, or null.
int? surahNumberOf(Object? id) {
  if (id is! String || !_surahId.hasMatch(id)) return null;
  final number = int.parse(id);
  return number >= 1 && number <= kSurahCount ? number : null;
}

final _surahId = RegExp(r'^[0-9]{3}$');

/// Reads and writes the reader's own data (favorites, bookmarks, history,
/// reading positions, notes) in local key-value storage. Everything stays on
/// the device (PRIVACY_POLICY.md).
///
/// Reading never throws: missing, damaged or wrong-type values are skipped
/// entry by entry, so the valid rest is kept.
class UserDataRepository {
  UserDataRepository(this._prefs);

  final SharedPreferences _prefs;

  List<int> loadFavorites() => _loadSurahs(PrefKeys.favorites);
  List<int> loadBookmarks() => _loadSurahs(PrefKeys.bookmarks);
  List<int> loadRecents() =>
      _loadSurahs(PrefKeys.recents).take(kMaxRecentSurahs).toList();

  Future<bool> saveFavorites(Iterable<int> numbers) =>
      _prefs.setStringList(PrefKeys.favorites, _ids(numbers));
  Future<bool> saveBookmarks(Iterable<int> numbers) =>
      _prefs.setStringList(PrefKeys.bookmarks, _ids(numbers));
  Future<bool> saveRecents(Iterable<int> numbers) =>
      _prefs.setStringList(PrefKeys.recents, _ids(numbers));

  static List<String> _ids(Iterable<int> numbers) => [
    ...numbers.map(surahIdOf),
  ];

  /// Valid Surahs only, each once, in stored order.
  List<int> _loadSurahs(String key) {
    final value = _prefs.get(key);
    if (value is! List) return [];
    return {for (final id in value) ?surahNumberOf(id)}.toList();
  }

  Map<int, ReadingPosition> loadPositions() {
    final raw = _prefs.get(PrefKeys.positions);
    if (raw is! String) return {};
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return {};
    }
    if (json is! Map) return {};
    final positions = <int, ReadingPosition>{};
    json.forEach((id, value) {
      final number = surahNumberOf(id);
      if (number == null) return;
      if (value case [final String anchor, final num fraction]
          when fraction >= 0 && fraction <= 1) {
        positions[number] = (anchor: anchor, fraction: fraction.toDouble());
      }
    });
    return positions;
  }

  Future<bool> savePositions(Map<int, ReadingPosition> positions) =>
      _prefs.setString(
        PrefKeys.positions,
        jsonEncode({
          for (final MapEntry(key: number, value: p) in positions.entries)
            surahIdOf(number): [p.anchor, p.fraction],
        }),
      );

  /// Notes by Surah number, in Surah order.
  Map<int, String> loadNotes() => {
    for (var n = 1; n <= kSurahCount; n++)
      if (_prefs.get(PrefKeys.note(surahIdOf(n))) case final String text
          when text.trim().isNotEmpty)
        n: text,
  };

  Future<bool> saveNote(int number, String text) =>
      _prefs.setString(PrefKeys.note(surahIdOf(number)), text);

  Future<bool> deleteNote(int number) =>
      _prefs.remove(PrefKeys.note(surahIdOf(number)));
}
