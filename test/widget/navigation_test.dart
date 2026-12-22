import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/features/about/about_screen.dart';
import 'package:hanuunkaquraanka/features/search/search_screen.dart';
import 'package:hanuunkaquraanka/features/settings/settings_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';

import '../helpers/test_app.dart';

const _en = {PrefKeys.languageCode: 'en'};

Future<void> _systemBack(WidgetTester tester) async {
  // Simulates the Android system back button / gesture.
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('list -> details -> system back -> list', (tester) async {
    await launchApp(tester, prefs: _en);
    await tester.tap(find.byKey(const ValueKey('surah-2')));
    await tester.pumpAndSettle();
    expect(find.byType(SurahDetailsScreen), findsOneWidget);
    expect(find.text('Al-Baqarah'), findsWidgets);

    await _systemBack(tester);
    expect(find.byType(SurahDetailsScreen), findsNothing);
    expect(find.byType(SurahListScreen), findsOneWidget);
  });

  testWidgets('details has three sections, refs and the draft notice', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en);
    await tester.tap(find.byKey(const ValueKey('surah-1')));
    await tester.pumpAndSettle();

    // Pilot draft: labelled as not approved and not for distribution.
    expect(find.textContaining('DRAFT, IN PREPARATION'), findsOneWidget);
    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.text('Makki · 7 āyāt'), findsWidgets);
    for (final key in ['overview', 'commands', 'prohibitions']) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('section-$key')),
        200,
      );
      expect(find.byKey(ValueKey('section-$key')), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('section-prohibitions')),
        matching: find.textContaining('3 items'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a short Surah shows its few items without padding', (
    tester,
  ) async {
    // Surah 103 (pilot draft, 3 āyāt): 4 derived guidance points and one
    // derived warning, never padded to 10.
    await launchApp(tester, prefs: _en);
    await tapListRow(tester, 'surah-103');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const ValueKey('section-commands')));
    expect(find.textContaining('4 items'), findsOneWidget);
    await scrollTo(tester, find.byKey(const ValueKey('section-prohibitions')));
    expect(find.textContaining('1 item'), findsWidgets);
    expect(find.text('In preparation'), findsNothing);
  });

  testWidgets('next/previous replace the details page', (tester) async {
    await launchApp(tester, prefs: _en);
    await tester.tap(find.byKey(const ValueKey('surah-1')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('surah-next')),
      300,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('surah-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('surah-next')));
    await tester.pumpAndSettle();
    expect(find.text('Al-Baqarah'), findsWidgets);

    // Back goes to the list, not to the previous Surah.
    await _systemBack(tester);
    expect(find.byType(SurahListScreen), findsOneWidget);
    expect(find.byType(SurahDetailsScreen), findsNothing);
  });

  group('search', () {
    Future<void> openSearch(
      WidgetTester tester, [
      Map<String, Object> prefs = _en,
    ]) async {
      await launchApp(tester, prefs: prefs);
      await tester.tap(find.byTooltip(prefs == _en ? 'Search' : 'بحث'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
    }

    testWidgets('initial, results, open result, clear, no results', (
      tester,
    ) async {
      await openSearch(tester);
      expect(find.text('Find a Surah'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'baqara');
      await tester.pump();
      expect(find.byKey(const ValueKey('result-2')), findsOneWidget);
      // The count also includes teaching matches (text search): check that
      // Al-Baqarah is the only Surah result.
      expect(
        find.byWidgetPredicate((w) => '${w.key}'.startsWith("[<'result-")),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('result-2')));
      await tester.pumpAndSettle();
      expect(find.byType(SurahDetailsScreen), findsOneWidget);
      await _systemBack(tester);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.text('Find a Surah'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('matches number, Somali and Arabic names', (tester) async {
      await openSearch(tester);
      for (final (query, number) in [
        ('112', 112),
        ('casr', 103), // Somali "Al-Casr"
        ('الفاتحه', 1), // Arabic without tā' marbūṭa
        ('١٠٣', 103), // Eastern Arabic digits
      ]) {
        await tester.enterText(find.byType(TextField), query);
        await tester.pump();
        expect(
          find.byKey(ValueKey('result-$number')),
          findsOneWidget,
          reason: query,
        );
      }
    });
  });

  group('settings', () {
    Future<void> openSettings(WidgetTester tester) async {
      await launchApp(tester, prefs: _en);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    }

    testWidgets('language applies immediately (RTL)', (tester) async {
      await openSettings(tester);
      await tester.tap(find.byKey(const ValueKey('settings-language-ar')));
      await tester.pumpAndSettle();
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('الإعدادات'))),
        TextDirection.rtl,
      );
    });

    testWidgets('dark mode applies immediately', (tester) async {
      await openSettings(tester);
      await tester.tap(find.byKey(const ValueKey('theme-dark')));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('text size control updates the value', (tester) async {
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('text-size-increase')),
        200,
      );
      await tester.tap(find.byKey(const ValueKey('text-size-increase')));
      await tester.pumpAndSettle();
      expect(find.text('115%'), findsOneWidget);
    });

    testWidgets('sources row opens About at the methodology section', (
      tester,
    ) async {
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-sources')),
        200,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-sources')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-sources')));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('•  Tafsir Ibn Kathir').hitTestable(), findsOneWidget);
    });

    testWidgets('version row shows the app version', (tester) async {
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('Version'), 200);
      expect(find.text('$kAppVersion ($kAppBuildNumber)'), findsOneWidget);
    });
  });

  testWidgets('About states content is not yet reviewed', (tester) async {
    await launchApp(tester, prefs: _en);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-about')),
      200,
    );
    // Bring the whole row on screen, not just its top edge.
    await tester.ensureVisible(find.byKey(const ValueKey('settings-about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-about')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('no religious content has been reviewed yet'),
      findsOneWidget,
    );
    expect(
      find.textContaining('not a replacement for the Quran'),
      findsOneWidget,
    );
  });
}
