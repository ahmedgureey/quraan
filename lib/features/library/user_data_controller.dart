import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../data/repositories/user_data_repository.dart';

/// The reader's favorites, bookmarks, history, reading positions and notes.
///
/// Changes show at once and are then stored. Every method that stores
/// something returns whether it was stored, so the screen can say when it
/// was not. Kept apart from the settings: a change here rebuilds only the
/// widgets that listen to it, never the whole app.
class UserDataController extends ChangeNotifier {
  UserDataController(this._repository) {
    _show(_repository.load());
  }

  final UserDataRepository _repository;
  late List<int> _favorites;
  late List<int> _bookmarks;
  late List<int> _recents;
  late Map<int, ReadingPosition> _positions;
  late Map<int, String> _notes;

  void _show(UserData data) {
    _favorites = [...data.favorites];
    _bookmarks = [...data.bookmarks];
    _recents = [...data.recents];
    _positions = {...data.positions};
    _notes = {
      for (final n in data.notes.keys.toList()..sort()) n: data.notes[n]!,
    };
  }

  /// A copy of everything, for a backup.
  UserData get data => (
    favorites: [..._favorites],
    bookmarks: [..._bookmarks],
    recents: [..._recents],
    positions: {..._positions},
    notes: {..._notes},
  );

  /// Puts [next] in place of everything (restoring a backup). If anything
  /// cannot be stored, what was there before is put back and the result is
  /// false.
  Future<bool> replaceAll(UserData next) async {
    final previous = data;
    if (await _saved(() => _repository.replaceAll(previous, next))) {
      _show(next);
      notifyListeners();
      return true;
    }
    await _saved(() => _repository.replaceAll(next, previous));
    notifyListeners();
    return false;
  }

  /// Saved values that could not be read, as raw text, or null.
  String? get unreadableData => _repository.unreadableData();

  /// Only when the reader asks for it, in a confirmed dialog.
  Future<bool> deleteUnreadableData() async {
    final deleted = await _saved(() => _repository.deleteUnreadable(data));
    notifyListeners();
    return deleted;
  }

  /// Favorite Surahs, in Surah order.
  List<int> get favorites => [..._favorites]..sort();

  /// Bookmarked Surahs, newest first.
  List<int> get bookmarks => List.unmodifiable(_bookmarks);

  /// Opened Surahs, newest first, each once, at most [kMaxRecentSurahs].
  List<int> get recents => List.unmodifiable(_recents);

  /// Notes by Surah number, in Surah order.
  Map<int, String> get notes => Map.unmodifiable(_notes);

  bool isFavorite(int number) => _favorites.contains(number);
  bool isBookmarked(int number) => _bookmarks.contains(number);
  String? note(int number) => _notes[number];
  ReadingPosition? position(int number) => _positions[number];

  Future<bool> setFavorite(int number, {required bool on}) {
    _check(number);
    if (isFavorite(number) == on) return Future.value(true);
    _favorites = _with(_favorites, number, on: on);
    notifyListeners();
    return _saved(() => _repository.saveFavorites(_favorites));
  }

  Future<bool> setBookmark(int number, {required bool on}) {
    _check(number);
    if (isBookmarked(number) == on) return Future.value(true);
    _bookmarks = _with(_bookmarks, number, on: on);
    notifyListeners();
    return _saved(() => _repository.saveBookmarks(_bookmarks));
  }

  /// Puts back a list the reader just changed ("Undo"), in its old order.
  Future<bool> restoreBookmarks(List<int> numbers) {
    _bookmarks = [...numbers];
    notifyListeners();
    return _saved(() => _repository.saveBookmarks(_bookmarks));
  }

  /// Called when a Surah has opened: moves it to the top of the history.
  Future<bool> addRecent(int number) {
    _check(number);
    if (_recents.firstOrNull == number) return Future.value(true);
    _recents = _with(
      _recents,
      number,
      on: true,
    ).take(kMaxRecentSurahs).toList();
    notifyListeners();
    return _saved(() => _repository.saveRecents(_recents));
  }

  Future<bool> clearRecents() {
    _recents = [];
    notifyListeners();
    return _saved(() => _repository.saveRecents(_recents));
  }

  /// Remembers the place in a Surah; null forgets it (start of the page, or
  /// read to the end). Not announced: nothing on screen shows it.
  Future<bool> setPosition(int number, ReadingPosition? position) {
    _check(number);
    if (_positions[number] == position) return Future.value(true);
    _positions = {..._positions}..remove(number);
    if (position != null) _positions[number] = position;
    return _saved(() => _repository.savePositions(_positions));
  }

  Future<bool> clearPositions() {
    _positions = {};
    return _saved(() => _repository.savePositions(_positions));
  }

  /// Stores [text] as the note of Surah [number]; blank text deletes the
  /// note. If storing fails, the previous note stays, so the screen never
  /// shows a note as saved that would be gone after a restart.
  Future<bool> setNote(int number, String text) async {
    _check(number);
    final blank = text.trim().isEmpty;
    final saved = await _saved(
      () => blank
          ? _repository.deleteNote(number)
          : _repository.saveNote(number, text),
    );
    if (!saved) return false;
    final all = {..._notes}..remove(number);
    if (!blank) all[number] = text;
    _notes = {for (final n in all.keys.toList()..sort()) n: all[n]!};
    notifyListeners();
    return true;
  }

  /// [list] with [number] at the front, or without it: never twice.
  static List<int> _with(List<int> list, int number, {required bool on}) => [
    if (on) number,
    for (final n in list)
      if (n != number) n,
  ];

  static void _check(int number) =>
      RangeError.checkValueInInterval(number, 1, kSurahCount, 'number');

  static Future<bool> _saved(Future<bool> Function() save) async {
    try {
      return await save();
    } on Exception {
      return false;
    }
  }
}
