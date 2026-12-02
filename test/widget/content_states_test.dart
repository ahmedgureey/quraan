import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';

import '../data/fake_bundle.dart';
import '../data/fixtures.dart';
import '../helpers/test_app.dart';

const _en = {PrefKeys.languageCode: 'en'};

void main() {
  testWidgets('screens show data loaded from the bundled JSON files', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('الفاتحة'), findsOneWidget);
    await openSurah(tester, 2);
    expect(find.text('Sample command 1 (placeholder)'), findsOneWidget);
    expect(find.textContaining('SAMPLE CONTENT'), findsOneWidget);
  });

  testWidgets('draft content shows the "not yet reviewed" notice', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en);
    await openSurah(tester, 103);
    expect(find.textContaining('NOT YET REVIEWED'), findsOneWidget);
  });

  testWidgets('a missing translation is shown as missing, not replaced', (
    tester,
  ) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'so'});
    await openSurah(tester, 112);
    await tester.scrollUntilVisible(
      find.text('Weli laguma heli karo luqaddan.'),
      200,
    );
    expect(find.text('Weli laguma heli karo luqaddan.'), findsOneWidget);
    // The English explanation must not be shown in its place.
    expect(find.textContaining('PLACEHOLDER sample text'), findsNothing);
  });

  testWidgets('release gating: unverified Surahs are marked and not opened', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en, allowsUnverified: false);
    expect(find.text('In preparation'), findsNWidgets(4));
    await openSurah(tester, 1);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(
      find.text("This Surah's content is not available yet."),
      findsOneWidget,
    );
    expect(find.textContaining('PLACEHOLDER'), findsNothing);
  });

  Future<void> launchWithFiles(
    WidgetTester tester,
    Map<String, String> files,
  ) => launchApp(
    tester,
    prefs: _en,
    repository: JsonSurahRepository(
      service: LocalJsonService(
        bundle: FakeBundle({
          for (final e in files.entries) 'assets/data/${e.key}': e.value,
        }),
      ),
      allowsUnverified: true,
    ),
  );

  final good = surah();
  Map<String, String> filesWith(String surahJson) => {
    'metadata.json': enc(metadata()),
    'surah_index.json': enc(index([good])),
    'surahs/001.json': surahJson,
  };

  testWidgets('invalid content file shows a friendly error (no crash)', (
    tester,
  ) async {
    await launchWithFiles(tester, filesWith('{not json'));
    await openSurah(tester, 1);
    expect(find.byType(SurahDetailsScreen), findsOneWidget);
    expect(
      find.text(
        'This content could not be read. Please update or reinstall the app.',
      ),
      findsOneWidget,
    );
    // Debug builds add technical details for developers.
    expect(find.textContaining('ContentFormatException'), findsOneWidget);
  });

  testWidgets('unsupported schema version shows an update message', (
    tester,
  ) async {
    await launchWithFiles(tester, filesWith(enc(surah(schemaVersion: 2))));
    await openSurah(tester, 1);
    expect(
      find.text('This content needs a newer version of the app.'),
      findsOneWidget,
    );
  });

  testWidgets('missing Surah file shows "not available" with Retry', (
    tester,
  ) async {
    await launchWithFiles(tester, {
      'metadata.json': enc(metadata()),
      'surah_index.json': enc(index([good])),
    });
    await openSurah(tester, 1);
    expect(
      find.text("This Surah's content is not available yet."),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('missing index shows the start-up error with Retry', (
    tester,
  ) async {
    setScreenSize(tester, kIphonePro);
    await tester.pumpWidget(
      await buildTestApp(
        prefs: _en,
        repository: JsonSurahRepository(
          service: LocalJsonService(bundle: FakeBundle({})),
          allowsUnverified: true,
        ),
      ),
    );
    await settle(tester);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verified content shows no status notice', (tester) async {
    await launchWithFiles(tester, filesWith(enc(good)));
    await openSurah(tester, 1);
    expect(find.byKey(const ValueKey('content-status-notice')), findsNothing);
    expect(find.text('Reviewed test text title'), findsWidgets);
  });
}
