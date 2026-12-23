import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// A place in a Surah that survives a change of text size, screen width or
/// language: a block of the page (its ID) and how far into that block.
typedef ReadingPosition = ({String anchor, double fraction});

/// Everything the reader created or did. Lists hold Surah numbers: bookmarks
/// and recents newest first, each number once.
typedef UserData = ({
  List<int> favorites,
  List<int> bookmarks,
  List<int> recents,
  Map<int, ReadingPosition> positions,
  Map<int, String> notes,
});

/// The Surah's unique ID, as in surah_index.json: 2 → "002".
String surahIdOf(int number) => number.toString().padLeft(3, '0');

/// The number of a valid Surah ID, or null.
int? surahNumberOf(Object? id) {
  if (id is! String || !_surahId.hasMatch(id)) return null;
  final number = int.parse(id);
  return number >= 1 && number <= kSurahCount ? number : null;
}

final _surahId = RegExp(r'^[0-9]{3}$');

/// A stored position (`[anchor, fraction]`), or null if it is not valid.
/// Backup files use the same form and the same rule.
ReadingPosition? readingPositionOf(Object? json) => switch (json) {
  [final String anchor, final num fraction]
      when anchor.isNotEmpty && fraction >= 0 && fraction <= 1 =>
    (anchor: anchor, fraction: fraction.toDouble()),
  _ => null,
};

/// Reads and writes the reader's own data (favorites, bookmarks, history,
/// reading positions, notes) in local key-value storage. Everything stays on
/// the device (PRIVACY_POLICY.md).
///
/// Reading never throws: missing, damaged or wrong-type values are skipped
/// entry by entry, so the valid rest is kept. A damaged value is never lost
/// either: before it is first overwritten, its raw form is copied to a
/// `recovery.v1.` key, which only the reader can delete.
class UserDataRepository {
  UserDataRepository(this._prefs) {
    _data = (
      favorites: _surahs(PrefKeys.favorites),
      bookmarks: _surahs(PrefKeys.bookmarks),
      recents: _surahs(PrefKeys.recents).take(kMaxRecentSurahs).toList(),
      positions: _positions(),
      notes: _notes(),
    );
  }

  final SharedPreferences _prefs;
  late final UserData _data;

  /// Keys whose stored value is damaged, wholly or in part, and has not been
  /// copied yet.
  final Set<String> _damaged = {};

  /// What was stored when the app started.
  UserData load() => _data;

  /// Valid Surahs only, each once, in stored order.
  List<int> _surahs(String key) {
    final value = _prefs.get(key);
    if (value == null) return [];
    if (value is! List) {
      _damaged.add(key);
      return [];
    }
    final numbers = {for (final id in value) ?surahNumberOf(id)};
    // A repeated entry loses nothing; an invalid one is kept for recovery.
    if (value.any((id) => surahNumberOf(id) == null)) _damaged.add(key);
    return numbers.toList();
  }

  Map<int, ReadingPosition> _positions() {
    final raw = _prefs.get(PrefKeys.positions);
    if (raw == null) return {};
    Object? json;
    try {
      json = raw is String ? jsonDecode(raw) : null;
    } on FormatException {
      json = null;
    }
    if (json is! Map) {
      _damaged.add(PrefKeys.positions);
      return {};
    }
    final positions = <int, ReadingPosition>{};
    json.forEach((id, value) {
      final number = surahNumberOf(id);
      final position = readingPositionOf(value);
      if (number == null || position == null) {
        _damaged.add(PrefKeys.positions);
      } else {
        positions[number] = position;
      }
    });
    return positions;
  }

  /// Notes by Surah number, in Surah order.
  Map<int, String> _notes() {
    final notes = <int, String>{};
    for (var n = 1; n <= kSurahCount; n++) {
      final key = PrefKeys.note(surahIdOf(n));
      final value = _prefs.get(key);
      if (value is String) {
        if (value.trim().isNotEmpty) notes[n] = value;
      } else if (value != null) {
        _damaged.add(key);
      }
    }
    return notes;
  }

  // --- Damaged values -------------------------------------------------------

  Iterable<String> get _recoveryKeys =>
      _prefs.getKeys().where((k) => k.startsWith(PrefKeys.recoveryPrefix));

  /// The raw form of every value that could not be read completely, still in
  /// place or already copied, one per line; null when there is none.
  String? unreadableData() {
    final lines = [
      for (final key in _damaged.toList()..sort())
        '$key = ${jsonEncode(_prefs.get(key))}',
      for (final key in _recoveryKeys.toList()..sort())
        '${key.substring(PrefKeys.recoveryPrefix.length)} = '
            '${_prefs.get(key)}',
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }

  /// Deletes what [unreadableData] shows. Only on the reader's request. The
  /// valid part of a damaged value is written back in [current].
  Future<bool> deleteUnreadable(UserData current) async {
    var done = true;
    for (final key in _damaged.toList()) {
      final cleaned = await switch (key) {
        PrefKeys.favorites => _prefs.setStringList(
          PrefKeys.favorites,
          _ids(current.favorites),
        ),
        PrefKeys.bookmarks => _prefs.setStringList(
          PrefKeys.bookmarks,
          _ids(current.bookmarks),
        ),
        PrefKeys.recents => _prefs.setStringList(
          PrefKeys.recents,
          _ids(current.recents),
        ),
        PrefKeys.positions => _prefs.setString(
          PrefKeys.positions,
          _encode(current.positions),
        ),
        _ => _prefs.remove(key), // a note that is not text
      };
      if (cleaned) {
        _damaged.remove(key);
      } else {
        done = false;
      }
    }
    for (final key in _recoveryKeys.toList()) {
      done = await _prefs.remove(key) && done;
    }
    return done;
  }

  /// Must succeed before the value of [key] is replaced.
  Future<bool> _keepDamaged(String key) async {
    if (!_damaged.contains(key)) return true;
    // A second damage of the same key must not replace the first copy.
    var copy = '${PrefKeys.recoveryPrefix}$key';
    for (var i = 2; _prefs.containsKey(copy); i++) {
      copy = '${PrefKeys.recoveryPrefix}$key.$i';
    }
    if (!await _prefs.setString(copy, jsonEncode(_prefs.get(key)))) {
      return false;
    }
    _damaged.remove(key);
    return true;
  }

  // --- Writing --------------------------------------------------------------

  static List<String> _ids(Iterable<int> numbers) => [
    ...numbers.map(surahIdOf),
  ];

  static String _encode(Map<int, ReadingPosition> positions) => jsonEncode({
    for (final MapEntry(key: number, value: p) in positions.entries)
      surahIdOf(number): [p.anchor, p.fraction],
  });

  Future<bool> saveFavorites(Iterable<int> numbers) async =>
      await _keepDamaged(PrefKeys.favorites) &&
      await _prefs.setStringList(PrefKeys.favorites, _ids(numbers));

  Future<bool> saveBookmarks(Iterable<int> numbers) async =>
      await _keepDamaged(PrefKeys.bookmarks) &&
      await _prefs.setStringList(PrefKeys.bookmarks, _ids(numbers));

  Future<bool> saveRecents(Iterable<int> numbers) async =>
      await _keepDamaged(PrefKeys.recents) &&
      await _prefs.setStringList(PrefKeys.recents, _ids(numbers));

  Future<bool> savePositions(Map<int, ReadingPosition> positions) async =>
      await _keepDamaged(PrefKeys.positions) &&
      await _prefs.setString(PrefKeys.positions, _encode(positions));

  Future<bool> saveNote(int number, String text) async =>
      await _keepDamaged(PrefKeys.note(surahIdOf(number))) &&
      await _prefs.setString(PrefKeys.note(surahIdOf(number)), text);

  Future<bool> deleteNote(int number) async =>
      await _keepDamaged(PrefKeys.note(surahIdOf(number))) &&
      await _prefs.remove(PrefKeys.note(surahIdOf(number)));

  /// Stores all of [next] in place of [previous]. Stops at the first value
  /// that cannot be stored and returns false; the caller then puts
  /// [previous] back. Notes that are no longer wanted are deleted last.
  Future<bool> replaceAll(UserData previous, UserData next) async {
    for (final MapEntry(key: number, value: text) in next.notes.entries) {
      if (!await saveNote(number, text)) return false;
    }
    if (!await saveFavorites(next.favorites) ||
        !await saveBookmarks(next.bookmarks) ||
        !await saveRecents(next.recents) ||
        !await savePositions(next.positions)) {
      return false;
    }
    for (final number in previous.notes.keys) {
      if (!next.notes.containsKey(number) && !await deleteNote(number)) {
        return false;
      }
    }
    return true;
  }
}
