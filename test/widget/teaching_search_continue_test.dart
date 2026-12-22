import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/routes.dart' hide openSurah;
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_number_badge.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// Teaching text search and "Continue reading", on the real bundled
/// content.
void main() {
  Future<Surah> load(WidgetTester t, int number) async =>
      (await t.runAsync(() async {
        final service = LocalJsonService();
        final index = await service.loadIndex();
        return service.loadSurah(index.byNumber(number)!);
      }))!;

  /// The teaching index reads all 114 files in the background: let real
  /// I/O run until [finder] appears (or give up and let the test fail).
  Future<void> waitFor(WidgetTester t, Finder finder) async {
    for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
    }
  }

  Future<void> search(WidgetTester t, String query) async {
    await t.tap(find.byIcon(AppIcons.search).first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), query);
    await t.pump();
  }

  bool onScreen(WidgetTester t, Finder f) {
    final top = t.getRect(f).top;
    return top >= 0 && top < t.view.physicalSize.height;
  }

  group('teaching text search', () {
    for (final language in AppLanguage.values) {
      testWidgets('finds a teaching deep in Al-Baqarah and opens it in view '
          '(${language.code})', (t) async {
        final surah = await load(t, 2);
        final target = surah.prohibitions.last;
        // The first four words of the last prohibition's explanation.
        final phrase = target.explanation
            .of(language)!
            .split(RegExp(r'\s+'))
            .take(4)
            .join(' ');
        await launchApp(t, prefs: {PrefKeys.languageCode: language.code});
        await search(t, phrase);

        final result = find.byKey(ValueKey('teaching-result-${target.id}'));
        await waitFor(t, result);
        await t.scrollUntilVisible(
          result,
          300,
          scrollable: find.byType(Scrollable).last,
        );
        expect(t.takeException(), isNull);
        await t.tap(result);
        await settle(t);

        expect(
          t.widget<SurahDetailsScreen>(find.byType(SurahDetailsScreen)).args,
          isA<SurahRouteArgs>().having((a) => a.number, 'number', 2),
        );
        final item = find.byKey(ValueKey(target.id));
        expect(item, findsOneWidget, reason: 'scrolled to the teaching');
        expect(onScreen(t, item), isTrue);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('an overview match opens the Surah at the top', (t) async {
      final surah = await load(t, 103);
      final phrase = surah.overview.text
          .of(AppLanguage.en)!
          .split(RegExp(r'\s+'))
          .take(5)
          .join(' ');
      await launchApp(t, prefs: {PrefKeys.languageCode: 'en'});
      await search(t, phrase);
      final result = find.byKey(const ValueKey('teaching-result-103'));
      await waitFor(t, result);
      await t.scrollUntilVisible(
        result,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await t.tap(result);
      await settle(t);
      expect(find.byKey(const ValueKey('reading-content')), findsOneWidget);
    });

    testWidgets('release builds search no unapproved teaching', (t) async {
      final surah = await load(t, 2);
      final phrase = surah.commands.first.explanation
          .of(AppLanguage.en)!
          .split(RegExp(r'\s+'))
          .take(4)
          .join(' ');
      await launchApp(
        t,
        prefs: {PrefKeys.languageCode: 'en'},
        allowsUnverified: false,
      );
      await search(t, phrase);
      // Once the (empty) index is ready, the screen says "No results".
      await waitFor(t, find.text('No results'));
      expect(find.text('No results'), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => '${w.key}'.contains('teaching-result-')),
        findsNothing,
      );
    });

    testWidgets('short queries search names only, without waiting', (t) async {
      await launchApp(t, prefs: {PrefKeys.languageCode: 'en'});
      await search(t, 'ya');
      expect(find.byKey(const ValueKey('result-36')), findsOneWidget);
      expect(find.text('Teachings'), findsNothing);
      expect(find.text('Searching the teachings…'), findsNothing);
    });
  });

  testWidgets('teaching results fit at 320 dp, 2.0× text, all languages, '
      'and meet tap-target and label guidelines', (t) async {
    final handle = t.ensureSemantics();
    for (final language in AppLanguage.values) {
      final surah = await load(t, 2);
      final phrase = surah.commands.first.title.of(language)!;
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await launchApp(
        t,
        size: kSmallAndroid,
        prefs: {PrefKeys.languageCode: language.code},
      );
      await search(t, phrase);
      // Any teaching result (the title may match several).
      final result = find.byWidgetPredicate(
        (w) => '${w.key}'.contains('teaching-result-'),
      );
      await waitFor(t, result);
      expect(result, findsWidgets, reason: language.code);
      expect(t.takeException(), isNull, reason: language.code);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  });

  testWidgets('all results start at the same edge, short or long', (t) async {
    // Wide enough that short results do not fill the line.
    await launchApp(
      t,
      prefs: {PrefKeys.languageCode: 'en'},
      size: const Size(800, 1280),
    );
    await search(t, 'patience');
    final results = find.byWidgetPredicate(
      (w) => '${w.key}'.contains('teaching-result-'),
    );
    await waitFor(t, results);
    final lefts = {
      for (final e in results.evaluate())
        t.getRect(find.byWidget(e.widget)).left,
    };
    final widths = {
      for (final e in results.evaluate())
        t.getRect(find.byWidget(e.widget)).width,
    };
    expect(widths, hasLength(1), reason: 'every result fills the row');
    expect(results.evaluate().length, greaterThan(1));
    expect(lefts, hasLength(1));
  });

  group('continue reading', () {
    final row = find.byKey(const ValueKey('continue-reading'));

    testWidgets('hidden until a Surah is opened, then shown and saved', (
      t,
    ) async {
      await launchApp(t, prefs: {PrefKeys.languageCode: 'en'});
      expect(row, findsNothing);

      await openSurah(t, 36);
      await tapBack(t);
      await t.pumpAndSettle();
      // The list keeps its scroll position; the row is at the top.
      await t.scrollUntilVisible(
        row,
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: row,
          matching: find.byWidgetPredicate(
            (w) => w is SurahNumberBadge && w.number == 36,
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('Continue reading'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(PrefKeys.lastReadSurah), 36);
    });

    testWidgets('after a restart it opens the saved Surah', (t) async {
      await launchApp(
        t,
        prefs: {PrefKeys.languageCode: 'ar', PrefKeys.lastReadSurah: 18},
      );
      expect(row, findsOneWidget);
      // Read as one button, starting with the label.
      expect(
        t.getSemantics(row).label,
        anyOf(startsWith('متابعة القراءة'), contains('متابعة القراءة')),
      );
      await t.tap(row);
      await settle(t);
      expect(find.byType(SurahDetailsScreen), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is SurahNumberBadge && w.number == 18),
        findsWidgets,
      );
    });

    testWidgets('prev/next updates it', (t) async {
      await launchApp(
        t,
        prefs: {PrefKeys.languageCode: 'so', PrefKeys.lastReadSurah: 1},
      );
      await openSurah(t, 112);
      await scrollTo(t, find.byKey(const ValueKey('surah-next')));
      await t.tap(find.byKey(const ValueKey('surah-next')));
      await settle(t);
      await tapBack(t);
      await t.pumpAndSettle();
      expect(find.byType(SurahListScreen), findsOneWidget);
      await t.scrollUntilVisible(
        row,
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.byWidgetPredicate(
            (w) => w is SurahNumberBadge && w.number == 113,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an invalid saved value shows nothing and never throws', (
      t,
    ) async {
      for (final Object bad in [0, 999, 'x']) {
        await launchApp(
          t,
          prefs: {PrefKeys.languageCode: 'en', PrefKeys.lastReadSurah: bad},
        );
        expect(t.takeException(), isNull);
        expect(row, findsNothing, reason: '$bad');
      }
    });

    testWidgets('fits at 320 dp with 2.0× text in all languages', (t) async {
      for (final language in AppLanguage.values) {
        t.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await launchApp(
          t,
          size: kSmallAndroid,
          prefs: {
            PrefKeys.languageCode: language.code,
            PrefKeys.lastReadSurah: 2,
          },
        );
        expect(row, findsOneWidget);
        expect(t.takeException(), isNull, reason: language.code);
      }
    });
  });
}
