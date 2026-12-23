// Renders the main screens with the real bundled fonts into PNG files for
// visual review (Phase 26). Not part of `flutter test`: run it on demand.
//
//   flutter test tool/screenshots/capture_education_test.dart --update-goldens
//
// Output: docs/screenshots/phase26/<language>_<theme>_<part>.png (393×852 logical
// px, 1.5× pixels). Shadows are off in Flutter tests; the design is flat, so
// this changes nothing visible.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';

import '../../test/helpers/test_app.dart';
import 'real_fonts.dart';

void main() {
  setUpAll(loadRealFonts);

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/phase26/$name.png'),
    );
  }

  Future<void> launch(WidgetTester tester, String lang, String theme) async {
    tester.view.devicePixelRatio = 1.5;
    tester.view.physicalSize = const Size(393 * 1.5, 852 * 1.5);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        prefs: {
          if (lang.isNotEmpty) PrefKeys.languageCode: lang,
          PrefKeys.themeMode: theme,
        },
      ),
    );
    await settle(tester);
  }

  for (final (lang, theme, surah) in [
    ('so', 'light', 111),
    ('ar', 'light', 111),
    ('en', 'dark', 111),
    ('ar', 'dark', 114),
  ]) {
    testWidgets('$lang $theme $surah', (t) async {
      await launch(t, lang, theme);
      await openSurah(t, surah);
      for (final (i, key) in [
        'section-introduction',
        'section-themes',
        'section-lessons',
        'section-revelation-context',
      ].indexed) {
        final target = find.byKey(ValueKey(key));
        await scrollTo(t, target);
        await Scrollable.ensureVisible(t.element(target), alignment: 0.02);
        await shot(t, '${lang}_${theme}_${surah}_${i + 1}');
      }
    });
  }
}
