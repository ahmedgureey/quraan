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
    final firstTeaching = find.byKey(const ValueKey('section-commands'));
    await scrollTo(tester, firstTeaching);
    await scrollTo(tester, find.text('1.'));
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
    for (final s in ['commands', 'prohibitions']) {
      final header = find.byKey(ValueKey('section-$s'));
      await scrollTo(tester, header);
      expect(
        find.descendant(of: header, matching: find.textContaining('10 items')),
        findsOneWidget,
        reason: s,
      );
    }
    await scrollTo(tester, find.text('Do not conceal testimony'));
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
      await scrollTo(tester, next);
      final prev = tester.getRect(find.byKey(const ValueKey('surah-previous')));
      final nxt = tester.getRect(next);
      expect(nxt.top > prev.bottom, stacked);
      expect(tester.takeException(), isNull);
    });
  }

  // Batches 10.1–10.2: long drafts in Arabic RTL, smallest phone, 2.0x text.
  for (final n in [
    3,
    4,
    7,
    9,
    16,
    17,
    22,
    24,
    33,
    49,
    58,
    65,
    73,
    89,
    96,
    107,
  ]) {
    testWidgets('Surah $n draft reads to the end: ar, 320dp, 2.0x', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await launchApp(
        tester,
        prefs: {PrefKeys.languageCode: 'ar'},
        size: kSmallAndroid,
      );
      await openSurah(tester, n);
      expect(
        Directionality.of(tester.element(find.byType(Scaffold).last)),
        TextDirection.rtl,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('surah-next')),
        600,
        maxScrolls: 400,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
