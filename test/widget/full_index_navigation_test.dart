import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/routes.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_spacing.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_number_badge.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';

import '../helpers/test_app.dart';

const _en = {PrefKeys.languageCode: 'en'};

void main() {
  testWidgets('every one of the 114 Surahs opens in the details screen', (
    tester,
  ) async {
    final index = await tester.runAsync(() => LocalJsonService().loadIndex());
    await launchApp(tester, prefs: _en);
    final navigator = Navigator.of(
      tester.element(find.byType(SurahListScreen)),
    );

    for (final entry in index!.surahs) {
      unawaitedPush(navigator, entry.number);
      await settle(tester);
      expect(find.byType(SurahDetailsScreen), findsOneWidget);
      expect(
        find.byType(ErrorView),
        findsNothing,
        reason: 'Surah ${entry.number}',
      );
      expect(badge(entry.number), findsOneWidget, reason: entry.id);
      expect(find.text(entry.names.en!), findsWidgets, reason: entry.id);
      expect(tester.takeException(), isNull, reason: entry.id);
      navigator.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the last Surah opens from the list and Back keeps the scroll', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en);
    await tapListRow(tester, 'surah-114');
    await settle(tester);
    expect(find.text('An-Nas'), findsWidgets);
    expect(find.text('الناس'), findsOneWidget);

    await tapBack(tester);
    await tester.pumpAndSettle();
    // Still scrolled to the end: row 114 is visible without scrolling again.
    expect(
      find.byKey(const ValueKey('surah-114')).hitTestable(),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('surah-1')), findsNothing);
  });

  testWidgets('search covers the full index (number, so, ar, en)', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    for (final (query, number) in [
      ('113', 113),
      ('cimraan', 3), // Somali
      ('الناس', 114), // Arabic
      ('Ya-Sin', 36), // English
      ('kawthar', 108),
    ]) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pump();
      expect(
        find.byKey(ValueKey('result-$number')),
        findsOneWidget,
        reason: query,
      );
    }
    await tester.tap(find.byKey(const ValueKey('result-108')));
    await settle(tester);
    expect(badge(108), findsOneWidget);
  });

  testWidgets('pending Surah works in Arabic RTL and dark mode', (
    tester,
  ) async {
    await launchApp(
      tester,
      prefs: {PrefKeys.languageCode: 'ar', PrefKeys.themeMode: 'dark'},
    );
    await tapListRow(tester, 'surah-50');
    await settle(tester);
    final title = find.text('ق');
    expect(title, findsWidgets);
    expect(Directionality.of(tester.element(title.first)), TextDirection.rtl);
    expect(Theme.of(tester.element(title.first)).brightness, Brightness.dark);
    expect(find.textContaining('قيد الإعداد'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

void unawaitedPush(NavigatorState navigator, int number) {
  navigator
      .pushNamed(AppRoutes.surah, arguments: SurahRouteArgs(number: number))
      .ignore();
}

/// The details header badge for Surah [number] (the list underneath is
/// offstage, so only the visible details page matches).
Finder badge(int number) => find.byWidgetPredicate(
  (w) =>
      w is SurahNumberBadge &&
      w.number == number &&
      w.size == AppLayout.surahHeaderBadgeSize,
);
