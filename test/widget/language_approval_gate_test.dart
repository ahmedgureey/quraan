import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';

import '../data/fake_bundle.dart';
import '../data/fixtures.dart';
import '../helpers/test_app.dart';

/// Phase 14 approval gate: a verified Surah is shown in a production build
/// only in the languages whose translation is `approved`. Placeholder
/// fixtures only; reviewer IDs are fictional.
void main() {
  // Verified Surah 1 whose English translation is not approved yet.
  Map<String, Object?> partlyApproved() {
    final s = surah();
    final v = s['verification']! as Map<String, Object?>;
    final t = v['translations']! as Map<String, Object?>;
    (t['en']! as Map<String, Object?>)['status'] = 'translated';
    return s;
  }

  JsonSurahRepository repo(Map<String, Object?> s, {required bool dev}) =>
      JsonSurahRepository(
        service: LocalJsonService(
          bundle: FakeBundle({
            'assets/data/metadata.json': enc(metadata()),
            'assets/data/surah_index.json': enc(indexWithStatus([s])),
            'assets/data/surahs/001.json': enc(s),
          }),
        ),
        allowsUnverified: dev,
      );

  test('languageApproved follows each translation record', () async {
    final production = repo(partlyApproved(), dev: false);
    final Surah s = await production.surah(1);
    expect(production.languageApproved(s, AppLanguage.ar), isTrue);
    expect(production.languageApproved(s, AppLanguage.so), isTrue);
    expect(production.languageApproved(s, AppLanguage.en), isFalse);
    final dev = repo(partlyApproved(), dev: true);
    expect(dev.languageApproved(await dev.surah(1), AppLanguage.en), isTrue);
  });

  Future<void> open(
    WidgetTester tester,
    String lang, {
    bool dev = false,
  }) async {
    await launchApp(
      tester,
      prefs: {PrefKeys.languageCode: lang},
      // Tall enough that the whole (short) test Surah is built at once:
      // Details builds its blocks lazily.
      size: const Size(393, 3000),
      allowsUnverified: dev,
      repository: repo(partlyApproved(), dev: dev),
    );
    await openSurah(tester, 1);
    expect(find.byType(ErrorView), findsNothing);
  }

  testWidgets('an unapproved language is shown as unavailable, not replaced', (
    tester,
  ) async {
    await open(tester, 'en');
    // Names are metadata and stay visible; teaching text does not.
    expect(find.text('Name 1'), findsWidgets);
    expect(find.text('Reviewed test text'), findsNothing);
    expect(find.text('Reviewed test text title'), findsNothing);
    expect(find.text('Reviewed test text so'), findsNothing);
    expect(
      find.text('Not yet available in this language.', skipOffstage: false),
      findsNWidgets(3),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('an approved language of the same Surah is shown', (
    tester,
  ) async {
    await open(tester, 'so');
    expect(find.text('Reviewed test text so'), findsNWidgets(3));
    expect(find.text('Weli laguma heli karo luqaddan.'), findsNothing);
  });

  testWidgets('development builds still show every language', (tester) async {
    await open(tester, 'en', dev: true);
    expect(find.text('Reviewed test text'), findsNWidgets(3));
  });
}
