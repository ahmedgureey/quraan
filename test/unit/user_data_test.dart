import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/utils/random_surah.dart';
import 'package:hanuunkaquraanka/core/utils/text_direction.dart';
import 'package:hanuunkaquraanka/data/repositories/user_data_repository.dart';
import 'package:hanuunkaquraanka/features/library/user_data_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Comes with shared_preferences; needed to fake a failing store.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

/// A device whose storage refuses every write.
class _BrokenStore extends InMemorySharedPreferencesStore {
  _BrokenStore() : super.empty();
  @override
  Future<bool> setValue(String type, String key, Object value) async => false;
  @override
  Future<bool> remove(String key) => throw Exception('disk error');
}

class _RefusesCopies extends InMemorySharedPreferencesStore {
  _RefusesCopies(super.data) : super.withData();
  @override
  Future<bool> setValue(String type, String key, Object value) async =>
      !key.contains(PrefKeys.recoveryPrefix) &&
      await super.setValue(type, key, value);
}

void main() {
  Future<UserDataRepository> repo([
    Map<String, Object> prefs = const {},
  ]) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(prefs);
    return UserDataRepository(await SharedPreferences.getInstance());
  }

  Future<UserDataController> controller([
    Map<String, Object> prefs = const {},
  ]) async {
    final c = UserDataController(await repo(prefs));
    addTearDown(c.dispose);
    return c;
  }

  /// A new controller over what was stored: the app after a restart.
  Future<UserDataController> restart() async {
    SharedPreferences.resetStatic();
    final c = UserDataController(
      UserDataRepository(await SharedPreferences.getInstance()),
    );
    addTearDown(c.dispose);
    return c;
  }

  test('nothing stored: everything empty', () async {
    final c = await controller();
    expect(c.favorites, isEmpty);
    expect(c.bookmarks, isEmpty);
    expect(c.recents, isEmpty);
    expect(c.notes, isEmpty);
    expect(c.position(2), isNull);
  });

  test('Surah IDs', () {
    expect([1, 18, 114].map(surahIdOf), ['001', '018', '114']);
    expect(surahNumberOf('018'), 18);
    for (final bad in ['000', '115', '18', '0018', 'x', '', null, 18]) {
      expect(surahNumberOf(bad), isNull, reason: '$bad');
    }
  });

  group('favorites and bookmarks', () {
    test('add, no duplicates, remove, kept after a restart', () async {
      final c = await controller();
      await c.setFavorite(36, on: true);
      await c.setFavorite(2, on: true);
      await c.setFavorite(36, on: true);
      await c.setBookmark(2, on: true);
      await c.setBookmark(36, on: true);
      await c.setBookmark(2, on: true);
      expect(c.favorites, [2, 36], reason: 'Surah order');
      expect(c.bookmarks, [36, 2], reason: 'newest first');

      final again = await restart();
      expect(again.favorites, [2, 36]);
      expect(again.bookmarks, [36, 2]);
      await again.setFavorite(2, on: false);
      await again.setBookmark(36, on: false);
      expect(again.isFavorite(2), isFalse);
      final third = await restart();
      expect(third.favorites, [36]);
      expect(third.bookmarks, [2]);
    });

    test('numbers outside 1–114 are refused', () async {
      final c = await controller();
      for (final n in [0, 115, -1]) {
        expect(() => c.setFavorite(n, on: true), throwsRangeError);
        expect(() => c.setBookmark(n, on: true), throwsRangeError);
        expect(() => c.addRecent(n), throwsRangeError);
        await expectLater(c.setNote(n, 'x'), throwsRangeError);
      }
    });
  });

  group('recently viewed', () {
    test('newest first, each once, limited, cleared', () async {
      final c = await controller();
      for (final n in [1, 2, 3, 1]) {
        await c.addRecent(n);
      }
      expect(c.recents, [1, 3, 2]);
      for (var n = 10; n < 10 + kMaxRecentSurahs + 5; n++) {
        await c.addRecent(n);
      }
      expect(c.recents, hasLength(kMaxRecentSurahs));
      expect(c.recents.first, 10 + kMaxRecentSurahs + 4);
      expect((await restart()).recents, c.recents);
      await c.clearRecents();
      expect((await restart()).recents, isEmpty);
    });
  });

  group('reading position', () {
    test('stored per Surah, forgotten one by one or all', () async {
      final c = await controller();
      await c.setPosition(2, (anchor: '002-c03', fraction: 0.25));
      await c.setPosition(18, (anchor: 'overview-text', fraction: 0.5));
      final again = await restart();
      expect(again.position(2), (anchor: '002-c03', fraction: 0.25));
      expect(again.position(18), (anchor: 'overview-text', fraction: 0.5));
      await again.setPosition(2, null);
      expect((await restart()).position(2), isNull);
      await again.clearPositions();
      expect((await restart()).position(18), isNull);
    });
  });

  group('notes', () {
    test('Somali, Arabic and English text, exactly as written', () async {
      final c = await controller();
      const notes = {
        2: 'Qoraalkayga: xusuuso "tan"\nsadarka labaad',
        18: 'ملاحظة تجريبية: نصٌّ مُشَكَّل',
        114: 'My note 🙂 {json: [1]}',
      };
      for (final MapEntry(key: n, value: text) in notes.entries) {
        expect(await c.setNote(n, text), isTrue);
      }
      expect((await restart()).notes, notes);
    });

    test('edit and delete touch only their own Surah', () async {
      final c = await controller();
      await c.setNote(3, 'three');
      await c.setNote(2, 'two');
      await c.setNote(2, 'two, edited');
      expect(c.notes.keys, [2, 3], reason: 'Surah order');
      await c.setNote(3, '   ');
      expect(c.note(3), isNull);
      expect((await restart()).notes, {2: 'two, edited'});
    });
  });

  test('damaged data: the valid part is kept, nothing throws', () async {
    final c = await controller({
      PrefKeys.favorites: ['002', '002', '999', 'x', '', '036'],
      PrefKeys.bookmarks: 'not a list',
      PrefKeys.recents: 7,
      PrefKeys.positions:
          '{"002":["a",0.5],"003":["a",7],"004":"x","999":["a",0],"005":[1,0]}',
      PrefKeys.note('002'): 'kept',
      PrefKeys.note('003'): 42,
      PrefKeys.note('004'): '  ',
      PrefKeys.note('999'): 'no such Surah',
    });
    expect(c.favorites, [2, 36]);
    expect(c.bookmarks, isEmpty);
    expect(c.recents, isEmpty);
    expect(c.position(2), (anchor: 'a', fraction: 0.5));
    for (final n in [3, 4, 5]) {
      expect(c.position(n), isNull);
    }
    expect(c.notes, {2: 'kept'});
    for (final bad in ['{', '[]', 'null', '']) {
      expect((await repo({PrefKeys.positions: bad})).load().positions, isEmpty);
    }
    // And it can be written again.
    expect(await c.setBookmark(5, on: true), isTrue);
  });

  group('damaged values are never lost (Phase 27)', () {
    final damaged = {
      PrefKeys.favorites: ['002', 'x'],
      PrefKeys.positions: '{"002":["a",0.5],',
      PrefKeys.note('003'): 42,
    };
    Future<SharedPreferences> stored() => SharedPreferences.getInstance();
    String copy(String key) => '${PrefKeys.recoveryPrefix}$key';

    test('reading changes nothing; the first write keeps a copy', () async {
      final c = await controller(damaged);
      final prefs = await stored();
      expect(prefs.getKeys(), damaged.keys.toSet());
      expect(c.unreadableData, contains('["002","x"]'));

      expect(await c.setFavorite(5, on: true), isTrue);
      expect(await c.setNote(3, 'new'), isTrue);
      expect(await c.setPosition(4, (anchor: 'b', fraction: 0)), isTrue);
      expect(prefs.get(PrefKeys.favorites), ['005', '002']);
      expect(prefs.get(copy(PrefKeys.favorites)), '["002","x"]');
      expect(prefs.get(copy(PrefKeys.note('003'))), '42');
      expect(
        prefs.get(copy(PrefKeys.positions)),
        contains(r'{\"002\":[\"a\",0.5],'),
      );

      // Still offered after a restart, and written only once.
      final again = await restart();
      expect(again.unreadableData, contains('["002","x"]'));
      await again.setFavorite(6, on: true);
      expect(prefs.get(copy(PrefKeys.favorites)), '["002","x"]');
    });

    test('a second damage does not replace the first copy', () async {
      final c = await controller({
        ...damaged,
        copy(PrefKeys.favorites): '["first"]',
      });
      await c.setFavorite(5, on: true);
      expect(c.unreadableData, allOf(contains('first'), contains('"x"')));
    });

    test('only the reader deletes them; the valid part stays', () async {
      final c = await controller(damaged);
      await c.setNote(3, 'new');
      expect(await c.deleteUnreadableData(), isTrue);
      expect(c.unreadableData, isNull);
      final again = await restart();
      expect(again.unreadableData, isNull);
      expect(again.favorites, [2]);
      expect(again.notes, {3: 'new'});
    });

    test('no copy possible: the damaged value is not overwritten', () async {
      final store = _RefusesCopies({
        for (final e in damaged.entries) 'flutter.${e.key}': e.value,
      });
      SharedPreferences.resetStatic();
      SharedPreferencesStorePlatform.instance = store;
      final c = UserDataController(
        UserDataRepository(await SharedPreferences.getInstance()),
      );
      addTearDown(c.dispose);
      expect(await c.setFavorite(5, on: true), isFalse);
      final all = await store.getAll();
      expect(all['flutter.${PrefKeys.favorites}'], ['002', 'x']);
    });

    test('valid, missing and repeated values are not "damaged"', () async {
      final c = await controller({
        PrefKeys.favorites: ['002', '002'],
        PrefKeys.bookmarks: <String>[],
        PrefKeys.positions: '{}',
        PrefKeys.note('002'): '  ',
      });
      expect(c.unreadableData, isNull);
      expect(c.favorites, [2]);
    });
  });

  test('a failed save is reported; a note is not shown as saved', () async {
    SharedPreferences.resetStatic();
    SharedPreferencesStorePlatform.instance = _BrokenStore();
    final c = UserDataController(
      UserDataRepository(await SharedPreferences.getInstance()),
    );
    addTearDown(c.dispose);
    expect(await c.setFavorite(2, on: true), isFalse);
    expect(await c.setNote(2, 'text'), isFalse);
    expect(c.note(2), isNull);
    expect(await c.setNote(2, ''), isFalse, reason: 'delete throws');
  });

  test('random Surah: always 1–114, all equally likely', () {
    final random = Random(1);
    const draws = 114 * 2000;
    final counts = List.filled(115, 0);
    for (var i = 0; i < draws; i++) {
      counts[randomSurahNumber(random)]++;
    }
    expect(counts[0], 0);
    // Chi-squared with 113 degrees of freedom: above 173 has p < 0.0003.
    final chi2 = counts
        .skip(1)
        .fold(0.0, (sum, c) => sum + pow(c - 2000, 2) / 2000);
    expect(chi2, lessThan(173));
  });

  test('note direction follows the text, then the app', () {
    const ltr = TextDirection.ltr, rtl = TextDirection.rtl;
    expect(directionOfText('ملاحظة note', ltr), rtl);
    expect(directionOfText('Qoraal ملاحظة', rtl), ltr);
    expect(directionOfText('', rtl), rtl);
    expect(directionOfText('123', ltr), ltr);
  });
}
