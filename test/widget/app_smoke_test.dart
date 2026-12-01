import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('first launch: splash -> language selection -> home', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await settle(tester);

    // No saved language: all three options are offered.
    expect(find.text('Af-Soomaali'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-confirm')));
    await settle(tester);

    expect(find.text('Surahs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('returning Arabic user goes straight to home in RTL', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(prefs: {PrefKeys.languageCode: 'ar'}),
    );
    await settle(tester);

    expect(find.text('السور'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('السور'))),
      TextDirection.rtl,
    );
  });

  testWidgets('Somali locale works via fallback framework localizations', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(prefs: {PrefKeys.languageCode: 'so'}),
    );
    await settle(tester);

    expect(find.text('Suuradaha'), findsOneWidget);
    final context = tester.element(find.text('Suuradaha'));
    expect(Directionality.of(context), TextDirection.ltr);
    expect(MaterialLocalizations.of(context), isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation: home -> details, search, settings -> about', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(prefs: {PrefKeys.languageCode: 'en'}),
    );
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('open-sample-surah')));
    await tester.pumpAndSettle();
    expect(find.text('Surah 1'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Search'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await settle(tester);
    expect(find.text('Offline asset check: OK'), findsOneWidget);
  });

  testWidgets('changing language in Settings switches to RTL immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(prefs: {PrefKeys.languageCode: 'en'}),
    );
    await settle(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('الإعدادات'))),
      TextDirection.rtl,
    );
  });

  testWidgets('settings screen does not overflow at maximum text scale', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      await buildTestApp(
        prefs: {PrefKeys.languageCode: 'so', PrefKeys.textScale: 1.6},
      ),
    );
    await settle(tester);

    await tester.tap(find.byTooltip('Dejinta'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
