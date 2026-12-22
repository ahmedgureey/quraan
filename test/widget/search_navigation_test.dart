import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/theme/app_spacing.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_number_badge.dart';
import 'package:hanuunkaquraanka/features/search/search_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';

import '../helpers/test_app.dart';

/// Phase 15: search screen and navigation over the real bundled index.
void main() {
  Finder result(int n) => find.byKey(ValueKey('result-$n'));
  Finder detailsBadge(int n) => find.byWidgetPredicate(
    (w) =>
        w is SurahNumberBadge &&
        w.number == n &&
        w.size == AppLayout.surahHeaderBadgeSize,
  );

  Future<void> openSearch(WidgetTester tester, String lang) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: lang});
    await tester.tap(find.byIcon(AppIcons.search).first);
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
  }

  Future<void> type(WidgetTester tester, String q) async {
    await tester.enterText(find.byType(TextField), q);
    await tester.pump();
  }

  testWidgets('results update while typing, partial names, in all scripts', (
    tester,
  ) async {
    await openSearch(tester, 'en');
    // Empty query: the hint state, no results.
    expect(find.text('Find a Surah'), findsOneWidget);
    await type(tester, 'b');
    expect(result(2), findsOneWidget); // Al-Baqarah
    await type(tester, 'baqa');
    expect(result(2), findsOneWidget);
    // The count also includes teaching matches (text search): check that
    // Al-Baqarah is the only Surah result.
    expect(
      find.byWidgetPredicate((w) => '${w.key}'.startsWith("[<'result-")),
      findsOneWidget,
    );
    for (final (q, n) in [
      ('36', 36),
      ('Yaa-Siin', 36), // Somali
      ('يس', 36), // Arabic
      ('الْكَوْثَر', 108), // Arabic with diacritics
      ('  KAWTHAR ', 108), // English, case and spaces
    ]) {
      await type(tester, q);
      expect(result(n), findsOneWidget, reason: q);
    }
  });

  testWidgets('no results shows the empty state; clear restores the hint', (
    tester,
  ) async {
    await openSearch(tester, 'en');
    await type(tester, 'qqqzz');
    expect(find.text('No results'), findsOneWidget);
    expect(find.textContaining('qqqzz'), findsWidgets);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Find a Surah'), findsOneWidget);
    expect(find.byTooltip('Clear search'), findsNothing);
  });

  testWidgets('a result opens its Surah; Back returns with the query kept', (
    tester,
  ) async {
    await openSearch(tester, 'so');
    await type(tester, 'cimraan');
    await tester.tap(result(3));
    await settle(tester);
    expect(find.byType(SurahDetailsScreen), findsOneWidget);
    expect(detailsBadge(3), findsOneWidget);
    expect(find.text('Aali-Cimraan'), findsWidgets); // Somali name kept

    await tapBack(tester);
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.text('cimraan'), findsOneWidget); // query still there
    expect(result(3), findsOneWidget);

    await tapBack(tester);
    await tester.pumpAndSettle();
    expect(find.byType(SurahListScreen), findsOneWidget);
  });

  testWidgets('Android system back pops Details, then Search, to the list', (
    tester,
  ) async {
    await openSearch(tester, 'en');
    await type(tester, '112');
    await tester.tap(result(112));
    await settle(tester);
    expect(detailsBadge(112), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SurahListScreen), findsOneWidget);
    expect(find.byType(SearchScreen), findsNothing);
  });

  testWidgets('a double tap on a result opens one Surah, not two', (
    tester,
  ) async {
    await openSearch(tester, 'en');
    await type(tester, '1');
    // Two taps in the same frame, before the route transition starts.
    await tester.tap(result(1));
    await tester.tap(result(1));
    await settle(tester);
    expect(detailsBadge(1), findsOneWidget);
    await tapBack(tester);
    await tester.pumpAndSettle();
    // One Back is enough: the search screen is directly underneath.
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.byType(SurahDetailsScreen), findsNothing);
  });

  testWidgets('Arabic: RTL search, localized names, Arabic UI kept', (
    tester,
  ) async {
    await openSearch(tester, 'ar');
    expect(
      Directionality.of(tester.element(find.byType(SearchScreen))),
      TextDirection.rtl,
    );
    expect(find.text('ابحث عن سورة'), findsOneWidget);
    await type(tester, 'Al-Ikhlas'); // Latin query in the Arabic UI
    expect(result(112), findsOneWidget);
    expect(
      find.descendant(of: result(112), matching: find.text('الإخلاص')),
      findsWidgets,
    );
    await tester.tap(result(112));
    await settle(tester);
    final details = find.byType(SurahDetailsScreen);
    expect(Directionality.of(tester.element(details)), TextDirection.rtl);
    expect(find.text('المعنى العام'), findsWidgets); // Arabic section title
    expect(tester.takeException(), isNull);
  });

  testWidgets('English UI shows English names in results', (tester) async {
    await openSearch(tester, 'en');
    await type(tester, 'cimraan');
    expect(
      find.descendant(of: result(3), matching: find.text("Ali 'Imran")),
      findsOneWidget,
    );
  });
}
