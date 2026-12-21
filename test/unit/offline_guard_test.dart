import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/utils/text_normalizer.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';

import '../data/fixtures.dart';

/// Static guards for the offline / no-database rules (CLAUDE.md §1).
void main() {
  final dartFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  test('app code contains no network client or socket APIs', () {
    final banned = RegExp(
      r'HttpClient|WebSocket|Socket\.connect|package:http/|package:dio|'
      r'Uri\.https|NetworkImage|Image\.network',
    );
    for (final f in dartFiles) {
      expect(
        banned.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: '${f.path} uses a network API',
      );
    }
  });

  test('app code imports no I/O or web-request library', () {
    // dart:io holds HttpClient, Socket and DNS lookup; dart:html,
    // package:web and dart:js_interop could fetch on the web. The app
    // needs none of them: assets come from rootBundle and settings from
    // shared_preferences (Phase 19 audit).
    final banned = RegExp(
      r"import '(dart:io|dart:html|dart:js_interop|package:web/)",
    );
    for (final f in dartFiles) {
      expect(
        banned.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: '${f.path} imports an I/O or web library',
      );
    }
  });

  test('app code never uses the development research tools', () {
    // tool/research/ downloads Tafsir texts during research (Phase 10);
    // it must never become part of the app.
    for (final f in dartFiles) {
      expect(
        f.readAsStringSync().contains('tool/research'),
        isFalse,
        reason: '${f.path} references tool/research',
      );
    }
  });

  test('no database, backend or tracking packages are declared', () {
    // Ignore comment lines; only declarations matter.
    final pubspec = File('pubspec.yaml')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('#'))
        .join(' ');
    for (final pkg in [
      'sqflite',
      'drift',
      'hive',
      'isar',
      'objectbox',
      'firebase',
      'supabase',
      'http:',
      'dio:',
      'google_fonts',
      'analytics',
    ]) {
      expect(pubspec.contains(pkg), isFalse, reason: '$pkg must not be used');
    }
  });

  test('content is bundled as local JSON assets', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/data/'));
    expect(pubspec, contains('- assets/data/surahs/'));
  });

  test('release Android builds do not request network access', () {
    // Debug/profile manifests keep INTERNET for hot reload only (Flutter
    // template); the main manifest is what store builds use.
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest.contains('android.permission.INTERNET'), isFalse);
  });

  test('only debug and profile Android builds may use the network', () {
    // Flutter's tooling (hot reload, DevTools) needs INTERNET in debug and
    // profile. Any other manifest, or cleartext / network-security config,
    // would be a release-visible change.
    final manifests = Directory('android/app/src')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('AndroidManifest.xml'));
    for (final f in manifests) {
      final xml = f.readAsStringSync();
      final variant = f.parent.uri.pathSegments.reversed.elementAt(1);
      if (xml.contains('android.permission.INTERNET')) {
        expect(['debug', 'profile'], contains(variant), reason: f.path);
      }
      expect(xml.contains('ACCESS_NETWORK_STATE'), isFalse, reason: f.path);
      expect(xml.contains('usesCleartextTraffic'), isFalse, reason: f.path);
      expect(xml.contains('networkSecurityConfig'), isFalse, reason: f.path);
    }
  });

  test('iOS has no network exceptions, entitlements or background modes', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    for (final key in [
      'NSAppTransportSecurity',
      'NSAllowsArbitraryLoads',
      'NSLocalNetworkUsageDescription',
      'NSBonjourServices',
      'UIBackgroundModes',
    ]) {
      expect(plist.contains(key), isFalse, reason: key);
    }
    final entitlements = Directory('ios')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.entitlements'));
    expect(entitlements, isEmpty);
  });

  test('every bundled Surah file is listed in the index (no orphans)', () {
    final files = Directory('assets/data/surahs')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    final index = File('assets/data/surah_index.json').readAsStringSync();
    expect(files.length, 114);
    for (final f in files) {
      expect(index, contains('"surahs/$f"'), reason: f);
    }
  });

  test('kAppVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $kAppVersion+$kAppBuildNumber'));
  });

  group('search', () {
    final list = [
      for (final s in [surah(), surah(number: 2, ayahCount: 286)])
        SurahSummary.fromJson(indexEntry(s), 'x'),
    ];

    test('normaliser folds Arabic variants, digits, case, punctuation', () {
      expect(normalizeForSearch('Al-Faatixah'), 'alfaatixah');
      expect(normalizeForSearch('الفَاتِحَة'), normalizeForSearch('الفاتحه'));
      expect(normalizeForSearch('الإخلاص'), normalizeForSearch('الاخلاص'));
      expect(normalizeForSearch('١١٢'), '112');
    });

    test('finds by number and by any language name', () {
      List<int> numbers(String q) => [
        for (final s in searchSurahs(list, q)) s.number,
      ];
      expect(numbers('2'), [2]);
      expect(numbers('name 1'), [1]);
      expect(numbers('اسم 2'), [2]);
      expect(numbers('   '), isEmpty);
      expect(numbers('zzz'), isEmpty);
    });
  });
}
