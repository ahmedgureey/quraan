import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/widgets/content_notice.dart';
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
    // Pilot draft (Phase 9) from assets/data/surahs/002.json.
    await scrollTo(tester, find.text('Worshipping Allah alone'));
    expect(find.text('Worshipping Allah alone'), findsOneWidget);
    expect(find.textContaining('PLACEHOLDER'), findsNothing);
  });

  testWidgets(
    'no "draft" notice on the list or on a Surah (owner, 2026-12-23)',
    (tester) async {
      for (final lang in ['so', 'ar', 'en']) {
        await tester.pumpWidget(const SizedBox());
        await launchApp(tester, prefs: {PrefKeys.languageCode: lang});
        expect(find.byType(ContentNotice), findsNothing, reason: lang);
        await openSurah(tester, 103);
        expect(find.byType(ErrorView), findsNothing);
        expect(find.byType(ContentNotice), findsNothing, reason: lang);
      }
    },
  );

  testWidgets('release gating: unverified Surahs are marked and not opened', (
    tester,
  ) async {
    await launchApp(tester, prefs: _en, allowsUnverified: false);
    // No Surah is verified yet, so every visible row is "In preparation".
    expect(find.text('In preparation'), findsWidgets);
    await openSurah(tester, 1);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(
      find.text("This Surah's content is not available yet."),
      findsOneWidget,
    );
    expect(find.textContaining('PLACEHOLDER'), findsNothing);
  });

  testWidgets('pending Surahs open in every build and say "being prepared"', (
    tester,
  ) async {
    // Pending files hold no religious text, so even release gating opens them.
    // No bundled Surah is pending since Batch 10.11, so use a fixture.
    final p = pendingSurah();
    await launchApp(
      tester,
      prefs: _en,
      allowsUnverified: false,
      repository: JsonSurahRepository(
        service: LocalJsonService(
          bundle: FakeBundle({
            'assets/data/metadata.json': enc(metadata()),
            'assets/data/surah_index.json': enc(indexWithStatus([p])),
            'assets/data/surahs/001.json': enc(p),
          }),
        ),
        allowsUnverified: false,
      ),
    );
    await openSurah(tester, 1);
    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('Name 1'), findsWidgets);
    expect(find.textContaining('is being prepared'), findsOneWidget);
    // Each of the three sections says "In preparation", never "no items".
    for (final key in ['overview', 'commands', 'prohibitions']) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('section-$key')),
        200,
      );
    }
    expect(find.text('In preparation'), findsNWidgets(3));
    expect(
      find.text('No teachings of this type were identified for this Surah.'),
      findsNothing,
    );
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
        'This content could not be read. Please update the app. Do not '
        'uninstall it: that would delete your notes and lists.',
      ),
      findsOneWidget,
    );
    // Debug builds add technical details for developers.
    expect(find.textContaining('ContentFormatException'), findsOneWidget);
  });

  testWidgets('unsupported schema version shows an update message', (
    tester,
  ) async {
    await launchWithFiles(tester, filesWith(enc(surah(schemaVersion: 3))));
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

  testWidgets('a missing translation is shown as missing, not replaced', (
    tester,
  ) async {
    final s = surah(status: 'draft');
    ((s['commands']! as List).first as Map)['explanation'] = {
      'so': null,
      'ar': 'PLACEHOLDER ar',
      'en': 'PLACEHOLDER English explanation',
    };
    await launchApp(
      tester,
      prefs: {PrefKeys.languageCode: 'so'},
      repository: JsonSurahRepository(
        service: LocalJsonService(
          bundle: FakeBundle({
            'assets/data/metadata.json': enc(metadata()),
            'assets/data/surah_index.json': enc(index([s])),
            'assets/data/surahs/001.json': enc(s),
          }),
        ),
        allowsUnverified: true,
      ),
    );
    await openSurah(tester, 1);
    await tester.scrollUntilVisible(
      find.text('Weli laguma heli karo luqaddan.'),
      200,
    );
    expect(find.text('Weli laguma heli karo luqaddan.'), findsOneWidget);
    // The English explanation must not be shown in its place.
    expect(find.text('PLACEHOLDER English explanation'), findsNothing);
  });

  testWidgets('a reviewed-empty section says so; it is not "in preparation"', (
    tester,
  ) async {
    final short = reapprove(
      surah(prohibitions: [], emptySections: ['prohibitions']),
    );
    await launchWithFiles(tester, {
      'metadata.json': enc(metadata()),
      'surah_index.json': enc(index([short])),
      'surahs/001.json': enc(short),
    });
    await openSurah(tester, 1);
    await tester.scrollUntilVisible(
      find.text('No teachings of this type were identified for this Surah.'),
      200,
    );
    expect(
      find.text('No teachings of this type were identified for this Surah.'),
      findsOneWidget,
    );
    expect(find.text('In preparation'), findsNothing);
  });

  testWidgets('revision_required content opens without a notice', (
    tester,
  ) async {
    final s = surah(status: 'draft');
    (s['verification']! as Map<String, Object?>)
      ..['status'] = 'revision_required'
      ..['history'] = [
        {
          'date': '2026-12-01',
          'status': 'revision_required',
          'reviewerId': 'R-01',
          'role': 'scholar',
          'contentVersion': 1,
          'corrections': ['PLACEHOLDER correction'],
        },
      ];
    await launchWithFiles(tester, {
      'metadata.json': enc(metadata()),
      'surah_index.json': enc(index([s])),
      'surahs/001.json': enc(s),
    });
    await openSurah(tester, 1);
    expect(find.byKey(const ValueKey('content-status-notice')), findsNothing);
  });

  testWidgets('verified content shows no status notice', (tester) async {
    await launchWithFiles(tester, filesWith(enc(good)));
    await openSurah(tester, 1);
    expect(find.byKey(const ValueKey('content-status-notice')), findsNothing);
    expect(find.text('Reviewed test text title'), findsWidgets);
  });
}
