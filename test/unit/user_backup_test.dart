import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/data/models/app_settings.dart';
import 'package:hanuunkaquraanka/data/models/user_backup.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/data/repositories/user_data_repository.dart';
import 'package:hanuunkaquraanka/data/services/preferences_opener.dart';
import 'package:hanuunkaquraanka/data/validators/content_hash.dart';
import 'package:hanuunkaquraanka/features/backup/restore_backup.dart';
import 'package:hanuunkaquraanka/features/library/user_data_controller.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Comes with shared_preferences; needed to fake a failing store.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

/// Phase 27: the backup file, restoring it, and opening the storage.
class _FailsAt extends InMemorySharedPreferencesStore {
  _FailsAt(super.data, this.key) : super.withData();

  /// Writing this key fails until [healed].
  final String key;
  bool healed = false;

  @override
  Future<bool> setValue(String type, String key, Object value) async {
    if (key == 'flutter.${this.key}' && !healed) {
      healed = true; // so that putting the old value back works
      throw Exception('disk full');
    }
    return super.setValue(type, key, value);
  }
}

void main() {
  const UserData data = (
    favorites: [36, 2],
    bookmarks: [112, 1],
    recents: [1, 2, 3],
    positions: {2: (anchor: '002-c03', fraction: 0.25)},
    notes: {2: 'Qoraal "gaar" ah\nملاحظة 😀', 114: 'x'},
  );
  const settings = AppSettings(
    language: AppLanguage.ar,
    themeMode: ThemeMode.dark,
    textScale: 1.3,
    reading: ReadingPreferences(
      arabicFont: ArabicFont.amiri,
      lineHeight: 1.5,
      focusMode: true,
    ),
  );
  UserBackup backup({UserData d = data, AppSettings s = settings}) =>
      UserBackup(
        createdAt: DateTime.utc(2026, 12, 23, 9),
        data: d,
        settings: s,
        lastRead: 3,
      );

  Map<String, Object?> fileJson() =>
      jsonDecode(backup().encode()) as Map<String, Object?>;

  /// A file whose data was changed and whose checksum was made to fit.
  List<int> forged(void Function(Map<String, Object?> data) change) {
    final json = fileJson();
    final body = json['data']! as Map<String, Object?>;
    change(body);
    json['checksum'] = textHash(jsonEncode(body));
    return utf8.encode(jsonEncode(json));
  }

  Matcher refuses(BackupProblem problem) => throwsA(
    isA<BackupException>().having((e) => e.problem, 'problem', problem),
  );

  group('file', () {
    void same(UserBackup b) {
      expect(b.data.favorites, data.favorites);
      expect(b.data.bookmarks, data.bookmarks);
      expect(b.data.recents, data.recents);
      expect(b.data.positions, data.positions);
      expect(b.data.notes, data.notes);
      expect(b.settings, settings);
      expect(b.lastRead, 3);
      expect(b.createdAt, DateTime.utc(2026, 12, 23, 9));
    }

    test('everything survives a round trip', () {
      final bytes = utf8.encode(backup().encode());
      same(UserBackup.decode(bytes));
      same(UserBackup.decode([0xEF, 0xBB, 0xBF, ...bytes]));
      same(UserBackup.decode(utf8.encode(jsonEncode(fileJson())))); // re-spaced
      expect(backup().fileName, matches(r'^hanuunka-quraanka-2026-12-2\d'));
    });

    test('a file with options that were removed since still opens', () {
      same(
        UserBackup.decode(
          forged(
            (d) => (d['preferences']! as Map<String, Object?>)
              ..['readingWidth'] = 'wide'
              ..['keepAwake'] = true,
          ),
        ),
      );
    });

    test('an empty app can be backed up and read back', () {
      final empty = UserBackup(
        createdAt: DateTime(2026),
        data: (
          favorites: [],
          bookmarks: [],
          recents: [],
          positions: {},
          notes: {},
        ),
        settings: const AppSettings(),
        lastRead: null,
      );
      final b = UserBackup.decode(utf8.encode(empty.encode()));
      expect(b.settings, const AppSettings());
      expect(b.lastRead, isNull);
    });

    test('whatever the app has stored can be read back', () async {
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({
        PrefKeys.favorites: ['002', '002', 'x'],
        PrefKeys.positions: '{"002":["a",1],"003":["",0],"004":["b",2]}',
        PrefKeys.recents: [for (var i = 1; i < 60; i++) surahIdOf(i)],
        PrefKeys.note('002'): 'long ' * 4000,
      });
      final d = UserDataRepository(await SharedPreferences.getInstance())
          .load();
      final b = UserBackup.decode(utf8.encode(backup(d: d).encode()));
      expect(b.data.positions, {2: (anchor: 'a', fraction: 1.0)});
      expect(b.data.recents, hasLength(kMaxRecentSurahs));
    });

    test('a file that is not a backup is refused', () {
      for (final raw in [
        '',
        'hello',
        '[]',
        'null',
        '{}',
        '{"format":"x"}',
        '{"schemaVersion":2,"id":"002"}',
      ]) {
        expect(
          () => UserBackup.decode(utf8.encode(raw)),
          refuses(BackupProblem.notABackup),
          reason: raw,
        );
      }
      expect(
        () => UserBackup.decode([0xFF, 0xD8, 0xFF, 0xE0]),
        refuses(BackupProblem.notABackup),
      );
    });

    test('cut off at any length: refused, never half read', () {
      final bytes = utf8.encode(backup().encode());
      for (var n = 0; n < bytes.length - 1; n += 7) {
        expect(
          () => UserBackup.decode(bytes.sublist(0, n)),
          throwsA(isA<BackupException>()),
          reason: '$n bytes',
        );
      }
      expect(
        () => UserBackup.decode(bytes.sublist(0, bytes.length ~/ 2)),
        refuses(BackupProblem.damaged),
      );
    });

    test('a changed character is noticed', () {
      final text = backup().encode().replaceFirst('gaar', 'gaax');
      expect(
        () => UserBackup.decode(utf8.encode(text)),
        refuses(BackupProblem.damaged),
      );
    });

    test('a newer format says so', () {
      final json = fileJson()..['version'] = 2;
      expect(
        () => UserBackup.decode(utf8.encode(jsonEncode(json))),
        refuses(BackupProblem.newerVersion),
      );
    });

    test('invalid values are refused even with a fitting checksum', () {
      final cases = <String, void Function(Map<String, Object?>)>{
        'no such Surah': (d) => d['favorites'] = ['115'],
        'repeated': (d) => d['favorites'] = ['002', '002'],
        'not a list': (d) => d['bookmarks'] = '002',
        'too many recents': (d) =>
            d['recents'] = [for (var i = 1; i < 23; i++) surahIdOf(i)],
        'place outside': (d) => d['positions'] = {
          '002': ['a', 1.5],
        },
        'empty note': (d) => d['notes'] = {'002': ' '},
        'note is a number': (d) => d['notes'] = {'002': 3},
        'last read': (d) => d['lastReadSurah'] = 'x',
        'missing field': (d) => d.remove('notes'),
        // Surah content has no place in a backup.
        'religious content': (d) => d['surahs'] = {'002': <String, Object?>{}},
        'theme': (d) => (d['preferences']! as Map)['themeMode'] = 'pink',
        'text size': (d) => (d['preferences']! as Map)['textScale'] = 9,
        'switch': (d) => (d['preferences']! as Map)['focusMode'] = 1,
        'language': (d) => (d['preferences']! as Map)['language'] = 'fr',
        'extra preference': (d) => (d['preferences']! as Map)['x'] = 1,
      };
      cases.forEach((name, change) {
        expect(
          () => UserBackup.decode(forged(change)),
          refuses(BackupProblem.damaged),
          reason: name,
        );
      });
      expect(UserBackup.decode(forged((_) {})).lastRead, 3);
    });
  });

  group('restore', () {
    late UserDataController user;
    late SettingsController prefs;

    Future<void> start(
      Map<String, Object> stored, {
      SharedPreferencesStorePlatform? store,
    }) async {
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues(stored);
      if (store != null) SharedPreferencesStorePlatform.instance = store;
      final p = await SharedPreferences.getInstance();
      user = UserDataController(UserDataRepository(p));
      prefs = SettingsController(SettingsRepository(p));
      addTearDown(user.dispose);
      addTearDown(prefs.dispose);
    }

    final here = <String, Object>{
      PrefKeys.languageCode: 'so',
      PrefKeys.lastReadSurah: 9,
      PrefKeys.favorites: ['005', '002'],
      PrefKeys.positions: '{"002":["mine",0.5]}',
      PrefKeys.note('002'): 'mine',
      PrefKeys.note('007'): 'only here',
    };

    Future<Map<String, Object?>> stored() async {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      return {for (final k in p.getKeys()) k: p.get(k)};
    }

    Future<bool> restore(RestoreMode mode, {UserBackup? file}) =>
        restoreBackup(file ?? backup(), mode, userData: user, settings: prefs);

    test(
      'merge adds; nothing here is replaced; twice changes nothing',
      () async {
        await start(here);
        expect(backup().differingNotes(user.data), 1);
        expect(await restore(RestoreMode.merge), isTrue);
        expect(user.favorites, [2, 5, 36]);
        expect(user.bookmarks, [112, 1]);
        expect(user.notes, {2: 'mine', 7: 'only here', 114: 'x'});
        expect(user.position(2)!.anchor, 'mine');
        expect(prefs.settings, const AppSettings(language: AppLanguage.so));
        expect(prefs.lastReadSurah.value, 9);
        final once = await stored();
        expect(await restore(RestoreMode.merge), isTrue);
        expect(await stored(), once);
      },
    );

    test(
      'replace takes everything from the file, also after a restart',
      () async {
        await start(here);
        expect(await restore(RestoreMode.replace), isTrue);
        expect(user.notes, data.notes);
        expect(prefs.settings, settings);
        final p = await SharedPreferences.getInstance();
        await p.reload();
        final again = UserDataRepository(p).load();
        expect(again.notes, data.notes);
        expect(again.favorites, data.favorites);
        expect(again.positions, data.positions);
        expect(SettingsRepository(p).load(), settings);
        expect(SettingsRepository(p).loadLastReadSurah(), 3);
      },
    );

    test('a file without a language keeps the present one', () async {
      await start(here);
      await restore(RestoreMode.replace, file: backup(s: const AppSettings()));
      expect(prefs.settings.language, AppLanguage.so);
    });

    // Every value that restoring writes, in turn, cannot be stored.
    for (final key in [
      PrefKeys.note('114'),
      PrefKeys.favorites,
      PrefKeys.recents,
      PrefKeys.positions,
      PrefKeys.themeMode,
      PrefKeys.arabicFont,
      PrefKeys.lastReadSurah,
    ]) {
      test('$key cannot be stored: everything is as before', () async {
        await start(
          {},
          store: _FailsAt({
            for (final e in here.entries) 'flutter.${e.key}': e.value,
          }, key),
        );
        final before = user.data;
        expect(await restore(RestoreMode.replace), isFalse);
        expect(user.notes, before.notes);
        expect(user.favorites, [2, 5]);
        expect(prefs.settings, const AppSettings(language: AppLanguage.so));
        expect(prefs.lastReadSurah.value, 9);
        final p = await SharedPreferences.getInstance();
        await p.reload();
        final now = UserDataRepository(p).load();
        expect(now.notes, before.notes);
        expect(now.favorites, before.favorites);
        expect(now.positions, before.positions);
        expect(
          SettingsRepository(p).load(),
          const AppSettings(language: AppLanguage.so),
        );
      });
    }
  });

  group('opening the storage', () {
    test('works: the real store', () async {
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({PrefKeys.languageCode: 'so'});
      final r = await openPreferences();
      expect(r.available, isTrue);
      expect(r.prefs.get(PrefKeys.languageCode), 'so');
    });

    test('fails once: tried again', () async {
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({});
      var n = 0;
      final r = await openPreferences(
        open: () => n++ == 0
            ? Future.error(Exception('busy'))
            : SharedPreferences.getInstance(),
      );
      expect(r.available, isTrue);
    });

    for (final (name, open) in <(String, Future<SharedPreferences> Function())>[
      ('an exception', () => Future.error(Exception('x'))),
      ('an error', () => Future.error(StateError('x'))),
      (
        'no answer',
        () => Future.delayed(const Duration(days: 1), () => throw 1),
      ),
    ]) {
      test('$name: starts without it, and every save says no', () async {
        final r = await openPreferences(
          open: open,
          timeout: const Duration(milliseconds: 20),
        );
        expect(r.available, isFalse);
        final user = UserDataController(UserDataRepository(r.prefs));
        addTearDown(user.dispose);
        expect(await user.setFavorite(2, on: true), isFalse);
        expect(await user.setNote(2, 'x'), isFalse);
        final s = SettingsController(SettingsRepository(r.prefs));
        addTearDown(s.dispose);
        await s.setThemeMode(ThemeMode.dark);
        expect(s.settings.themeMode, ThemeMode.dark);
        expect(s.lastSaveFailed, isTrue);
      });
    }
  });
}
