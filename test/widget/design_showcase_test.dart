import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/constants/build_flags.dart';
import 'package:hanuunkaquraanka/features/dev_showcase/design_showcase_screen.dart';

import '../helpers/component_harness.dart';
import '../helpers/test_app.dart';

void main() {
  test('showcase is enabled only outside release builds', () {
    // Tests run in debug mode; release builds compile this to false.
    expect(kDesignShowcaseEnabled, isTrue);
  });

  testWidgets('showcase renders every toggle combination without errors', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const DesignShowcaseScreen(),
      scrollable: false,
      height: 2400,
    );
    for (final theme in ['light', 'dark']) {
      for (final lang in AppLanguage.values) {
        for (final scale in ['1.0', '2.0']) {
          await tester.tap(find.byKey(ValueKey('showcase-$theme')));
          await tester.tap(find.byKey(ValueKey('showcase-${lang.code}')));
          await tester.tap(find.byKey(ValueKey('showcase-scale-$scale')));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'showcase failed in $theme/${lang.code}/${scale}x',
          );
        }
      }
    }
    // RTL is applied to the previewed content when Arabic is selected.
    await tester.tap(find.byKey(const ValueKey('showcase-ar')));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(ListView).first)),
      TextDirection.rtl,
    );
  });

  testWidgets('showcase is reachable from Settings in debug builds', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(prefs: {PrefKeys.languageCode: 'en'}),
    );
    await settle(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-design-showcase')),
      200,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-design-showcase')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-design-showcase')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settings-design-showcase')),
      findsNothing,
      reason: 'the showcase covers Settings',
    );
    expect(find.text('Design system (DEV ONLY)'), findsOneWidget);
  });
}
