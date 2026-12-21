// Renders the main screens with the real bundled fonts into PNG files for
// visual review (Phase 17). Not part of `flutter test`: run it on demand.
//
//   flutter test tool/screenshots/capture_screens_test.dart --update-goldens
//
// Output: docs/screenshots/phase17/<language>_<theme>_<screen>.png (393×852 logical
// px, 1.5× pixels). Shadows are off in Flutter tests; the design is flat, so
// this changes nothing visible.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';

import '../../test/helpers/test_app.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Material icon font from the Flutter SDK (the test runner does not load it).
String _materialIconsPath() {
  final candidates = [
    Platform.environment['FLUTTER_ROOT'],
    // Same SDK as the `dart` running this test: <sdk>/bin/cache/dart-sdk/bin.
    File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path,
  ];
  for (final root in candidates.whereType<String>()) {
    final f = File(
      '$root/bin/cache/artifacts/material_fonts/'
      'materialicons-regular.otf',
    );
    if (f.existsSync()) return f.path;
  }
  throw StateError('MaterialIcons font not found; set FLUTTER_ROOT.');
}

void main() {
  setUpAll(() async {
    const fonts = 'assets/fonts';
    await _loadFont('Inter', [
      '$fonts/Inter-Regular.ttf',
      '$fonts/Inter-Medium.ttf',
      '$fonts/Inter-SemiBold.ttf',
    ]);
    await _loadFont('NotoSansArabic', [
      '$fonts/NotoSansArabic-Regular.ttf',
      '$fonts/NotoSansArabic-Medium.ttf',
      '$fonts/NotoSansArabic-SemiBold.ttf',
    ]);
    await _loadFont('NotoNaskhArabic', [
      '$fonts/NotoNaskhArabic-Regular.ttf',
      '$fonts/NotoNaskhArabic-SemiBold.ttf',
    ]);
    await _loadFont('MaterialIcons', [_materialIconsPath()]);
  });

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/phase17/$name.png'),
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

  Future<void> scrollDown(WidgetTester tester, double by) async {
    await tester.drag(find.byType(Scrollable).first, Offset(0, -by));
    await tester.pumpAndSettle();
  }

  // Full set in Somali (the primary language); list, details and search in
  // Arabic and English.
  for (final lang in AppLanguage.values) {
    final full = lang == AppLanguage.so;
    for (final theme in ['light', 'dark']) {
      final p = '${lang.code}_$theme';

      testWidgets('$p list', (t) async {
        await launch(t, lang.code, theme);
        await shot(t, '${p}_1_list');
      });

      testWidgets('$p details', (t) async {
        await launch(t, lang.code, theme);
        await openSurah(t, 2);
        await shot(t, '${p}_2_details_top');
        await scrollDown(t, 900);
        await shot(t, '${p}_3_details_teachings');
      });

      testWidgets('$p search', (t) async {
        await launch(t, lang.code, theme);
        await t.tap(find.byIcon(AppIcons.search).first);
        await t.pumpAndSettle();
        await shot(t, '${p}_4_search_empty');
        await t.enterText(find.byType(TextField), 'al');
        await shot(t, '${p}_4_search_results');
      });

      if (!full) continue;

      testWidgets('$p settings', (t) async {
        await launch(t, lang.code, theme);
        await t.tap(find.byIcon(AppIcons.settings).first);
        await t.pumpAndSettle();
        await shot(t, '${p}_5_settings');
      });

      testWidgets('$p about', (t) async {
        await launch(t, lang.code, theme);
        await t.tap(find.byIcon(AppIcons.settings).first);
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.byKey(const ValueKey('settings-about')),
          200,
        );
        await t.ensureVisible(find.byKey(const ValueKey('settings-about')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('settings-about')));
        await settle(t);
        await shot(t, '${p}_6_about');
      });

      testWidgets('$theme language (first run, device English)', (t) async {
        await launch(t, '', theme);
        await shot(t, '${theme}_0_language_first_run');
      });
    }
  }
}
