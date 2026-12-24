import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/app.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/localization/app_locales.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/app_top_bar.dart';
import 'package:hanuunkaquraanka/core/widgets/readable_width.dart';
import 'package:hanuunkaquraanka/core/widgets/section_header.dart';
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

  testWidgets('the Surah menu changes the language in place', (t) async {
    await launchApp(t, prefs: prefs());
    await openSurah(t, 112);
    for (final language in [AppLanguage.ar, AppLanguage.en, AppLanguage.so]) {
      await openMenu(t, 'menu-language-${language.code}');
      expect(
        AppLocales.of(t.element(find.byType(SurahDetailsScreen))),
        language,
      );
      await tapKey(t, 'surah-menu');
      expect(
        find.descendant(
          of: key('menu-language-${language.code}'),
          matching: find.byIcon(AppIcons.selected),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(AppIcons.selected), findsOneWidget);
      await t.tapAt(const Offset(5, 300));
      await t.pumpAndSettle();
    }
  });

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
    testWidgets('hides the app bar and note, keeps content and '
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
        (n) => n.tooltip == 'Exit full screen',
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
      await tapControl(t, 'arabic-font-scheherazade');
      const chosen = ReadingPreferences(
        arabicFont: ArabicFont.scheherazade,
        lineHeight: 1.15,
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

    testWidgets('semantics: labelled value and radio options', (t) async {
      final handle = t.ensureSemantics();
      await launchApp(t, prefs: prefs('en', {PrefKeys.focusMode: true}));
      await openSettings(t);
      final list = find.byType(Scrollable).first;
      await t.scrollUntilVisible(
        key('line-height-increase'),
        150,
        scrollable: list,
      );
      expect(
        t.getSemantics(find.bySemanticsLabel('Line spacing')),
        isSemantics(value: '100%', isLiveRegion: true),
      );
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
      handle.dispose();
    });
  });

  testWidgets('reading lines have a limit on a tablet', (t) async {
    await launchApp(t, size: const Size(1280, 800), prefs: prefs('en'));
    await openSurah(t, 1);
    final r = t.getRect(key('overview-text'));
    expect(r.width, 640 - 32.0);
    expect(r.center.dx, closeTo(640, 0.01));
  });

  testWidgets('removed at the owner\'s request: text width, the Privacy row, '
      'the licences button, the focus and screen-on switches, backup and '
      'Tafsir sources in Settings', (t) async {
    await launchApp(t, prefs: prefs('en'));
    await openSettings(t);
    await scrollTo(t, key('settings-about'));
    for (final k in [
      'focus-mode',
      'keep-awake',
      'settings-backup',
      'settings-sources',
    ]) {
      expect(find.byKey(ValueKey(k), skipOffstage: false), findsNothing);
    }
    expect(find.text('Privacy'), findsNothing);
    expect(find.text('Text width'), findsNothing);
    await t.tap(key('settings-about'));
    await settle(t);
    expect(find.text('Open-source licenses'), findsNothing);
    // What the app stores is still explained here.
    expect(find.byIcon(AppIcons.offline, skipOffstage: false), findsOneWidget);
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
          PrefKeys.arabicFont: ArabicFont.values[i % 4].name,
        }),
      );
      await openSurah(t, 1);
      await openMenu(t, 'menu-reading-options');
      expect(t.takeException(), isNull);
      await tapKey(t, 'close-reading-options');
      await tapKey(t, 'surah-menu');
      expect(key('menu-language-en'), findsOneWidget);
      expect(t.takeException(), isNull);
      await tapKey(t, 'menu-focus-mode');
      expect(reading(t).focusMode, isTrue);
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
}

/// Back works from the app bar or, when it is hidden, from the system.
Future<void> tapBack2(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}
