import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/main.dart' as app;
import 'package:integration_test/integration_test.dart';

import '../test/helpers/data_journeys.dart';

/// Runs the real app with the real bundled JSON on a device or emulator
/// (no network). Run: `flutter test integration_test -d <device>`.
/// The same journeys run in flutter_tester via
/// test/widget/data_journeys_test.dart.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches and reaches a first screen', (tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final onLanguage = find.byKey(const ValueKey('language-confirm'));
    final onHome = find.byKey(const ValueKey('surah-1'));
    expect(
      onLanguage.evaluate().isNotEmpty || onHome.evaluate().isNotEmpty,
      isTrue,
    );
  });

  for (final language in AppLanguage.values) {
    testWidgets(
      'every Surah opens its own file in ${language.code}',
      (tester) => openEverySurah(tester, language),
    );
  }

  for (final language in AppLanguage.values) {
    testWidgets(
      'search finds every Surah and opens it in ${language.code}',
      (tester) => searchEverySurah(tester, language),
    );
  }

  testWidgets(
    'changing language on a Surah keeps it and switches its text',
    (tester) => switchLanguageOnSurah(tester, 36),
  );
}
