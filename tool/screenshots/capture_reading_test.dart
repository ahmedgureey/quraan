// Renders the Phase 25 reading experience with the real fonts, for review.
//
//   flutter test tool/screenshots/capture_reading_test.dart --update-goldens
//
// Output: docs/screenshots/phase25/. The font sheet uses neutral sample
// words with vowel marks, not a verse.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_theme.dart';

import '../../test/helpers/component_harness.dart';
import '../../test/helpers/test_app.dart';
import 'real_fonts.dart';

const _sample =
    'هٰذَا نَصٌّ تَجْرِيبِيٌّ لِاخْتِبَارِ الخَطِّ وَالتَّشْكِيلِ: مُدَرِّسٌ، '
    'كِتَابٌ، لُؤْلُؤٌ، شَيْءٌ، مَسْؤُولِيَّةٌ؛ هَلْ تَظْهَرُ الحَرَكَاتُ '
    'وَاضِحَةً؟ لا، لأ، لإ، لآ «٠١٢٣٤٥٦٧٨٩» 0123456789.';

void main() {
  setUpAll(loadRealFonts);

  Future<void> shot(WidgetTester t, String name) async {
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/phase25/$name.png'),
    );
  }

  for (final brightness in Brightness.values) {
    for (final height in [0.9, 1.0]) {
      testWidgets('fonts ${brightness.name} $height', (t) async {
        await pumpComponent(
          t,
          Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final f in ArabicFont.values) ...[
                    Text(f.displayName, style: context.typography.label),
                    Text(
                      _sample,
                      style: context.typography.forReading(f, height).body,
                    ),
                    Text(
                      _sample.substring(0, 60),
                      style: context.typography
                          .forReading(f, height)
                          .teachingTitle,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          language: AppLanguage.ar,
          brightness: brightness,
          width: 480,
          height: 1150,
        );
        await shot(t, 'fonts_${brightness.name}_${(height * 100).round()}');
      });
    }
  }

  for (final (name, lang, theme, size, more) in [
    ('so_light_phone', 'so', 'light', kIphonePro, <String, Object>{}),
    (
      'ar_dark_phone',
      'ar',
      'dark',
      kIphonePro,
      <String, Object>{PrefKeys.arabicFont: 'amiri', PrefKeys.lineHeight: 1.15},
    ),
    (
      'ar_light_small',
      'ar',
      'light',
      kSmallAndroid,
      <String, Object>{PrefKeys.arabicFont: 'scheherazade'},
    ),
    (
      'en_light_tablet',
      'en',
      'light',
      const Size(1024, 768),
      <String, Object>{},
    ),
  ]) {
    testWidgets(name, (t) async {
      Future<void> tap(String key) async {
        await t.tap(find.byKey(ValueKey(key)));
        await t.pumpAndSettle();
      }

      t.view.devicePixelRatio = 1.5;
      t.view.physicalSize = size * 1.5;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        await buildTestApp(
          prefs: {
            PrefKeys.languageCode: lang,
            PrefKeys.themeMode: theme,
            ...more,
          },
        ),
      );
      await settle(t);
      await openSurah(t, 112);
      await tap('surah-menu');
      await shot(t, '${name}_1_menu');
      await tap('menu-reading-options');
      await shot(t, '${name}_2_options');
      await t.drag(
        find.byKey(const ValueKey('reading-options')),
        const Offset(0, -420),
      );
      await shot(t, '${name}_3_options_fonts');
      await t.drag(
        find.byKey(const ValueKey('reading-options')),
        const Offset(0, -900),
      );
      await shot(t, '${name}_4_options_end');
      await tap('close-reading-options');
      await tap('surah-menu');
      await tap('menu-focus-mode');
      await shot(t, '${name}_5_focus');
      final page = find.byType(Scrollable).first;
      await t.drag(page, const Offset(0, -400));
      await t.pumpAndSettle();
      await t.drag(page, const Offset(0, -400));
      await shot(t, '${name}_6_focus_reading');
      await t.drag(page, const Offset(0, 70));
      await shot(t, '${name}_7_focus_controls');
    });
  }
}
