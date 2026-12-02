import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';

import '../helpers/test_app.dart';

/// Phase 9 reading-experience checks with the real pilot drafts.
const _en = {PrefKeys.languageCode: 'en'};

void main() {
  testWidgets('references show the Tafsir source and verse numbers', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en);
    await openSurah(tester, 103);
    final toggle = find.text('Show references').at(1); // first teaching
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.textContaining("Tafsir al-Sa'di"), findsWidgets);
    expect(find.textContaining('Āyah 3'), findsWidgets);
    expect(find.text('Derived from Tafsir'), findsWidgets);
  });

  testWidgets('Al-Baqarah long content lists all 10 + 10 items', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en);
    await openSurah(tester, 2);
    expect(find.textContaining('10 items'), findsNWidgets(2)); // both sections
    await tester.scrollUntilVisible(find.text('Do not conceal testimony'), 400);
    expect(find.text('Do not conceal testimony'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (scale, stacked) in [(1.0, false), (1.6, true)]) {
    testWidgets('previous/next at text scale $scale: stacked = $stacked', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await launchApp(tester, prefs: _en, size: kIphoneSe);
      await openSurah(tester, 2);
      final next = find.byKey(const ValueKey('surah-next'));
      await tester.scrollUntilVisible(next, 400);
      await tester.pumpAndSettle();
      final prev = tester.getRect(find.byKey(const ValueKey('surah-previous')));
      final nxt = tester.getRect(next);
      expect(nxt.top > prev.bottom, stacked);
      expect(tester.takeException(), isNull);
    });
  }
}
