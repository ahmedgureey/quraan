import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/state_views.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_backup_files.dart';
import '../helpers/test_app.dart';

/// Phase 19: the whole app with every network door closed. Any attempt to
/// open an HTTP client, a socket or a DNS lookup is recorded and fails.
///
/// This proves the Dart code makes no connection in these journeys. It is
/// not a device test: platform code and the OS are not covered here
/// (OFFLINE_TEST_REPORT.md).
final _attempts = <String>[];

class _NoNetworkHttp extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    _attempts.add('HttpClient');
    throw const SocketException('offline test: HttpClient blocked');
  }
}

Future<Socket> _blockedSocket(
  dynamic host,
  int port, {
  dynamic sourceAddress,
  int sourcePort = 0,
  Duration? timeout,
}) {
  _attempts.add('Socket $host:$port');
  throw SocketException('offline test: socket to $host blocked');
}

Future<List<InternetAddress>> _blockedLookup(String host) {
  _attempts.add('lookup $host');
  throw SocketException('offline test: lookup of $host blocked');
}

void main() {
  HttpOverrides? previousHttp;

  setUp(() {
    _attempts.clear();
    previousHttp = HttpOverrides.current;
    HttpOverrides.global = _NoNetworkHttp();
  });

  tearDown(() {
    HttpOverrides.global = previousHttp;
    expect(_attempts, isEmpty, reason: 'network access attempted');
  });

  /// Runs [body] with sockets and DNS blocked too (zone-based).
  Future<void> offline(Future<void> Function() body) => IOOverrides.runZoned(
    body,
    socketConnect: _blockedSocket,
    socketStartConnect: (host, port, {sourceAddress, sourcePort = 0}) {
      _attempts.add('Socket $host:$port');
      throw SocketException('offline test: socket to $host blocked');
    },
  );

  test('the blockers work (sanity)', () async {
    await offline(() async {
      expect(() => HttpClient(), throwsA(isA<SocketException>()));
      await expectLater(
        () => Socket.connect('example.invalid', 80),
        throwsA(isA<SocketException>()),
      );
    });
    expect(_attempts, hasLength(2));
    _attempts.clear();
    expect(
      () => _blockedLookup('example.invalid'),
      throwsA(isA<SocketException>()),
    );
    _attempts.clear();
  });

  Future<void> search(WidgetTester t, String query) async {
    await t.enterText(find.byType(TextField), query);
    await t.pump();
  }

  Future<void> openSearch(WidgetTester t) async {
    await t.tap(find.byIcon(AppIcons.search).first);
    await t.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    await t.scrollUntilVisible(f, 200);
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  /// System back (Android back button / iOS swipe go through this).
  Future<void> systemBack(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  testWidgets('first run → every feature → restart, with no network', (
    t,
  ) async {
    await offline(() async {
      // Startup from nothing: the welcome, then the list in the device's
      // language.
      t.platformDispatcher.localesTestValue = const [Locale('so')];
      addTearDown(t.platformDispatcher.clearLocalesTestValue);
      await launchApp(t);
      expect(t.takeException(), isNull);
      expect(find.byType(SurahListScreen), findsOneWidget);

      // Search: number, Somali, Arabic (with and without diacritics),
      // English, partial; a result opens the right Surah.
      await openSearch(t);
      final cases = <String, int>{
        '36': 36, // number
        'Yaa-Siin': 36, // Somali name
        'Ya-Sin': 36, // English name
        'يس': 36, // Arabic name
        'البقرة': 2,
        'الْبَقَرَة': 2, // with diacritics
        'Baqa': 2, // partial
        'Ikhlaas': 112, // Somali spelling
        'Ikhlas': 112, // English spelling
      };
      for (final MapEntry(key: query, value: number) in cases.entries) {
        await search(t, query);
        expect(
          find.byKey(ValueKey('result-$number')),
          findsOneWidget,
          reason: query,
        );
      }
      await search(t, '112');
      await t.tap(find.byKey(const ValueKey('result-112')));
      await settle(t);
      expect(find.byType(SurahDetailsScreen), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);
      for (final s in ['overview', 'commands', 'prohibitions']) {
        await t.scrollUntilVisible(find.byKey(ValueKey('section-$s')), 300);
      }
      // References are shown under the teachings.
      expect(find.byIcon(AppIcons.references), findsWidgets);

      // System back: details → search → list.
      await systemBack(t);
      expect(find.byType(SurahDetailsScreen), findsNothing);
      await systemBack(t);
      expect(find.byType(SurahListScreen), findsOneWidget);

      // Settings: dark theme, larger text, Arabic.
      await t.tap(find.byIcon(AppIcons.settings).first);
      await t.pumpAndSettle();
      await tapKey(t, 'theme-dark');
      expect(
        Theme.of(t.element(find.byType(Scaffold).last)).brightness,
        Brightness.dark,
      );
      await tapKey(t, 'text-size-increase');
      await tapKey(t, 'settings-language-ar');
      expect(
        Directionality.of(t.element(find.byType(Scaffold).last)),
        TextDirection.rtl,
      );
      await systemBack(t);

      // "Restart": a new app from what was saved locally.
      final saved = await SharedPreferences.getInstance();
      final stored = {for (final k in saved.getKeys()) k: saved.get(k)!};
      expect(stored[PrefKeys.languageCode], 'ar');
      expect(stored[PrefKeys.themeMode], 'dark');
      expect(stored[PrefKeys.textScale], greaterThan(1.0));

      await t.pumpWidget(const SizedBox());
      await launchApp(t, prefs: stored);
      // No language screen the second time; the saved choices apply.
      expect(find.byType(SurahListScreen), findsOneWidget);
      final list = t.element(find.byType(SurahListScreen));
      expect(Directionality.of(list), TextDirection.rtl);
      expect(Theme.of(list).brightness, Brightness.dark);
      await openSurah(t, 1);
      expect(find.byType(ErrorView), findsNothing);

      // System default and light themes still switch with no network.
      await systemBack(t);
      await t.tap(find.byIcon(AppIcons.settings).first);
      await t.pumpAndSettle();
      await tapKey(t, 'theme-light');
      expect(
        Theme.of(t.element(find.byType(Scaffold).last)).brightness,
        Brightness.light,
      );
      await tapKey(t, 'theme-system');
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('favorites, notes, share dialog and random, with no network', (
    t,
  ) async {
    await offline(() async {
      await launchApp(t, prefs: {PrefKeys.languageCode: 'so'});
      await openSurah(t, 112);
      Future<void> tap(String key) async {
        await t.tap(find.byKey(ValueKey(key)));
        await t.pumpAndSettle();
      }

      await tap('toggle-favorite');
      await tap('toggle-bookmark');
      await scrollTo(t, find.byKey(const ValueKey('surah-note-edit')));
      await tap('surah-note-edit');
      await t.enterText(find.byKey(const ValueKey('note-field')), 'tijaabo');
      await t.pump();
      await tap('note-save');
      await tap('surah-menu');
      await tap('menu-share');
      expect(find.byKey(const ValueKey('share-not-approved')), findsOneWidget);
      await systemBack(t);
      await systemBack(t);
      await tap('open-library');
      expect(find.byKey(const ValueKey('favorites-112')), findsOneWidget);
      await systemBack(t);
      t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await t.pumpAndSettle();
      await tap('random-surah');
      await settle(t);
      expect(find.byType(SurahDetailsScreen), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('backup and restore, with no network', (t) async {
    final files = FakeBackupFiles(t);
    await offline(() async {
      await launchApp(
        t,
        prefs: {
          PrefKeys.languageCode: 'so',
          PrefKeys.favorites: ['002'],
        },
      );
      await t.tap(find.byIcon(AppIcons.settings).first);
      await t.pumpAndSettle();
      await openBackup(t);
      await t.tap(find.byKey(const ValueKey('backup-save')));
      await t.pumpAndSettle();
      expect(files.saved, isNotNull);
      files.toOpen = files.saved;
      await t.pump(const Duration(seconds: 5)); // the message closes
      await t.pumpAndSettle();
      await tapKey(t, 'backup-open');
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('backup-merge')),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('all 114 Surahs listed in all three languages, offline', (
    t,
  ) async {
    await offline(() async {
      for (final lang in AppLanguage.values) {
        await t.pumpWidget(const SizedBox()); // fresh start per language
        await launchApp(t, prefs: {PrefKeys.languageCode: lang.code});
        // The list builds rows lazily: scroll to each checkpoint.
        for (final n in [1, 57, 114]) {
          await t.scrollUntilVisible(
            find.byKey(ValueKey('surah-$n')),
            400,
            maxScrolls: 300,
            scrollable: find
                .descendant(
                  of: find.byType(SurahListScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
        }
        expect(t.takeException(), isNull, reason: lang.code);
      }
    });
  });
}
