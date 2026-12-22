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
      expect((await repo({PrefKeys.positions: bad})).loadPositions(), isEmpty);
    }
    // And it can be written again.
    expect(await c.setBookmark(5, on: true), isTrue);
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
