import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';

import '../helpers/test_app.dart';

/// Visits every screen in each language × theme at the narrowest phone and
/// maximum text scale, plus common phone sizes, and fails on any overflow or
/// exception.
void main() {
  Future<void> visitAllScreens(WidgetTester tester, String reason) async {
    void check(String screen) =>
        expect(tester.takeException(), isNull, reason: '$reason · $screen');

    check('list');
    final searchTooltip = find.byWidgetPredicate(
      (w) =>
          w is IconButton &&
          w.icon is Icon &&
          (w.icon as Icon).icon == Icons.search,
    );
    final settingsButton = find.byWidgetPredicate(
      (w) =>
          w is IconButton &&
          w.icon is Icon &&
          (w.icon as Icon).icon == Icons.settings_outlined,
    );

    // Details: the longest sample (all 10 + 10 items, long overview).
    await tapListRow(tester, 'surah-2');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const ValueKey('section-prohibitions')));
    check('details (long)');
    await tapBack(tester);
    await tester.pumpAndSettle();

    // Details: short sample with an empty section.
    await tapListRow(tester, 'surah-112');
    await tester.pumpAndSettle();
    check('details (short)');
    await tapBack(tester);
    await tester.pumpAndSettle();

    await tester.tap(searchTooltip);
    await tester.pumpAndSettle();
    check('search initial');
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump();
    check('search results');
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    check('search no results');
    await tapBack(tester);
    await tester.pumpAndSettle();

    await tester.tap(settingsButton);
    await tester.pumpAndSettle();
    check('settings');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-about')),
      300,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('settings-about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-about')));
    await tester.pumpAndSettle();
    check('about');
  }

  for (final language in AppLanguage.values) {
    for (final theme in ['light', 'dark']) {
      testWidgets('all screens: ${language.code} · $theme · 320dp · 2.0x', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await launchApp(
          tester,
          size: kSmallAndroid,
          prefs: {
            PrefKeys.languageCode: language.code,
            PrefKeys.themeMode: theme,
            PrefKeys.textScale: 1.6,
          },
        );
        await visitAllScreens(tester, '${language.code}/$theme');
      });
    }
  }

  for (final (name, size) in [
    ('large Android', kLargeAndroid),
    ('iPhone SE', kIphoneSe),
    ('iPhone Pro', kIphonePro),
  ]) {
    testWidgets('all screens on $name', (tester) async {
      await launchApp(tester, size: size, prefs: {PrefKeys.languageCode: 'so'});
      await visitAllScreens(tester, name);
    });
  }

  testWidgets('first-run language screen fits at 320dp · 2.0x · RTL', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await launchApp(tester, size: kSmallAndroid);
    await tester.ensureVisible(find.byKey(const ValueKey('language-ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-ar')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(
        tester.element(find.byKey(const ValueKey('language-confirm'))),
      ),
      TextDirection.rtl,
    );
  });
}
