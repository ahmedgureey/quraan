import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';

import '../helpers/data_journeys.dart';

/// Phase 14: the integration journeys, run in flutter_tester on the real
/// bundled JSON (integration_test/app_test.dart runs them on a device).
void main() {
  for (final language in AppLanguage.values) {
    testWidgets(
      'all 114 Surahs open with their own content in ${language.code}',
      (tester) => openEverySurah(tester, language),
      timeout: const Timeout(Duration(minutes: 5)),
    );
  }

  for (final language in AppLanguage.values) {
    testWidgets(
      'search finds all 114 Surahs by number and name in ${language.code}',
      (tester) => searchEverySurah(tester, language),
    );
  }

  testWidgets(
    'switching language keeps the open Surah and replaces all its text',
    (tester) => switchLanguageOnSurah(tester, 36),
  );
}
