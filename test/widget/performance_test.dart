// leak_tracker_flutter_testing ships with flutter_test (SDK); it is not a
// separate dependency.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/theme/app_theme.dart';
import 'package:hanuunkaquraanka/core/widgets/surah_list_item.dart';
import 'package:hanuunkaquraanka/core/widgets/teaching_item.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

import '../helpers/test_app.dart';

/// Phase 20: guards for the measured optimizations
/// (PERFORMANCE_OPTIMIZATION_REPORT.md).
void main() {
  test('themes are built once per language and brightness (P1)', () {
    for (final l in AppLanguage.values) {
      expect(identical(AppTheme.light(l), AppTheme.light(l)), isTrue);
      expect(identical(AppTheme.dark(l), AppTheme.dark(l)), isTrue);
    }
    expect(
      identical(AppTheme.light(AppLanguage.so), AppTheme.light(AppLanguage.ar)),
      isFalse,
    );
  });

  testWidgets('a text-size step does not rebuild the whole app (P1)', (
    t,
  ) async {
    await launchApp(t, prefs: {PrefKeys.languageCode: 'so'});
    await t.tap(find.byIcon(AppIcons.settings).first);
    await t.pumpAndSettle();
    var rebuilds = 0;
    debugOnRebuildDirtyWidget = (_, _) => rebuilds++;
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    await t.tap(find.byKey(const ValueKey('text-size-increase')));
    await t.pumpAndSettle();
    debugOnRebuildDirtyWidget = null;
    // Measured here: 2,207 without the theme cache, 475 with it.
    printOnFailure('rebuilds: $rebuilds');
    expect(rebuilds, lessThan(1000));
  });

  testWidgets('lists build only what is on screen (P2)', (t) async {
    await launchApp(t, prefs: {PrefKeys.languageCode: 'en'});
    expect(
      find.byType(SurahListItem, skipOffstage: false).evaluate().length,
      lessThan(20),
    );
    // Al-Baqarah has 20 teachings; none is below the header on open.
    await openSurah(t, 2);
    expect(
      find.byType(TeachingItem, skipOffstage: false).evaluate().length,
      lessThan(20),
    );
    // They are built as the reader scrolls, and the end is reachable.
    await scrollTo(t, find.byKey(const ValueKey('surah-next')));
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'a full journey leaves no undisposed objects (leak tracker)',
    experimentalLeakTesting: LeakTesting.settings.withTrackedAll().withIgnored(
      createdByTestHelpers: true,
    ),
    (t) async {
      await launchApp(t, prefs: {PrefKeys.languageCode: 'so'});
      for (final n in [1, 2, 112]) {
        await openSurah(t, n);
        await tapBack(t);
        await t.pumpAndSettle();
      }
      await t.tap(find.byIcon(AppIcons.search).first);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'al');
      await t.pump();
      await tapBack(t);
      await t.pumpAndSettle();
      await t.tap(find.byIcon(AppIcons.settings).first);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('theme-dark')));
      await t.pumpAndSettle();
      await tapBack(t);
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
    },
  );
}
