import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/app.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_spacing.dart';
import 'package:hanuunkaquraanka/core/widgets/app_top_bar.dart';
import 'package:hanuunkaquraanka/core/widgets/readable_width.dart';
import 'package:hanuunkaquraanka/core/widgets/section_header.dart';
import 'package:hanuunkaquraanka/data/services/screen_service.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// Phase 25: focus mode, reading controls, keep screen on, back to top.
void main() {
  Map<String, Object> prefs([
    String lang = 'en',
    Map<String, Object> more = const {},
  ]) => {PrefKeys.languageCode: lang, PrefKeys.themeMode: 'light', ...more};

  Finder key(String k) => find.byKey(ValueKey(k));

  Future<void> tapKey(WidgetTester t, String k) async {
    await t.ensureVisible(key(k));
    await t.pumpAndSettle();
    await t.tap(key(k));
    await t.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester t, String item) async {
    await tapKey(t, 'surah-menu');
    await tapKey(t, item);
  }

  /// In the open sheet, or in Settings.
  Future<void> tapControl(WidgetTester t, String k) async {
    final sheet = key('reading-options');
    if (k == 'close-reading-options') return tapKey(t, k);
    final list = sheet.evaluate().isEmpty
        ? find.byType(Scrollable).first
        : find.descendant(of: sheet, matching: find.byType(Scrollable)).first;
    if (key(k).evaluate().isEmpty) {
      // Built lazily: look for it from the start of the list.
      t.state<ScrollableState>(list).position.jumpTo(0);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(key(k), 150, scrollable: list);
    }
    await tapKey(t, k);
  }

  Future<void> openSettings(WidgetTester t) async {
    await t.tap(find.byTooltip(RegExp('Settings|Dejinta|الإعدادات')));
    await t.pumpAndSettle();
  }

  Future<void> restart(WidgetTester t, {Size size = kIphonePro}) async {
    final p = await SharedPreferences.getInstance();
    final saved = {for (final k in p.getKeys()) k: p.get(k)!};
    await t.pumpWidget(const SizedBox());
    await launchApp(t, prefs: saved, size: size);
  }

  ReadingPreferences reading(WidgetTester t) => t
      .widget<HanuunkaApp>(find.byType(HanuunkaApp))
      .settingsController
      .settings
      .reading;

  ScrollPosition page(WidgetTester t) => t
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SurahDetailsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  Future<void> drag(WidgetTester t, double dy) async {
    await t.dragFrom(const Offset(190, 420), Offset(0, dy));
    await t.pumpAndSettle();
  }

  /// Style of the first overview paragraph.
  TextStyle body(WidgetTester t) => t
      .widget<Text>(
        find
            .descendant(of: key('overview-text'), matching: find.byType(Text))
            .first,
      )
      .style!;

  group('focus mode', () {
    testWidgets('hides the app bar and note, keeps content, notice and '
        'previous/next; text does not move', (t) async {
      await launchApp(t, prefs: prefs());
      await openSurah(t, 112);
      final before = t.getRect(find.byType(SectionHeader).first);
      await openMenu(t, 'menu-focus-mode');
      expect(reading(t).focusMode, isTrue);
      expect(key('toggle-favorite'), findsNothing);
      expect(key('surah-menu'), findsNothing);
      expect(key('exit-focus-mode').hitTestable(), findsOneWidget);
      expect(find.byType(BackButton).hitTestable(), findsOneWidget);
      // Never hidden: this content is not yet approved.
      expect(key('content-status-notice'), findsOneWidget);
      expect(t.getRect(find.byType(SectionHeader).first), before);
      await scrollTo(t, key('surah-next'));
      expect(key('surah-note-edit'), findsNothing);
      expect(key('surah-previous'), findsOneWidget);

      // Previous/next keeps focus mode; Back returns to the list.
      await t.ensureVisible(key('surah-next'));
      await t.pumpAndSettle();
      await t.tap(key('surah-next'));
      await settle(t);
      expect(key('exit-focus-mode').hitTestable(), findsOneWidget);
      await tapBack(t);
      await t.pumpAndSettle();
      expect(find.byType(SurahListScreen), findsOneWidget);
    });

    testWidgets('the bar leaves on scrolling down and returns on scrolling '
        'up or tapping; exit restores everything', (t) async {
      await launchApp(t, prefs: prefs('en', {PrefKeys.focusMode: true}));
      await openSurah(t, 2);
      final exit = key('exit-focus-mode').hitTestable();
      expect(exit, findsOneWidget);
      await drag(t, -500);
      expect(exit, findsNothing);
      await drag(t, 60);
      expect(exit, findsOneWidget);
      await drag(t, -300);
      expect(exit, findsNothing);
      await t.tapAt(const Offset(380, 420));
      await t.pumpAndSettle();
      expect(exit, findsOneWidget);

      final offset = page(t).pixels;
      await t.tap(exit);
      await t.pumpAndSettle();
      expect(reading(t).focusMode, isFalse);
      expect(page(t).pixels, offset);
      expect(key('toggle-favorite'), findsOneWidget);
      expect(find.byType(AppTopBar), findsOneWidget);
    });

    testWidgets('Escape leaves focus mode, not the Surah', (t) async {
      await launchApp(t, prefs: prefs('en', {PrefKeys.focusMode: true}));
      await openSurah(t, 1);
      await drag(t, -400);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(reading(t).focusMode, isFalse);
      expect(find.byType(SurahDetailsScreen), findsOneWidget);
    });

    testWidgets('with a screen reader the bar never goes away', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await launchApp(t, prefs: prefs('so', {PrefKeys.focusMode: true}));
      await openSurah(t, 2);
      await drag(t, -500);
      expect(key('exit-focus-mode').hitTestable(), findsOneWidget);
    });

    testWidgets('hidden buttons are not read or focused', (t) async {
      final handle = t.ensureSemantics();
      await launchApp(t, prefs: prefs('en', {PrefKeys.focusMode: true}));
      await openSurah(t, 2);
      final exit = find.semantics.byPredicate(
        (n) => n.tooltip == 'Exit focus mode',
      );
      expect(exit, findsOneWidget);
      await drag(t, -500);
      expect(exit, findsNothing);
      handle.dispose();
    });

    testWidgets('the saved place is not covered by the bar', (t) async {
      await launchApp(t, prefs: prefs('en', {PrefKeys.focusMode: true}));
      await openSurah(t, 2);
      await drag(t, -500);
      await drag(t, -400);
      final offset = page(t).pixels;
      await tapBack2(t);
      await openSurah(t, 2);
      expect(page(t).pixels, closeTo(offset, 2));
    });
  });

  group('reading controls', () {
    testWidgets('line height applies at once, at both ends', (t) async {
      await launchApp(t, prefs: prefs());
      await openSurah(t, 1);
      final normal = body(t).height!;
      await openMenu(t, 'menu-reading-options');
      await tapControl(t, 'line-height-increase');
      expect(body(t).height, closeTo(normal * 1.15, 1e-9));
      await tapControl(t, 'line-height-increase');
      await tapControl(t, 'line-height-increase');
      expect(body(t).height, closeTo(normal * 1.5, 1e-9));
      expect(
        t.widget<IconButton>(key('line-height-increase')).onPressed,
        isNull,
      );
      for (var i = 0; i < 4; i++) {
        await tapControl(t, 'line-height-decrease');
      }
      expect(body(t).height, closeTo(normal * 0.9, 1e-9));
      expect(
        t.widget<IconButton>(key('line-height-decrease')).onPressed,
        isNull,
      );
      await tapControl(t, 'close-reading-options');
      expect(key('reading-options'), findsNothing);
    });

    testWidgets('every Arabic font applies to the reading text', (t) async {
      await launchApp(t, prefs: prefs('ar'));
      await openSurah(t, 1);
      expect(body(t).fontFamily, ArabicFont.naskh.family);
      await openMenu(t, 'menu-reading-options');
      for (final font in ArabicFont.values.reversed) {
        await tapControl(t, 'arabic-font-${font.name}');
        expect(body(t).fontFamily, font.family);
        expect(t.takeException(), isNull);
      }
    });

    testWidgets('Somali text keeps its font; the Arabic name changes', (
      t,
    ) async {
      await launchApp(t, prefs: prefs('so', {PrefKeys.arabicFont: 'amiri'}));
      await openSurah(t, 1);
      expect(body(t).fontFamily, 'Inter');
      expect(t.widget<Text>(find.text('الفاتحة')).style!.fontFamily, 'Amiri');
    });

    testWidgets('changing the text layout keeps the reader’s place', (t) async {
      await launchApp(t, prefs: prefs());
      await openSurah(t, 2);
      for (var i = 0; i < 4; i++) {
        await drag(t, -550);
      }
      // The block at the top of the page, and how far into it.
      (Key, double) place() {
        for (final e in find.byType(ReadableWidth).evaluate()) {
          final r = t.getRect(find.byWidget(e.widget));
          if (r.top <= kToolbarHeight && r.bottom > kToolbarHeight) {
            return (
              e.widget.key ?? const ValueKey('none'),
              (kToolbarHeight - r.top) / r.height,
            );
          }
        }
        throw StateError('no block at the top');
      }

      final before = place();
      await openMenu(t, 'menu-reading-options');
      await tapControl(t, 'line-height-increase');
      await tapControl(t, 'line-height-increase');
      await tapControl(t, 'line-height-increase');
      final after = place();
      expect(after.$1, before.$1);
      expect(after.$2, closeTo(before.$2, 0.03));
      await tapControl(t, 'line-height-decrease');
      await tapControl(t, 'line-height-decrease');
      await tapControl(t, 'line-height-decrease');
      expect(place().$1, before.$1);
      expect(place().$2, closeTo(before.$2, 0.03));
    });

    testWidgets('Settings has the same controls; all persist; reset restores '
        'defaults', (t) async {
      await launchApp(t, prefs: prefs());
      await openSettings(t);
      await tapControl(t, 'line-height-increase');
      await tapControl(t, 'reading-width-narrow');
      await tapControl(t, 'arabic-font-scheherazade');
      await tapControl(t, 'focus-mode');
      await tapControl(t, 'keep-awake');
      const chosen = ReadingPreferences(
        arabicFont: ArabicFont.scheherazade,
        lineHeight: 1.15,
        width: ReadingWidth.narrow,
        focusMode: true,
        keepAwake: true,
      );
      expect(reading(t), chosen);
      await restart(t);
      expect(reading(t), chosen);
      await openSettings(t);
      await tapControl(t, 'settings-reset');
      await t.tap(find.text('Reset'));
      await t.pumpAndSettle();
      expect(reading(t), const ReadingPreferences());
      await restart(t);
      expect(reading(t), const ReadingPreferences());
    });

    testWidgets('semantics: labelled slider, radio options, switches', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await launchApp(t, prefs: prefs('en', {PrefKeys.focusMode: true}));
      await openSettings(t);
      final list = find.byType(Scrollable).first;
      await t.scrollUntilVisible(
        key('line-height-increase'),
        150,
        scrollable: list,
      );
      final slider = t.getSemantics(
        find.descendant(
          of: find.byType(SliderTheme),
          matching: find.bySemanticsLabel('Line spacing'),
        ),
      );
      expect(slider.getSemanticsData().flagsCollection.isSlider, isTrue);
      expect(slider.value, '100%');
      await t.scrollUntilVisible(
        key('arabic-font-amiri'),
        150,
        scrollable: list,
      );
      expect(
        t.getSemantics(key('arabic-font-amiri')),
        isSemantics(
          label: 'Amiri',
          isButton: true,
          hasCheckedState: true,
          isChecked: false,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await t.scrollUntilVisible(key('keep-awake'), 150, scrollable: list);
      for (final (k, name, on) in [
        ('focus-mode', 'Focus mode', true),
        ('keep-awake', 'Keep screen on', false),
      ]) {
        final node = t.getSemantics(key(k));
        expect(node.label, startsWith(name));
        expect(
          node,
          isSemantics(hasToggledState: true, isToggled: on, hasTapAction: true),
        );
      }
      handle.dispose();
    });
  });

  group('reading width', () {
    for (final (size, widths) in [
      // Phone: the margins change.
      (kIphonePro, [393 - 64.0, 393 - 32.0, 393 - 16.0]),
      // Smallest phone: narrow adds no margin, lines would be too short.
      (kSmallAndroid, [320 - 32.0, 320 - 32.0, 320 - 16.0]),
      // Tablet: the longest line changes and always has a limit.
      (const Size(1280, 800), [520 - 64.0, 640 - 32.0, 720 - 16.0]),
    ]) {
      testWidgets('at ${size.width.toInt()} dp', (t) async {
        for (final (i, w) in ReadingWidth.values.indexed) {
          await t.pumpWidget(const SizedBox());
          await launchApp(
            t,
            size: size,
            prefs: prefs('en', {PrefKeys.readingWidth: w.name}),
          );
          await openSurah(t, 1);
          final r = t.getRect(key('overview-text'));
          expect(r.width, widths[i], reason: w.name);
          expect(r.center.dx, closeTo(size.width / 2, 0.01));
        }
      });
    }

    testWidgets('large text on a phone: narrow adds no margin', (t) async {
      await launchApp(
        t,
        prefs: prefs('en', {
          PrefKeys.readingWidth: 'narrow',
          PrefKeys.textScale: 1.6,
        }),
      );
      await openSurah(t, 1);
      await scrollTo(t, key('overview-text'));
      expect(t.getRect(key('overview-text')).width, 393 - 32);
    });
  });

  group('back to top', () {
    testWidgets('appears after a screen when moving up, scrolls to the '
        'start and goes away', (t) async {
      await launchApp(t, prefs: prefs());
      await openSurah(t, 2);
      expect(key('scroll-to-top'), findsNothing);
      for (var i = 0; i < 6; i++) {
        await drag(t, -600);
      }
      expect(key('scroll-to-top'), findsNothing, reason: 'reading on');
      await drag(t, 80);
      expect(key('scroll-to-top'), findsOneWidget);
      expect(t.getSize(key('scroll-to-top')).height, 48);
      await t.tap(key('scroll-to-top'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(page(t).pixels, greaterThan(0), reason: 'moves smoothly');
      await t.pumpAndSettle();
      expect(page(t).pixels, 0);
      expect(key('scroll-to-top'), findsNothing);
    });

    testWidgets('no animation when the device asks for less motion', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await launchApp(t, prefs: prefs());
      await openSurah(t, 2);
      for (var i = 0; i < 4; i++) {
        await drag(t, -600);
      }
      await drag(t, 80);
      await t.tap(key('scroll-to-top'));
      await t.pump();
      expect(page(t).pixels, 0);
      await t.pumpAndSettle();
    });

    testWidgets('at the end it never covers the last button', (t) async {
      await launchApp(t, prefs: prefs());
      await openSurah(t, 2);
      await scrollTo(t, key('surah-next'));
      page(t).jumpTo(page(t).maxScrollExtent);
      await t.pumpAndSettle();
      expect(key('scroll-to-top'), findsOneWidget);
      expect(
        t.getRect(key('scroll-to-top')).overlaps(t.getRect(key('surah-next'))),
        isFalse,
      );
    });
  });

  group('keep screen on', () {
    /// What the native side was told, in order.
    List<Object?> native(WidgetTester t) {
      final calls = <Object?>[];
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(ScreenService.channel, (call) async {
        expect(call.method, 'keepAwake');
        calls.add(call.arguments);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(ScreenService.channel, null),
      );
      return calls;
    }

    testWidgets('off by default: the device is never asked', (t) async {
      final calls = native(t);
      await launchApp(t, prefs: prefs());
      await openSurah(t, 1);
      await tapBack(t);
      await t.pumpAndSettle();
      expect(calls, isEmpty);
    });

    testWidgets('on only while a Surah is on screen', (t) async {
      final calls = native(t);
      await launchApp(t, prefs: prefs('en', {PrefKeys.keepAwake: true}));
      expect(calls, isEmpty, reason: 'the list is not reading');
      await openSurah(t, 112);
      expect(calls, [true]);
      // The menu and the options sheet do not interrupt it.
      await openMenu(t, 'menu-reading-options');
      await tapControl(t, 'close-reading-options');
      expect(calls, [true]);
      // The note editor covers the Surah.
      await openMenu(t, 'menu-note');
      expect(calls, [true, false]);
      await tapBack(t);
      await t.pumpAndSettle();
      expect(calls, [true, false, true]);
      // Next Surah: still on at the end.
      await scrollTo(t, key('surah-next'));
      await t.tap(key('surah-next'));
      await settle(t);
      expect(calls.last, true);
      await tapBack(t);
      await t.pumpAndSettle();
      expect(calls.last, false);
    });

    testWidgets('released in the background, back on return', (t) async {
      final calls = native(t);
      addTearDown(
        () =>
            t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await launchApp(t, prefs: prefs('en', {PrefKeys.keepAwake: true}));
      await openSurah(t, 1);
      void go(AppLifecycleState s) =>
          t.binding.handleAppLifecycleStateChanged(s);
      go(AppLifecycleState.inactive);
      expect(calls, [true], reason: 'e.g. notification shade');
      go(AppLifecycleState.hidden);
      go(AppLifecycleState.paused);
      expect(calls, [true, false]);
      go(AppLifecycleState.hidden);
      go(AppLifecycleState.inactive);
      go(AppLifecycleState.resumed);
      expect(calls, [true, false, true]);
    });

    testWidgets('released after 10 minutes without a touch, back on touch', (
      t,
    ) async {
      final calls = native(t);
      await launchApp(t, prefs: prefs('en', {PrefKeys.keepAwake: true}));
      await openSurah(t, 1);
      await t.pump(const Duration(minutes: 9));
      expect(calls, [true]);
      // A touch starts the time again.
      await t.tapAt(const Offset(200, 400));
      await t.pump(const Duration(minutes: 9));
      expect(calls, [true]);
      await t.pump(const Duration(minutes: 1, seconds: 1));
      expect(calls, [true, false]);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -100));
      await t.pumpAndSettle();
      expect(calls, [true, false, true]);
      // A key counts too.
      await t.pump(const Duration(minutes: 11));
      expect(calls.last, false);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(calls.last, true);
      // Closing the page leaves no timer behind (the test would fail).
      await tapBack(t);
      await t.pumpAndSettle();
      expect(calls.last, false);
    });

    testWidgets('the switch works while reading', (t) async {
      final calls = native(t);
      await launchApp(t, prefs: prefs());
      await openSurah(t, 1);
      await openMenu(t, 'menu-reading-options');
      await tapControl(t, 'keep-awake');
      expect(calls, [true]);
      await tapControl(t, 'keep-awake');
      expect(calls, [true, false]);
    });

    testWidgets('a device that cannot do it says so', (t) async {
      await launchApp(t, prefs: prefs('en', {PrefKeys.keepAwake: true}));
      await openSurah(t, 1); // no handler: the platform has no such channel
      expect(find.textContaining('cannot be kept on'), findsOneWidget);
    });
  });

  // Largest text, narrowest phone, landscape and tablet; every font.
  for (final (i, (size, lang, theme)) in const [
    (kSmallAndroid, 'so', 'dark'),
    (kSmallAndroid, 'ar', 'light'),
    (Size(640, 320), 'ar', 'dark'),
    (Size(640, 320), 'en', 'light'),
    (Size(1280, 800), 'ar', 'light'),
    (Size(1280, 800), 'so', 'dark'),
  ].indexed) {
    testWidgets('fits ${size.width.toInt()}x${size.height.toInt()} $lang '
        '$theme, OS text 2.0, in and out of focus mode', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await launchApp(
        t,
        size: size,
        prefs: prefs(lang, {
          PrefKeys.themeMode: theme,
          PrefKeys.textScale: 1.6,
          PrefKeys.lineHeight: 1.5,
          PrefKeys.readingWidth: ReadingWidth.values[i % 3].name,
          PrefKeys.arabicFont: ArabicFont.values[i % 4].name,
        }),
      );
      await openSurah(t, 1);
      await openMenu(t, 'menu-reading-options');
      expect(t.takeException(), isNull);
      final row = key('focus-mode');
      await t.scrollUntilVisible(
        row,
        150,
        scrollable: find
            .descendant(
              of: key('reading-options'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.ensureVisible(row);
      await t.pumpAndSettle();
      // The row may be taller than the sheet here, so tap near its top.
      await t.tapAt(t.getRect(row).topCenter + const Offset(0, 24));
      await t.pumpAndSettle();
      expect(reading(t).focusMode, isTrue);
      await tapKey(t, 'close-reading-options');
      expect(t.takeException(), isNull);
      await scrollTo(t, key('surah-next'));
      expect(t.takeException(), isNull);
    });
  }

  for (final (lang, theme) in const [
    ('so', 'light'),
    ('ar', 'dark'),
    ('en', 'dark'),
    ('ar', 'light'),
  ]) {
    testWidgets('accessibility guidelines: $lang $theme', (t) async {
      final handle = t.ensureSemantics();
      Future<void> check(String where) async {
        for (final g in [
          androidTapTargetGuideline,
          iOSTapTargetGuideline,
          labeledTapTargetGuideline,
          textContrastGuideline,
        ]) {
          await expectLater(t, meetsGuideline(g), reason: where);
        }
      }

      await launchApp(t, prefs: prefs(lang, {PrefKeys.themeMode: theme}));
      await openSurah(t, 2);
      await openMenu(t, 'menu-focus-mode');
      await check('focus mode');
      await tapKey(t, 'focus-reading-options');
      await check('options, top');
      await tapControl(t, 'arabic-font-amiri');
      await check('options, fonts');
      await tapControl(t, 'keep-awake');
      await tapControl(t, 'keep-awake');
      await check('options, switches');
      await tapControl(t, 'close-reading-options');
      for (var i = 0; i < 3; i++) {
        await drag(t, -600);
      }
      await drag(t, 80);
      expect(key('scroll-to-top'), findsOneWidget);
      await check('scrolled, with back to top');
      handle.dispose();
    });
  }

  test('layout limits', () {
    expect(AppLayout.wideContentWidth, lessThanOrEqualTo(720));
    expect(AppLayout.narrowContentWidth, lessThan(AppLayout.maxContentWidth));
  });
}

/// Back works from the app bar or, when it is hidden, from the system.
Future<void> tapBack2(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}
