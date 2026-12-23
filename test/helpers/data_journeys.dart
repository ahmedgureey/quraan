import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/app.dart';
import 'package:hanuunkaquraanka/app/routes.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_spacing.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_number_badge.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';

import 'test_app.dart';

/// Phase 14 data journeys over the real bundled JSON. Shared by the widget
/// test (flutter_tester) and integration_test/app_test.dart (device), so
/// both run exactly the same checks.

TextDirection _direction(AppLanguage l) =>
    l == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr;

Future<T> _io<T>(WidgetTester tester, Future<T> Function() f) async =>
    (await tester.runAsync(f)) as T;

/// Opens every Surah in [language] through the details route: each shows
/// its own file's overview, all three sections, the right direction, no
/// error; Back returns to the list.
Future<void> openEverySurah(WidgetTester tester, AppLanguage language) async {
  final service = LocalJsonService();
  final List<SurahSummary> entries = (await _io(
    tester,
    service.loadIndex,
  )).surahs;
  await launchApp(tester, prefs: {PrefKeys.languageCode: language.code});
  final list = find.byType(SurahListScreen);
  final navigator = Navigator.of(tester.element(list));
  expect(Directionality.of(tester.element(list)), _direction(language));
  expect(entries.map((e) => e.number), List.generate(114, (i) => i + 1));

  for (final entry in entries) {
    final Surah file = await _io(tester, () => service.loadSurah(entry));
    navigator
        .pushNamed(
          AppRoutes.surah,
          arguments: SurahRouteArgs(number: entry.number),
        )
        .ignore();
    await settle(tester);

    final details = find.byType(SurahDetailsScreen);
    expect(details, findsOneWidget, reason: entry.id);
    expect(find.byType(ErrorView), findsNothing, reason: entry.id);
    expect(
      find.byWidgetPredicate(
        (w) => w is SurahNumberBadge && w.number == entry.number,
      ),
      findsWidgets,
      reason: entry.id,
    );
    expect(Directionality.of(tester.element(details)), _direction(language));
    // This Surah's own overview, in this language.
    final first = file.overview.text.of(language)!.split('\n\n').first;
    expect(
      find.text(first, skipOffstage: false),
      findsOneWidget,
      reason: '${entry.id} ${language.code} overview',
    );
    for (final key in ['commands', 'prohibitions']) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('section-$key')),
        600,
        scrollable: find
            .descendant(of: details, matching: find.byType(Scrollable))
            .first,
      );
      // Lay out the jump to this heading before scrolling on: otherwise the
      // next drag adds to it and can pass a heading that follows closely.
      await tester.pump();
    }
    expect(tester.takeException(), isNull, reason: entry.id);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(SurahListScreen), findsOneWidget);
  }
}

/// Switches language while Surah [number] is open: the same Surah stays,
/// and only the new language's text is on screen.
Future<void> switchLanguageOnSurah(WidgetTester tester, int number) async {
  final service = LocalJsonService();
  final entry = (await _io(tester, service.loadIndex)).byNumber(number)!;
  final Surah file = await _io(tester, () => service.loadSurah(entry));
  setScreenSize(tester, kIphonePro);
  final HanuunkaApp root = await buildTestApp(
    prefs: {PrefKeys.languageCode: 'so'},
  );
  await tester.pumpWidget(root);
  await settle(tester);
  Navigator.of(tester.element(find.byType(SurahListScreen)))
      .pushNamed(AppRoutes.surah, arguments: SurahRouteArgs(number: number))
      .ignore();
  await settle(tester);

  for (final language in [AppLanguage.ar, AppLanguage.en, AppLanguage.so]) {
    await _io(tester, () => root.settingsController.setLanguage(language));
    await settle(tester);
    final details = find.byType(SurahDetailsScreen);
    expect(details, findsOneWidget);
    // Back to the top (the previous round scrolled to a teaching).
    final badge = find.byWidgetPredicate(
      (w) => w is SurahNumberBadge && w.number == number,
    );
    await tester.scrollUntilVisible(
      badge,
      -300,
      maxScrolls: 400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(badge, findsWidgets);
    expect(Directionality.of(tester.element(details)), _direction(language));
    final title = file.commands.first.title;
    // Details builds blocks lazily: bring the first teaching on screen.
    await scrollTo(tester, find.text(title.of(language)!));
    expect(
      find.text(title.of(language)!, skipOffstage: false),
      findsOneWidget,
      reason: language.code,
    );
    for (final other in AppLanguage.values.where((l) => l != language)) {
      expect(
        find.text(title.of(other)!, skipOffstage: false),
        findsNothing,
        reason: '${other.code} text left after switching',
      );
    }
    expect(tester.takeException(), isNull);
  }
}

/// Search journey (Phase 15): in [language], every Surah is found by its
/// number and by its name in that language; a few results are opened and
/// Back returns to the search screen with the query kept.
Future<void> searchEverySurah(WidgetTester tester, AppLanguage language) async {
  final List<SurahSummary> entries = (await _io(
    tester,
    LocalJsonService().loadIndex,
  )).surahs;
  await launchApp(tester, prefs: {PrefKeys.languageCode: language.code});
  final navigator = Navigator.of(tester.element(find.byType(SurahListScreen)));
  navigator.pushNamed(AppRoutes.search).ignore();
  await settle(tester);
  final field = find.byType(TextField);
  Finder result(int n) => find.byKey(ValueKey('result-$n'));

  for (final entry in entries) {
    for (final query in ['${entry.number}', entry.names.of(language)!]) {
      await tester.enterText(field, query);
      await tester.pump();
      expect(result(entry.number), findsOneWidget, reason: query);
    }
  }

  for (final number in [1, 36, 114]) {
    final query = entries[number - 1].names.of(language)!;
    await tester.enterText(field, query);
    await tester.pump();
    await tester.tap(result(number));
    await settle(tester);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is SurahNumberBadge &&
            w.number == number &&
            w.size == AppLayout.surahHeaderBadgeSize,
      ),
      findsOneWidget,
    );
    expect(
      Directionality.of(tester.element(find.byType(SurahDetailsScreen))),
      _direction(language),
    );
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text(query), findsWidgets); // query kept in the field
  }
  expect(tester.takeException(), isNull);
}
