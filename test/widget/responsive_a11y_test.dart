import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/teaching_item.dart';
import 'package:hanuunkaquraanka/features/search/search_screen.dart';
import 'package:hanuunkaquraanka/features/splash/splash_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';

import '../helpers/test_app.dart';

/// Phase 18: responsive layout, safe areas, keyboard, screen-reader
/// semantics and focus (ACCESSIBILITY_AUDIT_REPORT.md).
void main() {
  Map<String, Object> prefs(String lang, [String theme = 'light']) => {
    PrefKeys.languageCode: lang,
    PrefKeys.themeMode: theme,
  };

  Future<void> openSearch(WidgetTester t) async {
    await t.tap(find.byIcon(AppIcons.search).first);
    await t.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester t) async {
    await t.tap(find.byIcon(AppIcons.settings).first);
    await t.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    await t.scrollUntilVisible(f, 200);
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  // --- Flutter accessibility guidelines on every screen -------------------

  Future<void> expectGuidelines(WidgetTester t, String where) async {
    for (final (name, g) in [
      ('Android 48dp targets', androidTapTargetGuideline),
      ('iOS 44pt targets', iOSTapTargetGuideline),
      ('labelled targets', labeledTapTargetGuideline),
      ('text contrast', textContrastGuideline),
    ]) {
      await expectLater(t, meetsGuideline(g), reason: '$where: $name');
    }
  }

  for (final lang in AppLanguage.values) {
    for (final theme in ['light', 'dark']) {
      testWidgets('guidelines on every screen: ${lang.code} $theme', (t) async {
        final handle = t.ensureSemantics();
        await launchApp(
          t,
          prefs: {
            ...prefs(lang.code, theme),
            // Shows the "could not be read" part of the backup screen.
            PrefKeys.favorites: ['x'],
          },
        );
        await expectGuidelines(t, 'list');
        await openSurah(t, 2);
        await expectGuidelines(t, 'details top');
        await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await t.pumpAndSettle();
        await expectGuidelines(t, 'details teachings');
        await tapBack(t);
        await t.pumpAndSettle();
        await openSearch(t);
        await expectGuidelines(t, 'search empty');
        await t.enterText(find.byType(TextField), 'al');
        await t.pump();
        await expectGuidelines(t, 'search results');
        await tapBack(t);
        await t.pumpAndSettle();
        await openSettings(t);
        await expectGuidelines(t, 'settings');
        await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await t.pumpAndSettle();
        await expectGuidelines(t, 'settings bottom');
        await openBackup(t);
        await expectGuidelines(t, 'backup');
        await t.drag(find.byType(Scrollable).last, const Offset(0, -500));
        await t.pumpAndSettle();
        await expectGuidelines(t, 'backup bottom');
        handle.dispose();
      });
    }
  }

  /// The welcome of the first run, before it continues.
  Future<void> welcome(WidgetTester t, Size size) async {
    setScreenSize(t, size);
    await t.pumpWidget(await buildTestApp());
    await settle(t);
    expect(find.byType(SplashScreen), findsOneWidget);
  }

  Future<void> leaveWelcome(WidgetTester t) async {
    await t.pump(SplashScreen.firstRunTime);
    await settle(t);
    expect(find.byType(SurahListScreen), findsOneWidget);
  }

  testWidgets('guidelines on the first-run welcome', (t) async {
    final handle = t.ensureSemantics();
    await welcome(t, kIphonePro);
    await expectGuidelines(t, 'welcome');
    await leaveWelcome(t);
    handle.dispose();
  });

  // --- Sizes and orientation ------------------------------------------------

  for (final (name, size, textScale) in [
    ('landscape phone 640x320 at 2.0x', const Size(640, 320), 2.0),
    ('landscape phone 915x412', const Size(915, 412), 1.0),
    ('tablet portrait 800x1280', const Size(800, 1280), 1.0),
    ('tablet landscape 1280x800 at 2.0x', const Size(1280, 800), 2.0),
  ]) {
    for (final lang in AppLanguage.values) {
      testWidgets('$name (${lang.code}): all screens and the dialog fit', (
        t,
      ) async {
        t.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await launchApp(
          t,
          size: size,
          prefs: {...prefs(lang.code), PrefKeys.textScale: 1.6},
        );
        void check(String s) =>
            expect(t.takeException(), isNull, reason: '$name $s');
        check('list');
        await openSurah(t, 2);
        await scrollTo(t, find.byKey(const ValueKey('surah-next')));
        check('details');
        await tapBack(t);
        await t.pumpAndSettle();
        await openSearch(t);
        await t.enterText(find.byType(TextField), 'zzz');
        await t.pump();
        check('search');
        await tapBack(t);
        await t.pumpAndSettle();
        await openSettings(t);
        check('settings');
        await tapKey(t, 'settings-reset');
        check('reset dialog');
      });
    }
  }

  for (final size in const [Size(640, 320), kSmallAndroid]) {
    testWidgets('first-run welcome at ${size.width.toInt()}dp, 2.0x', (
      t,
    ) async {
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await welcome(t, size);
      expect(t.takeException(), isNull);
      await leaveWelcome(t);
    });
  }

  for (final lang in AppLanguage.values) {
    for (final width in [320.0, 360.0, 393.0, 800.0]) {
      testWidgets('previous and next are the same size: ${lang.code} '
          '${width.toInt()}dp', (t) async {
        await launchApp(t, size: Size(width, 800), prefs: prefs(lang.code));
        // Neighbours with a short and a long name.
        await openSurah(t, 2);
        final next = find.byKey(const ValueKey('surah-next'));
        await scrollTo(t, next);
        await t.ensureVisible(next);
        final a = t.getRect(find.byKey(const ValueKey('surah-previous')));
        final b = t.getRect(next);
        expect(a.size, b.size);
        expect(a.top, b.top);
      });
    }
  }

  testWidgets('wide screens keep reading width at most 640dp', (t) async {
    await launchApp(t, size: const Size(1280, 800), prefs: prefs('en'));
    expect(t.getSize(find.byKey(const ValueKey('surah-1'))).width, 640);
    await openSurah(t, 1);
    final item = find.byKey(const ValueKey('001-c01'));
    await scrollTo(t, find.byKey(const ValueKey('001-c01')));
    await t.ensureVisible(item);
    expect(t.getSize(item).width, lessThanOrEqualTo(640));
  });

  // --- Safe areas and keyboard ----------------------------------------------

  testWidgets('notch and home indicator: nothing under system UI', (t) async {
    t.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    t.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    await launchApp(t, prefs: prefs('so'));
    // The first tappable thing is below the status bar.
    expect(t.getRect(find.byIcon(AppIcons.search).first).top, greaterThan(47));
    await openSurah(t, 1);
    final next = find.byKey(const ValueKey('surah-next'));
    await t.scrollUntilVisible(next, 400);
    await t.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await t.pumpAndSettle();
    // Scrolled to the end, the last button stays above the home indicator.
    expect(t.getRect(next).bottom, lessThanOrEqualTo(852 - 34));
  });

  testWidgets('landscape display cutouts: content stays inside', (t) async {
    t.view.padding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
    t.view.viewPadding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
    await launchApp(t, size: const Size(852, 393), prefs: prefs('ar'));
    for (final key in ['surah-1']) {
      final r = t.getRect(find.byKey(ValueKey(key)));
      expect(r.left, greaterThanOrEqualTo(47));
      expect(r.right, lessThanOrEqualTo(852 - 47));
    }
    await openSearch(t);
    final field = t.getRect(find.byType(TextField));
    expect(field.left, greaterThanOrEqualTo(47));
    expect(field.right, lessThanOrEqualTo(852 - 47));
  });

  for (final lang in ['so', 'ar']) {
    testWidgets('keyboard open: search field visible, results scroll ($lang)', (
      t,
    ) async {
      await launchApp(t, size: kSmallAndroid, prefs: prefs(lang));
      await openSearch(t);
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), lang == 'ar' ? 'سورة' : 'al');
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      // The field stays above the keyboard.
      expect(t.getRect(find.byType(TextField)).bottom, lessThan(640 - 300));
      await t.enterText(find.byType(TextField), 'zzz');
      await t.pumpAndSettle();
      expect(t.takeException(), isNull); // empty state fits above it too
    });
  }

  // --- Screen-reader semantics ----------------------------------------------

  testWidgets('Details reads header, headings and teachings in order', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await launchApp(t, prefs: prefs('en'));
    await openSurah(t, 1);
    // The header is one heading node: number, both names, type, verses.
    final header = find.bySemanticsLabel(RegExp(r'^Surah 1\b'));
    expect(header, findsOneWidget);
    final headerNode = t.getSemantics(header);
    expect(headerNode.getSemanticsData().flagsCollection.isHeader, isTrue);
    expect(headerNode.label, contains('Al-Fatihah'));
    // The overview is its own node after the section heading, not merged
    // into the page node (which read it before the title).
    final heading = find.bySemanticsLabel('General overview');
    final overview = find.bySemanticsLabel(RegExp(r'^Al-Fatihah opens'));
    expect(overview, findsOneWidget);
    expect(t.getSemantics(overview).label, isNot(contains('Surah 1')));
    expect(t.getRect(header).top, lessThan(t.getRect(heading).top));
    expect(t.getRect(heading).top, lessThan(t.getRect(overview).top));

    // Each teaching is one node; "Show references" is a separate button,
    // so the teaching itself is not announced as a button.
    final item = find.byType(TeachingItem).first;
    await scrollTo(t, find.byKey(const ValueKey('001-c01')));
    await t.ensureVisible(item);
    await t.pumpAndSettle();
    final node = t.getSemantics(item);
    expect(node.label, startsWith('1.'));
    expect(node.getSemanticsData().flagsCollection.isButton, isFalse);
    expect(find.bySemanticsLabel('Show references'), findsWidgets);
    handle.dispose();
  });

  testWidgets('Settings: radio options, labelled value, single title', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await launchApp(t, prefs: prefs('en', 'dark'));
    await openSettings(t);
    expect(
      t.getSemantics(find.byKey(const ValueKey('settings-language-en'))),
      isSemantics(
        label: 'English',
        isButton: true,
        hasCheckedState: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      t.getSemantics(find.byKey(const ValueKey('theme-dark'))),
      isSemantics(
        label: 'Dark',
        isButton: true,
        hasCheckedState: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    // Read as "Text size, 100%", and again after a button changes it.
    expect(
      t.getSemantics(find.bySemanticsLabel('Text size')),
      isSemantics(value: '100%', isLiveRegion: true),
    );
    // One header node for the screen title (AppBar adds it).
    expect(find.bySemanticsLabel('Settings').evaluate().length, 1);
    expect(
      t.getSemantics(find.byKey(const ValueKey('settings-reset'))),
      isSemantics(
        label: 'Reset settings',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('list rows are buttons with number and both names', (t) async {
    final handle = t.ensureSemantics();
    await launchApp(t, prefs: prefs('so'));
    final row = t.getSemantics(find.byKey(const ValueKey('surah-3')));
    expect(row.getSemanticsData().flagsCollection.isButton, isTrue);
    expect(row.getSemanticsData().label, contains('Aali-Cimraan'));
    expect(row.getSemanticsData().label, contains('آل عمران'));
    handle.dispose();
  });

  // --- Keyboard focus ---------------------------------------------------------

  testWidgets('Tab moves through the actions and rows; Enter opens', (t) async {
    await launchApp(t, prefs: prefs('en'));
    final rects = <Rect>[];
    for (var i = 0; i < 6; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      final focus = FocusManager.instance.primaryFocus!;
      rects.add(t.getRect(find.byElementPredicate((e) => e == focus.context)));
    }
    // Reminder, library, search and settings in the app bar, the random Surah
    // button, then the first Surah row.
    expect(rects[0].top, lessThan(60));
    expect(rects[1].top, lessThan(60));
    expect(rects[2].top, lessThan(60));
    expect(rects[3].top, lessThan(60));
    expect(rects[4], t.getRect(find.byKey(const ValueKey('random-surah'))));
    expect(
      rects[5],
      t.getRect(
        find.descendant(
          of: find.byKey(const ValueKey('surah-1')),
          matching: find.byType(InkWell),
        ),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(t);
    expect(find.byType(SurahDetailsScreen), findsOneWidget);
  });

  // --- Mixed direction --------------------------------------------------------

  testWidgets('Arabic in LTR rows is RTL; Latin query works in Arabic UI', (
    t,
  ) async {
    await launchApp(t, prefs: prefs('en'));
    final arabic = t.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('surah-2')),
        matching: find.text('البقرة'),
      ),
    );
    expect(arabic.textDirection, TextDirection.rtl);

    await launchApp(t, prefs: prefs('ar'));
    await openSearch(t);
    expect(
      Directionality.of(t.element(find.byType(SearchScreen))),
      TextDirection.rtl,
    );
    await t.enterText(find.byType(TextField), 'Yaa-Siin 36');
    await t.pump();
    await t.enterText(find.byType(TextField), 'الْبَقَرَة');
    await t.pump();
    expect(find.byKey(const ValueKey('result-2')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
