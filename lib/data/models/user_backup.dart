import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;

import '../../core/constants/app_constants.dart';
import '../repositories/user_data_repository.dart';
import '../validators/content_hash.dart';
import 'app_settings.dart';

/// Why a chosen file is not restored.
enum BackupProblem {
  /// Not a backup of this app at all.
  notABackup,

  /// Made by a newer version of the app.
  newerVersion,

  /// A backup, but changed or cut off since it was made.
  damaged,
}

final class BackupException implements Exception {
  const BackupException(this.problem, this.message);

  final BackupProblem problem;

  /// For developers; the screen shows a localized text per [problem].
  final String message;

  @override
  String toString() => 'BackupException(${problem.name}): $message';
}

/// The reader's own data and preferences as one text file
/// (BACKUP_RESTORE_REPORT.md). It never holds Surah content: a file with
/// anything else in it is refused, so a backup cannot change the religious
/// text of the app.
///
/// A file is accepted whole or not at all. The rules for each value are the
/// ones the app uses for its own storage, so every backup it writes can be
/// read back.
final class UserBackup {
  const UserBackup({
    required this.createdAt,
    required this.data,
    required this.settings,
    required this.lastRead,
  });

  // Keeps the app's first name, so files saved before the change still open.
  static const String format = 'hanuunka-quraanka-backup';
  static const int version = 1;

  final DateTime createdAt;
  final UserData data;
  final AppSettings settings;
  final int? lastRead;

  /// The date in the reader's own time zone, YYYY-MM-DD.
  String get date => _day(createdAt.toLocal());

  static String _day(DateTime d) =>
      '${'${d.year}'.padLeft(4, '0')}-${'${d.month}'.padLeft(2, '0')}-'
      '${'${d.day}'.padLeft(2, '0')}';

  String get fileName => 'hanunka-quranka-$date.json';

  String encode() {
    final body = _encodeData();
    return const JsonEncoder.withIndent('  ').convert({
      'format': format,
      'version': version,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'checksum': textHash(jsonEncode(body)),
      'data': body,
    });
  }

  Map<String, Object?> _encodeData() => {
    'favorites': [...data.favorites.map(surahIdOf)],
    'bookmarks': [...data.bookmarks.map(surahIdOf)],
    'recents': [...data.recents.map(surahIdOf)],
    'positions': {
      for (final MapEntry(:key, :value) in data.positions.entries)
        surahIdOf(key): [value.anchor, value.fraction],
    },
    'notes': {
      for (final MapEntry(:key, :value) in data.notes.entries)
        surahIdOf(key): value,
    },
    'lastReadSurah': lastRead == null ? null : surahIdOf(lastRead!),
    'preferences': {
      'language': settings.language?.code,
      'themeMode': settings.themeMode.name,
      'textScale': settings.textScale,
      'arabicFont': settings.reading.arabicFont.name,
      'lineHeight': settings.reading.lineHeight,
      'focusMode': settings.reading.focusMode,
    },
  };

  /// Reads and checks a file. Throws [BackupException]; changes nothing.
  static UserBackup decode(List<int> bytes) {
    final Object? json;
    try {
      // A text editor may have put a byte order mark in front.
      final hasBom =
          bytes.length >= 3 &&
          bytes[0] == 0xEF &&
          bytes[1] == 0xBB &&
          bytes[2] == 0xBF;
      json = jsonDecode(utf8.decode(hasBom ? bytes.sublist(3) : bytes));
    } on FormatException catch (e) {
      // A cut-off backup is no longer JSON; say "damaged" when it is ours.
      final head = String.fromCharCodes(bytes.take(200));
      throw BackupException(
        head.contains(format)
            ? BackupProblem.damaged
            : BackupProblem.notABackup,
        e.message,
      );
    }
    if (json is! Map<String, Object?> || json['format'] != format) {
      throw const BackupException(BackupProblem.notABackup, 'no format mark');
    }
    final found = json['version'];
    if (found is int && found > version) {
      throw BackupException(BackupProblem.newerVersion, 'version $found');
    }
    final body = json['data'];
    if (found != version ||
        body is! Map<String, Object?> ||
        json['checksum'] != textHash(jsonEncode(body))) {
      throw const BackupException(BackupProblem.damaged, 'checksum');
    }
    final createdAt = _Reader.date(json['createdAt']);
    _Reader.keys(json, {
      'format',
      'version',
      'createdAt',
      'checksum',
      'data',
    }, 'file');
    _Reader.keys(body, {
      'favorites',
      'bookmarks',
      'recents',
      'positions',
      'notes',
      'lastReadSurah',
      'preferences',
    }, 'data');
    final lastRead = body['lastReadSurah'];
    return UserBackup(
      createdAt: createdAt,
      data: (
        favorites: _Reader.surahs(body['favorites'], 'favorites'),
        bookmarks: _Reader.surahs(body['bookmarks'], 'bookmarks'),
        recents: _Reader.surahs(
          body['recents'],
          'recents',
          max: kMaxRecentSurahs,
        ),
        positions: _Reader.bySurah(
          body['positions'],
          'positions',
          readingPositionOf,
        ),
        notes: _Reader.bySurah(
          body['notes'],
          'notes',
          (v) => v is String && v.trim().isNotEmpty ? v : null,
        ),
      ),
      lastRead: lastRead == null
          ? null
          : _Reader.need(surahNumberOf(lastRead), 'lastReadSurah'),
      settings: _Reader.settings(body['preferences']),
    );
  }

  /// This device's data with the file's added to it. What the reader already
  /// has here is never replaced: where both have a note or a place in the
  /// same Surah, this device's stays.
  UserData mergedInto(UserData here) => (
    favorites: {...here.favorites, ...data.favorites}.toList(),
    bookmarks: {...here.bookmarks, ...data.bookmarks}.toList(),
    recents: {...here.recents, ...data.recents}.take(kMaxRecentSurahs).toList(),
    positions: {...data.positions, ...here.positions},
    notes: {...data.notes, ...here.notes},
  );

  /// Surahs with a note here and a different one in the file.
  int differingNotes(UserData here) => data.notes.entries
      .where((e) => here.notes.containsKey(e.key))
      .where((e) => here.notes[e.key] != e.value)
      .length;
}

/// Strict readers: anything unexpected refuses the whole file.
abstract final class _Reader {
  static Never _fail(String where) =>
      throw BackupException(BackupProblem.damaged, 'invalid $where');

  static T need<T extends Object>(T? value, String where) =>
      value ?? _fail(where);

  static void keys(Map<String, Object?> map, Set<String> names, String where) {
    if (map.length != names.length || !names.containsAll(map.keys)) {
      _fail('$where: fields');
    }
  }

  static DateTime date(Object? value) =>
      need(value is String ? DateTime.tryParse(value) : null, 'createdAt');

  static List<int> surahs(Object? value, String where, {int? max}) {
    if (value is! List) _fail(where);
    final numbers = [for (final id in value) need(surahNumberOf(id), where)];
    if (numbers.toSet().length != numbers.length ||
        numbers.length > (max ?? kSurahCount)) {
      _fail(where);
    }
    return numbers;
  }

  static Map<int, T> bySurah<T extends Object>(
    Object? value,
    String where,
    T? Function(Object?) read,
  ) {
    if (value is! Map<String, Object?>) _fail(where);
    return {
      for (final MapEntry(:key, value: v) in value.entries)
        need(surahNumberOf(key), where): need(read(v), where),
    };
  }

  static AppSettings settings(Object? value) {
    const where = 'preferences';
    if (value is! Map<String, Object?>) _fail(where);
    // Older files also hold a text width and a keep-screen-on switch, options
    // that were removed: such a file still opens and the values are ignored.
    keys(
      {...value}
        ..remove('readingWidth')
        ..remove('keepAwake'),
      {
        'language',
        'themeMode',
        'textScale',
        'arabicFont',
        'lineHeight',
        'focusMode',
      },
      where,
    );
    T one<T extends Enum>(List<T> values, String key) =>
        need(values.asNameMap()[value[key]], key);
    double step(List<double> steps, String key) {
      final v = value[key];
      return v is num && steps.contains(v.toDouble())
          ? v.toDouble()
          : _fail(key);
    }

    bool flag(String key) => switch (value[key]) {
      final bool v => v,
      _ => _fail(key),
    };
    final code = value['language'];
    return AppSettings(
      language: code == null
          ? null
          : need(
              code is String ? AppLanguage.fromCode(code) : null,
              'language',
            ),
      themeMode: one(ThemeMode.values, 'themeMode'),
      textScale: step(kTextScaleSteps, 'textScale'),
      reading: ReadingPreferences(
        arabicFont: one(ArabicFont.values, 'arabicFont'),
        lineHeight: step(kLineHeightSteps, 'lineHeight'),
        focusMode: flag('focusMode'),
      ),
    );
  }
}
