import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/app/app.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/build_error_notice.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/repositories/user_data_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/data/services/preferences_opener.dart';
import 'package:hanuunkaquraanka/features/library/user_data_controller.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';

import '../data/fake_bundle.dart';
import '../helpers/component_harness.dart';
import '../helpers/test_app.dart';

/// Phase 27: one damaged file, or a device whose storage does not open, never
/// takes the rest of the app with it, and is never hidden.
void main() {
  Finder key(String k) => find.byKey(ValueKey(k));
  const en = {PrefKeys.languageCode: 'en'};

  final real = {
    for (final f in Directory(
      'assets/data',
    ).listSync(recursive: true).whereType<File>())
      f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
  };

  SurahRepository repository(
    Map<String, String> damage, {
    bool allowsUnverified = true,
  }) => JsonSurahRepository(
    service: LocalJsonService(
      bundle: FakeBundle({
        ...real,
        for (final e in damage.entries) 'assets/data/${e.key}': e.value,
      }),
    ),
    allowsUnverified: allowsUnverified,
  );

  String index(void Function(List<Object?> surahs) change) {
    final json = jsonDecode(
      real['assets/data/surah_index.json']!,
    ) as Map<String, Object?>;
    change(json['surahs']! as List<Object?>);
    return jsonEncode(json);
  }

  testWidgets('a damaged Surah file: an error there, everything else works', (
    t,
  ) async {
    await launchApp(
      t,
      prefs: en,
      repository: repository({'surahs/002.json': '{"schemaVersion": 2,'}),
    );
    expect(key('index-incomplete'), findsNothing);
    await openSurah(t, 2);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.textContaining('save a backup'), findsOneWidget);
    await tapBack(t);
    await t.pumpAndSettle();
    await openSurah(t, 3);
    expect(find.byType(ErrorView), findsNothing);
    await tapBack(t);
    await t.pumpAndSettle();
    // Text search covers the other 113 and says that one is missing.
    await t.tap(find.byIcon(AppIcons.search).first);
    await settle(t);
    await t.enterText(find.byType(TextField), 'patience');
    await t.pumpAndSettle();
    expect(find.textContaining('The text of 1 Surah'), findsOneWidget);
    expect(
      find.textContaining(RegExp('patience', caseSensitive: false)),
      findsWidgets,
    );
    // No match at all must not read as "there is nothing".
    await t.enterText(find.byType(TextField), 'qqqqqq');
    await t.pumpAndSettle();
    expect(find.textContaining('The text of 1 Surah'), findsOneWidget);
  });

  testWidgets('damaged index entries: the others stay, and it says so', (
    t,
  ) async {
    await launchApp(
      t,
      prefs: {...en, PrefKeys.lastReadSurah: 2},
      repository: repository({
        'surah_index.json': index((s) {
          s[1] = {'id': '002'};
          s[2] = null;
        }),
      }),
    );
    expect(key('index-incomplete'), findsOneWidget);
    expect(find.textContaining('2 Surahs could not be read'), findsOneWidget);
    expect(key('surah-1'), findsOneWidget);
    expect(key('surah-2'), findsNothing);
    await openSurah(t, 4);
    expect(find.byType(ErrorView), findsNothing);
  });

  testWidgets('an unreadable index: a message with Retry, no crash', (t) async {
    await launchApp(
      t,
      prefs: en,
      repository: repository({'surah_index.json': '{'}),
    );
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('Reinstalling it deletes'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('damaged metadata.json or education file: the Surah opens, with '
      'a notice', (t) async {
    for (final damaged in ['metadata.json', 'education/001.json']) {
      await t.pumpWidget(const SizedBox());
      await launchApp(t, prefs: en, repository: repository({damaged: '{'}));
      await openSurah(t, 1);
      expect(find.byType(ErrorView), findsNothing, reason: damaged);
      expect(key('content-incomplete-notice'), findsOneWidget, reason: damaged);
      await scrollTo(t, key('001-c01'));
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('damage never opens the approval gate', (t) async {
    await launchApp(
      t,
      prefs: en,
      allowsUnverified: false,
      repository: repository({
        'metadata.json': '{',
        'surah_index.json': index((s) => s[5] = null),
      }, allowsUnverified: false),
    );
    await openSurah(t, 1);
    expect(find.byType(ErrorView), findsOneWidget);
  });

  testWidgets('storage that does not open: the app starts, reads, and says '
      'that nothing is kept', (t) async {
    setScreenSize(t, kIphonePro);
    const prefs = UnavailablePreferences();
    await t.pumpWidget(
      HanuunkaApp(
        settingsController: SettingsController(SettingsRepository(prefs)),
        userData: UserDataController(UserDataRepository(prefs)),
        surahRepository: repository({}),
        storageAvailable: false,
      ),
    );
    await settle(t);
    await t.ensureVisible(key('language-en'));
    await t.tap(key('language-en'));
    await t.pumpAndSettle();
    await t.ensureVisible(key('language-confirm'));
    await t.tap(key('language-confirm'));
    await settle(t);
    expect(key('storage-unavailable'), findsOneWidget);
    expect(find.textContaining('has not been deleted'), findsOneWidget);
    await openSurah(t, 1);
    expect(find.byType(ErrorView), findsNothing);
    await t.tap(key('toggle-favorite'));
    await t.pumpAndSettle();
    expect(
      find.text('This could not be saved on your device.'),
      findsOneWidget,
    );
    await tapBack(t);
    await t.pumpAndSettle();
    await t.tap(find.byIcon(AppIcons.settings).first);
    await t.pumpAndSettle();
    expect(find.textContaining('has not been deleted'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  group('a part of a screen that cannot be built', () {
    testWidgets('fits everywhere', (t) async {
      await expectNoOverflowEverywhere(t, () => const BuildErrorNotice());
    });

    testWidgets('works with nothing above it', (t) async {
      await t.pumpWidget(const BuildErrorNotice());
      expect(find.textContaining('Qaybtan'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('replaces only that part, and the error is still reported', (
      t,
    ) async {
      final before = ErrorWidget.builder;
      ErrorWidget.builder = (_) => const BuildErrorNotice();
      await t.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              const Text('intact'),
              Builder(builder: (_) => throw StateError('damaged')),
            ],
          ),
        ),
      );
      ErrorWidget.builder = before;
      expect(t.takeException(), isStateError);
      expect(find.text('intact'), findsOneWidget);
      expect(find.byType(BuildErrorNotice), findsOneWidget);
    });
  });
}
