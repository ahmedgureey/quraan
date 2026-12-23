// Phase 18: screens at small, landscape and large sizes with the real fonts,
// for visual review of responsive layout. Run on demand:
//
//   flutter test tool/screenshots/capture_responsive_test.dart --update-goldens
//
// Output: docs/screenshots/phase18/<size>_<language>_<screen>.png
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/features/splash/splash_screen.dart';

import '../../test/helpers/test_app.dart';
import 'real_fonts.dart';

/// (name, logical size, OS text scale)
const _configs = [
  ('small-320x640-text2x', Size(320, 640), 2.0),
  ('landscape-852x393', Size(852, 393), 1.0),
  ('tablet-800x1280', Size(800, 1280), 1.0),
];

void main() {
  setUpAll(loadRealFonts);

  for (final (name, size, textScale) in _configs) {
    for (final lang in ['so', 'ar']) {
      final p = '${name}_$lang';

      Future<void> launch(WidgetTester t, {bool firstRun = false}) async {
        t.view.devicePixelRatio = 1.5;
        t.view.physicalSize = size * 1.5;
        t.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(
          await buildTestApp(
            prefs: firstRun ? const {} : {PrefKeys.languageCode: lang},
          ),
        );
        await settle(t);
      }

      Future<void> shot(WidgetTester t, String screen) async {
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '$p $screen');
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../../docs/screenshots/phase18/${p}_$screen.png'),
        );
      }

      testWidgets('$p screens', (t) async {
        await launch(t);
        await shot(t, '1_list');
        await openSurah(t, 2);
        await t.drag(find.byType(Scrollable).first, const Offset(0, -700));
        await shot(t, '2_details');
        await tapBack(t);
        await t.pumpAndSettle();
        await t.tap(find.byIcon(AppIcons.search).first);
        await t.pumpAndSettle();
        await t.enterText(
          find.byType(TextField),
          lang == 'ar' ? 'النّاس' : 'al',
        );
        await shot(t, '3_search');
        await tapBack(t);
        await t.pumpAndSettle();
        await t.tap(find.byIcon(AppIcons.settings).first);
        await shot(t, '4_settings');
        final reset = find.byKey(const ValueKey('settings-reset'));
        await t.scrollUntilVisible(reset, 200);
        await t.ensureVisible(reset);
        await t.pumpAndSettle();
        await t.tap(reset);
        await shot(t, '5_reset_dialog');
      });

      if (lang == 'so') {
        testWidgets('$name first-run welcome', (t) async {
          await launch(t, firstRun: true);
          await shot(t, '0_welcome');
          await t.pump(SplashScreen.firstRunTime);
          await settle(t);
        });
      }
    }
  }
}
