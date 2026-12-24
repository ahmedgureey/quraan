import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/localization/generated/app_localizations.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_list_item.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/data/services/share_service.dart';
import 'package:hanuunkaquraanka/features/library/library_screen.dart';
import 'package:hanuunkaquraanka/features/library/note_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_share.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/fake_bundle.dart';
import '../data/fixtures.dart' as fx;
import '../helpers/test_app.dart';

/// Phase 24: favorites, bookmarks, history, reading position, notes,
/// sharing, and prev/next, on the real bundled content.
void main() {
  Map<String, Object> prefs([String lang = 'en']) => {
    PrefKeys.languageCode: lang,
  };

  Future<void> tapKey(WidgetTester t, String key) async {
    await t.ensureVisible(find.byKey(ValueKey(key)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(ValueKey(key)));
    await t.pumpAndSettle();
  }

  /// Opens a Surah from the list, from any scroll position.
  Future<void> open(WidgetTester t, int number) async {
    t.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
    await t.pumpAndSettle();
    await openSurah(t, number);
  }

  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester t, String item) async {
    await tapKey(t, 'surah-menu');
    await tapKey(t, item);
  }

  /// Restart: a new app over what was really stored.
  Future<void> restart(WidgetTester t) async {
    final saved = await SharedPreferences.getInstance();
    final stored = {for (final k in saved.getKeys()) k: saved.get(k)!};
    await t.pumpWidget(const SizedBox());
    await launchApp(t, prefs: stored);
  }

  double offset(WidgetTester t) =>
      t.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

  int openNumber(WidgetTester t) =>
      t.widget<SurahDetailsScreen>(find.byType(SurahDetailsScreen)).args.number;

  for (final (lang, name) in [
    ('so', 'Al-Baqarah'),
    ('ar', 'البقرة'),
    ('en', 'Al-Baqarah'),
  ]) {
    testWidgets('favorite and bookmark: add, list, open, remove ($lang)', (
      t,
    ) async {
      await launchApp(t, prefs: prefs(lang));
      await open(t, 2);
      await tapKey(t, 'toggle-favorite');
      await tapKey(t, 'toggle-bookmark');
      expect(find.byIcon(AppIcons.favorite), findsOneWidget);
      expect(find.byIcon(AppIcons.bookmark), findsOneWidget);

      await restart(t);
      await tapKey(t, 'open-library');
      expect(find.byType(LibraryScreen), findsOneWidget);
      for (final tab in ['favorites', 'bookmarks', 'recents']) {
        await tapKey(t, 'tab-$tab');
        final row = t.widget<SurahListItem>(find.byKey(ValueKey('$tab-2')));
        expect(row.number, 2);
        expect(row.name, name);
      }
      await tapKey(t, 'tab-bookmarks');
      await tapKey(t, 'bookmarks-2');
      await settle(t);
      expect(openNumber(t), 2);
      await tapKey(t, 'toggle-bookmark'); // remove on the Surah
      await back(t);
      expect(find.byKey(const ValueKey('bookmarks-2')), findsNothing);

      await tapKey(t, 'tab-favorites');
      await tapKey(t, 'remove-favorites-2'); // remove in the library
      expect(find.byKey(const ValueKey('favorites-2')), findsNothing);
      await t.tap(find.byType(SnackBarAction));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('favorites-2')), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('recently viewed: newest on top, once; history can be cleared', (
    t,
  ) async {
    await launchApp(t, prefs: prefs());
    for (final n in [1, 3, 2, 1]) {
      await open(t, n);
      await back(t);
    }
    await tapKey(t, 'open-library');
    await tapKey(t, 'tab-recents');
    expect(
      t
          .widgetList<SurahListItem>(find.byType(SurahListItem))
          .map((w) => w.number),
      [1, 2, 3],
    );
    await tapKey(t, 'clear-history');
    await t.tap(find.widgetWithText(TextButton, 'Clear history').last);
    await t.pumpAndSettle();
    expect(find.byType(SurahListItem), findsNothing);
    expect(find.text('Surahs you open will appear here.'), findsOneWidget);
  });

  group('reading position', () {
    testWidgets('restored after a restart, also at another text size; '
        'reset opens at the start', (t) async {
      await launchApp(t, prefs: prefs());
      await open(t, 2);
      const teaching = ValueKey('002-c04');
      await scrollTo(t, find.byKey(teaching));
      // Put the teaching at the top of the screen, a little past its start.
      final p = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      final top = t.getTopLeft(find.byKey(teaching)).dy - kToolbarHeight;
      await t.drag(find.byType(Scrollable).first, Offset(0, -top - 40));
      await t.pumpAndSettle();
      final before = p.pixels;
      final y = t.getTopLeft(find.byKey(teaching)).dy;

      await restart(t);
      await open(t, 2);
      expect(offset(t), closeTo(before, 2));
      expect(t.getTopLeft(find.byKey(teaching)).dy, closeTo(y, 2));

      await back(t);
      await t.tap(find.byIcon(AppIcons.settings).first);
      await t.pumpAndSettle();
      final larger = find.byKey(const ValueKey('text-size-increase'));
      await scrollTo(t, larger);
      await t.tap(larger);
      await t.pumpAndSettle();
      await back(t);
      await open(t, 2);
      expect(offset(t), greaterThan(before), reason: 'larger text');
      expect(t.getRect(find.byKey(teaching)).top, lessThan(kToolbarHeight + 1));
      expect(t.getRect(find.byKey(teaching)).bottom, greaterThan(y));

      await back(t);
      await t.tap(find.byIcon(AppIcons.settings).first);
      await t.pumpAndSettle();
      final reset = find.byKey(const ValueKey('settings-reset-progress'));
      await scrollTo(t, reset);
      await t.ensureVisible(reset);
      await t.pumpAndSettle();
      await t.tap(reset);
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(TextButton, 'Reset'));
      await t.pumpAndSettle();
      await back(t);
      expect(find.byKey(const ValueKey('continue-reading')), findsNothing);
      await open(t, 2);
      expect(offset(t), 0);
      expect(t.takeException(), isNull);
    });

    testWidgets('a Surah read to the end opens at the start again', (t) async {
      await launchApp(t, prefs: prefs());
      await open(t, 103);
      await scrollTo(t, find.byKey(const ValueKey('surah-next')));
      final p = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      p.jumpTo(p.maxScrollExtent);
      await t.pumpAndSettle();
      await back(t);
      await open(t, 103);
      expect(offset(t), 0);
    });
  });

  group('notes', () {
    testWidgets('write, see, edit, delete; each on its own Surah', (t) async {
      await launchApp(t, prefs: prefs('so'));
      await open(t, 112);
      // The note opens from the page only, not from the menu.
      await t.tap(find.byKey(const ValueKey('surah-menu')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('menu-share')), findsOneWidget);
      expect(find.byIcon(AppIcons.note), findsNothing);
      await t.tapAt(const Offset(5, 400));
      await t.pumpAndSettle();
      await scrollTo(t, find.byKey(const ValueKey('surah-note-edit')));
      await t.tap(find.byKey(const ValueKey('surah-note-edit')));
      await t.pumpAndSettle();
      expect(find.byType(NoteScreen), findsOneWidget);
      const arabic = 'ملاحظة تجريبية';
      await t.enterText(find.byKey(const ValueKey('note-field')), arabic);
      await t.pump();
      expect(
        t.widget<TextField>(find.byType(TextField)).textDirection,
        TextDirection.rtl,
      );
      await tapKey(t, 'note-save');
      expect(find.byType(NoteScreen), findsNothing);
      // The page offers the note but does not show its text.
      expect(find.text('Wax ka beddel qoraalka'), findsOneWidget);
      expect(find.text(arabic, skipOffstage: false), findsNothing);

      await restart(t);
      await open(t, 103);
      expect(find.text(arabic, skipOffstage: false), findsNothing);
      await back(t);
      await tapKey(t, 'open-library');
      await t.ensureVisible(find.byKey(const ValueKey('tab-notes')));
      await tapKey(t, 'tab-notes');
      await tapKey(t, 'note-112');
      expect(find.text('112. Al-Ikhlaas'), findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('note-field')),
        'La beddelay',
      );
      await t.pump();
      await tapKey(t, 'note-save');
      expect(find.text('La beddelay'), findsOneWidget);

      await tapKey(t, 'note-112');
      await tapKey(t, 'note-delete');
      await t.tap(find.widgetWithText(TextButton, 'Tirtir'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('note-112')), findsNothing);
      final saved = await SharedPreferences.getInstance();
      expect(saved.containsKey(PrefKeys.note('112')), isFalse);
      expect(t.takeException(), isNull);
    });

    testWidgets('leaving with unsaved text asks first', (t) async {
      await launchApp(t, prefs: prefs());
      await open(t, 112);
      await scrollTo(t, find.byKey(const ValueKey('surah-note-edit')));
      await t.tap(find.byKey(const ValueKey('surah-note-edit')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('note-field')), 'draft');
      await t.pump();
      await back(t);
      expect(find.text('Discard changes?'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.text('draft'), findsOneWidget);
      await back(t);
      await t.tap(find.text('Discard'));
      await t.pumpAndSettle();
      expect(find.byType(NoteScreen), findsNothing);
      expect(find.byType(SurahDetailsScreen), findsOneWidget);
    });
  });

  group('share', () {
    final approved = fx.surah(status: 'verified');

    SurahRepository repository(Map<String, Object?> surah) =>
        JsonSurahRepository(
          service: LocalJsonService(
            bundle: FakeBundle({
              'assets/data/metadata.json': fx.enc(fx.metadata()),
              'assets/data/surah_index.json': fx.enc(fx.index([surah])),
              'assets/data/surahs/001.json': fx.enc(surah),
            }),
          ),
          allowsUnverified: true,
        );

    Surah parse(Map<String, Object?> json) => Surah.fromJson(json, 'test');

    /// Records what reaches the native side.
    List<MethodCall> nativeShare(WidgetTester t) {
      final calls = <MethodCall>[];
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(ShareService.channel, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(ShareService.channel, null),
      );
      return calls;
    }

    testWidgets('no bundled Surah can be shared: none is approved', (t) async {
      final calls = nativeShare(t);
      await t.runAsync(() async {
        final service = LocalJsonService();
        final index = await service.loadIndex();
        for (final SurahSummary entry in index.surahs) {
          final surah = await service.loadSurah(entry);
          for (final l in AppLanguage.values) {
            expect(shareableSections(surah, l), isEmpty, reason: entry.id);
          }
        }
      });
      await launchApp(t, prefs: prefs());
      await open(t, 112);
      await openMenu(t, 'menu-share');
      expect(find.byKey(const ValueKey('share-not-approved')), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      expect(calls, isEmpty);
    });

    testWidgets('approved: only the chosen sections go to the system', (
      t,
    ) async {
      final calls = nativeShare(t);
      await launchApp(t, prefs: prefs(), repository: repository(approved));
      await open(t, 1);
      await openMenu(t, 'menu-share');
      await tapKey(t, 'share-overview'); // off
      expect(
        t
            .widget<TextButton>(find.byKey(const ValueKey('share-confirm')))
            .onPressed,
        isNull,
        reason: 'nothing chosen',
      );
      await tapKey(t, 'share-prohibitions');
      await tapKey(t, 'share-confirm');
      final args = calls.single.arguments as Map;
      final text = args['text'] as String;
      expect(calls.single.method, 'shareText');
      expect(text, startsWith('Surah 1 · Name 1 · اسم 1\n'));
      expect(text, contains('Prohibitions and warnings'));
      expect(text, isNot(contains('General overview')));
      expect(text, isNot(contains('Commands and guidance')));
      expect(
        text,
        contains('1. Reviewed test text title\nReviewed test text\n'),
      );
      expect(text, contains('Derived from Tafsir · Āyah 1'));
      expect(text, contains('- Source saadi · Āyah 1 · vol. 1, p. 10'));
    });

    testWidgets('no share sheet on this platform: copied instead', (t) async {
      final copied = <Object?>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') copied.add(call.arguments);
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await launchApp(t, prefs: prefs(), repository: repository(approved));
      await open(t, 1);
      await openMenu(t, 'menu-share');
      await tapKey(t, 'share-confirm');
      await settle(t); // the missing-plugin answer comes from the engine
      expect(copied, hasLength(1));
      expect(find.textContaining('text was copied'), findsOneWidget);
    });

    test('text is word for word in every language; unapproved is refused', () {
      final surah = parse(approved);
      for (final l in AppLanguage.values) {
        final l10n = lookupAppLocalizations(l.locale);
        final text = buildSurahShareText(
          l10n: l10n,
          surah: surah,
          language: l,
          sections: ShareSection.values.toSet(),
          sourceLabels: (refs) => [for (final r in refs) r.sourceId],
        );
        expect(text, contains(surah.overview.text.of(l)!));
        for (final teaching in surah.teachings) {
          expect(text, contains(teaching.title.of(l)!));
          expect(text, contains(teaching.explanation.of(l)!));
        }
        expect('- saadi'.allMatches(text), hasLength(3));
        expect(text, contains(l10n.aboutDisclaimerBody));
      }

      // A draft, and a verified Surah whose Somali is not approved.
      final draft = parse(fx.surah(status: 'draft'));
      final partly = fx.surah(status: 'verified');
      (((partly['verification']! as Map)['translations'] as Map)['so']
              as Map)['status'] =
          'translated';
      for (final (surah, language) in [
        (draft, AppLanguage.en),
        (parse(partly), AppLanguage.so),
      ]) {
        expect(canShareSurah(surah, language), isFalse);
        expect(
          () => buildSurahShareText(
            l10n: lookupAppLocalizations(language.locale),
            surah: surah,
            language: language,
            sections: {ShareSection.overview},
            sourceLabels: (_) => [],
          ),
          throwsStateError,
        );
      }
      expect(canShareSurah(parse(partly), AppLanguage.en), isTrue);
    });
  });

  testWidgets('previous/next: number and name, language kept, ends at 1 and '
      '114', (t) async {
    await launchApp(t, prefs: prefs('ar'));
    final previous = find.byKey(const ValueKey('surah-previous'));
    final next = find.byKey(const ValueKey('surah-next'));
    await open(t, 113);
    await scrollTo(t, next);
    Finder inside(Finder button, String text) =>
        find.descendant(of: button, matching: find.textContaining(text));
    expect(inside(previous, '112. الإخلاص'), findsOneWidget);
    expect(inside(next, '114. الناس'), findsOneWidget);
    await t.tap(next);
    await settle(t);
    expect(openNumber(t), 114);
    expect(
      Directionality.of(t.element(find.byType(SurahDetailsScreen))),
      TextDirection.rtl,
    );
    await scrollTo(t, previous);
    expect(next, findsNothing);
    await back(t);
    await open(t, 1);
    await scrollTo(t, next);
    expect(previous, findsNothing);
  });

  testWidgets('the heading of the list is text: a tap opens nothing', (
    t,
  ) async {
    for (final (lang, text) in [
      ('so', 'Fur Suurada'),
      ('ar', 'افتح سورة'),
      ('en', 'Open a Surah'),
    ]) {
      await launchApp(t, prefs: {PrefKeys.languageCode: lang});
      expect(find.text(text), findsOneWidget);
      await t.tap(find.text(text));
      await settle(t);
      expect(find.byType(SurahListScreen), findsOneWidget);
      expect(find.byType(SurahDetailsScreen), findsNothing);
    }
  });

  for (final lang in AppLanguage.values) {
    for (final (where, size, scale, theme) in [
      ('320x640 at 2x', kSmallAndroid, 2.0, 'dark'),
      ('640x320 at 2x', const Size(640, 320), 2.0, 'light'),
      ('393x852', kIphonePro, 1.0, 'light'),
      ('393x852 dark', kIphonePro, 1.0, 'dark'),
    ]) {
      testWidgets('new screens fit and are accessible: ${lang.code} $where', (
        t,
      ) async {
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final handle = t.ensureSemantics();
        await launchApp(
          t,
          size: size,
          prefs: {
            ...prefs(lang.code),
            PrefKeys.themeMode: theme,
            PrefKeys.favorites: ['002', '036'],
            PrefKeys.bookmarks: ['002'],
            PrefKeys.recents: ['002', '018'],
            PrefKeys.note('002'): 'Qoraal tijaabo ah ' * 12,
          },
        );
        Future<void> check(String what) async {
          expect(t.takeException(), isNull, reason: what);
          for (final g in [
            androidTapTargetGuideline,
            iOSTapTargetGuideline,
            labeledTapTargetGuideline,
            textContrastGuideline,
          ]) {
            await expectLater(t, meetsGuideline(g), reason: what);
          }
        }

        await tapKey(t, 'open-library');
        for (final tab in ['favorites', 'bookmarks', 'recents', 'notes']) {
          await t.ensureVisible(find.byKey(ValueKey('tab-$tab')));
          await t.pumpAndSettle();
          await tapKey(t, 'tab-$tab');
          await check(tab);
        }
        await tapKey(t, 'note-2');
        await check('note editor');
        await tapKey(t, 'note-delete');
        await check('delete dialog');
        await back(t);
        await back(t);
        await back(t);
        await open(t, 2);
        await tapKey(t, 'surah-menu');
        await check('menu');
        await tapKey(t, 'menu-share');
        await check('share dialog');
        await back(t);
        handle.dispose();
      });
    }
  }
}
