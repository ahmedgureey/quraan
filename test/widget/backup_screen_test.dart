import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/app_scope.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/data/models/app_settings.dart';
import 'package:hanuunkaquraanka/data/models/user_backup.dart';
import 'package:hanuunkaquraanka/features/backup/backup_screen.dart';
import 'package:hanuunkaquraanka/features/library/user_data_controller.dart';

import '../helpers/fake_backup_files.dart';
import '../helpers/test_app.dart';

/// Phase 27: Settings → Backup and restore.
void main() {
  Finder key(String k) => find.byKey(ValueKey(k));

  Future<void> show(WidgetTester t, String k) async {
    await t.scrollUntilVisible(
      key(k),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String k) async {
    if (find.byType(SnackBar).evaluate().isNotEmpty) {
      // It may lie over the button; it closes by itself.
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
    }
    await t.scrollUntilVisible(
      key(k),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await t.ensureVisible(key(k));
    await t.pumpAndSettle();
    await t.tap(key(k));
    await t.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester t, {
    String lang = 'en',
    Map<String, Object> more = const {},
    Size size = kIphonePro,
  }) async {
    await launchApp(
      t,
      size: size,
      prefs: {PrefKeys.languageCode: lang, ...more},
    );
    await t.tap(find.byIcon(AppIcons.settings).first);
    await t.pumpAndSettle();
    await tap(t, 'settings-backup');
    expect(find.byType(BackupScreen), findsOneWidget);
  }

  UserDataController user(WidgetTester t) =>
      AppScope.of(t.element(find.byType(BackupScreen))).userData;

  Uint8List file({Map<int, String> notes = const {2: 'from file'}}) =>
      utf8.encode(
        UserBackup(
          createdAt: DateTime(2026, 5, 4, 12),
          data: (
            favorites: [36],
            bookmarks: [],
            recents: [1],
            positions: {},
            notes: notes,
          ),
          settings: const AppSettings(
            language: AppLanguage.ar,
            themeMode: ThemeMode.dark,
          ),
          lastRead: null,
        ).encode(),
      );

  final mine = <String, Object>{
    PrefKeys.favorites: ['005'],
    PrefKeys.note('002'): 'mine',
  };

  testWidgets('save: a valid backup of everything', (t) async {
    final files = FakeBackupFiles(t);
    await open(t, more: mine);
    await tap(t, 'backup-save');
    expect(find.text('Backup saved.'), findsOneWidget);
    expect(files.name, matches(r'^hanuunka-quraanka-\d{4}-\d\d-\d\d\.json$'));
    final b = UserBackup.decode(files.saved!);
    expect(b.data.notes, {2: 'mine'});
    expect(b.data.favorites, [5]);
    expect(b.settings.language, AppLanguage.en);
  });

  testWidgets('keyboard: Tab goes save, then open; Enter presses', (t) async {
    final files = FakeBackupFiles(t);
    await open(t);
    final order = <String>[];
    for (var i = 0; i < 6; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final focus = FocusManager.instance.primaryFocus!.context!;
      for (final k in ['backup-save', 'backup-open']) {
        if (find
            .descendant(
              of: key(k),
              matching: find.byElementPredicate((e) => e == focus),
            )
            .evaluate()
            .isNotEmpty) {
          order.add(k);
          if (k == 'backup-save') {
            await t.sendKeyEvent(LogicalKeyboardKey.enter);
            await t.pump();
          }
        }
      }
    }
    expect(order.take(2), ['backup-save', 'backup-open']);
    expect(files.saved, isNotNull);
    await t.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('cancelled, failed and no file screen', (t) async {
    final files = FakeBackupFiles(t)..cancelSave = true;
    await open(t);
    await tap(t, 'backup-save');
    expect(find.byType(SnackBar), findsNothing);
    await tap(t, 'backup-open'); // nothing picked
    expect(find.byType(SnackBar), findsNothing);
    files.error = 'file_failed';
    await tap(t, 'backup-save');
    expect(find.text('The backup could not be saved.'), findsOneWidget);
    await tap(t, 'backup-open');
    expect(find.text('The file could not be opened.'), findsOneWidget);
    files.error = 'too_large';
    await tap(t, 'backup-open');
    expect(find.textContaining('not a backup'), findsOneWidget);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('hanuunkaquraanka/backup'),
      null,
    );
    await tap(t, 'backup-save');
    await settle(t); // the real platform answers outside the fake time
    expect(find.textContaining('no screen for choosing'), findsOneWidget);
  });

  testWidgets('a wrong or damaged file changes nothing', (t) async {
    final files = FakeBackupFiles(t);
    await open(t, more: mine);
    for (final (bytes, message) in [
      (utf8.encode('hello'), 'not a backup'),
      (file().sublist(0, 400), 'damaged'),
      (
        utf8.encode(
          utf8.decode(file()).replaceFirst('"version": 1', '"version": 9'),
        ),
        'newer version',
      ),
    ]) {
      files.toOpen = bytes;
      await tap(t, 'backup-open');
      expect(find.textContaining(message), findsOneWidget);
      expect(find.textContaining('Nothing was changed'), findsOneWidget);
      expect(key('backup-preview'), findsNothing);
    }
    expect(user(t).notes, {2: 'mine'});
  });

  testWidgets('preview first; Add keeps what is here', (t) async {
    FakeBackupFiles(t).toOpen = file(notes: {2: 'from file', 3: 'new'});
    await open(t, more: mine);
    await tap(t, 'backup-open');
    expect(find.textContaining('2026-05-04'), findsOneWidget);
    expect(find.textContaining('Notes: 2'), findsOneWidget);
    await show(t, 'backup-differing-notes');
    expect(user(t).notes, {2: 'mine'}, reason: 'only looked at');
    await tap(t, 'backup-merge');
    expect(find.text('Backup restored.'), findsOneWidget);
    expect(user(t).notes, {2: 'mine', 3: 'new'});
    expect(user(t).favorites, [5, 36]);
    expect(key('backup-preview'), findsNothing);
  });

  testWidgets('Replace asks first, then takes settings and language too', (
    t,
  ) async {
    FakeBackupFiles(t).toOpen = file();
    await open(t, more: mine);
    await tap(t, 'backup-open');
    await tap(t, 'backup-replace');
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(user(t).notes, {2: 'mine'});

    await tap(t, 'backup-replace');
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Replace my data'),
      ),
    );
    await t.pumpAndSettle();
    expect(user(t).notes, {2: 'from file'});
    expect(user(t).favorites, [36]);
    final screen = t.element(find.byType(BackupScreen));
    expect(Directionality.of(screen), TextDirection.rtl);
    expect(Theme.of(screen).brightness, Brightness.dark);
    expect(find.text('استُعيدت النسخة الاحتياطية.'), findsOneWidget);
  });

  testWidgets('unreadable data: found from the library, copied, deleted', (
    t,
  ) async {
    String? clipboard;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await launchApp(
      t,
      prefs: {
        PrefKeys.languageCode: 'en',
        PrefKeys.bookmarks: ['002', 'lost'],
      },
    );
    await t.tap(key('open-library'));
    await t.pumpAndSettle();
    await t.tap(key('library-unreadable'));
    await t.pumpAndSettle();
    await tap(t, 'unreadable-copy');
    expect(clipboard, contains('lost'));
    await tap(t, 'unreadable-delete');
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(key('unreadable-notice'), findsNothing);
    expect(user(t).bookmarks, [2]);
    await tapBack(t);
    await t.pumpAndSettle();
    expect(key('library-unreadable'), findsNothing);
  });

  for (final lang in ['so', 'ar', 'en']) {
    for (final size in const [kSmallAndroid, Size(640, 320)]) {
      testWidgets('fits ${size.width.toInt()}x${size.height.toInt()} $lang at '
          '2.0x', (t) async {
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        FakeBackupFiles(t).toOpen = file();
        await open(
          t,
          lang: lang,
          size: size,
          more: {
            ...mine,
            PrefKeys.bookmarks: ['x'],
          },
        );
        await tap(t, 'backup-open');
        for (final k in ['backup-merge', 'backup-replace']) {
          await t.scrollUntilVisible(
            key(k),
            100,
            scrollable: find.byType(Scrollable).last,
          );
        }
        await tap(t, 'backup-replace');
        expect(find.byType(AlertDialog), findsOneWidget);
        await t.tap(find.byType(TextButton).first);
        await t.pumpAndSettle();
        await tap(t, 'unreadable-delete');
        expect(t.takeException(), isNull);
      });
    }
  }
}
