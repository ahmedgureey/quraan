import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Phase 21 static security and privacy guards (SECURITY_REPORT.md).
/// Network and offline guards live in offline_guard_test.dart.
void main() {
  final libFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));
  String read(String path) => File(path).readAsStringSync();

  group('Android', () {
    final manifest = read('android/app/src/main/AndroidManifest.xml');

    test('release asks only for what the daily reminder needs', () {
      final permissions = RegExp(r'<uses-permission[^>]*name="([^"]+)"')
          .allMatches(manifest)
          .map((m) => m.group(1));
      expect(permissions, [
        'android.permission.POST_NOTIFICATIONS',
        'android.permission.RECEIVE_BOOT_COMPLETED',
      ]);
    });

    test('nothing keeps the screen on', () {
      final activity = read(
        'android/app/src/main/kotlin/com/example/hanuunkaquraanka/'
        'MainActivity.kt',
      );
      expect(activity.contains('KEEP_SCREEN_ON'), isFalse);
      expect(activity.contains('WakeLock'), isFalse);
    });

    test('only the launcher activity is exported', () {
      final exported = RegExp(r'android:exported="true"')
          .allMatches(manifest)
          .length;
      expect(exported, 1);
      expect(manifest.contains('<service'), isFalse);
      // The daily reminder: reachable by the system and this app only.
      expect('<receiver'.allMatches(manifest), hasLength(1));
      expect(
        manifest,
        contains(RegExp(r'"\.ReminderReceiver"\s+android:exported="false"')),
      );
      expect(manifest.contains('<provider'), isFalse);
      // No deep links: the only intent filter is MAIN/LAUNCHER.
      expect(manifest.contains('android.intent.action.VIEW'), isFalse);
      expect(manifest.contains('android:scheme'), isFalse);
    });

    test('contact opens WhatsApp or email only, never a web page', () {
      for (final path in [
        'android/app/src/main/kotlin/com/example/hanuunkaquraanka/'
            'MainActivity.kt',
        'ios/Runner/AppDelegate.swift',
      ]) {
        final code = read(path);
        expect(code, contains('whatsapp://send'), reason: path);
        expect(code.contains('http'), isFalse, reason: path);
      }
    });

    test('the backup file is chosen in the system file screen', () {
      final activity = read(
        'android/app/src/main/kotlin/com/example/hanuunkaquraanka/'
        'MainActivity.kt',
      );
      expect(activity, contains('ACTION_CREATE_DOCUMENT'));
      expect(activity, contains('ACTION_OPEN_DOCUMENT'));
      expect(activity, contains('EXTRA_LOCAL_ONLY, true'));
      // No shared-storage paths.
      expect(activity.contains('Environment'), isFalse);
    });

    test('backup and device transfer are off', () {
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('@xml/data_extraction_rules'));
      final rules = read(
        'android/app/src/main/res/xml/data_extraction_rules.xml',
      );
      for (final section in ['cloud-backup', 'device-transfer']) {
        expect(
          rules,
          contains(RegExp('<$section>[\\s\\S]*sharedpref[\\s\\S]*</$section>')),
          reason: section,
        );
      }
    });

    test('release is never debuggable', () {
      for (final f
          in Directory('android')
              .listSync(recursive: true)
              .whereType<File>()
              .where(
                (f) =>
                    f.path.endsWith('.xml') || f.path.contains('build.gradle'),
              )) {
        if (f.path.contains(
          '${Platform.pathSeparator}build${Platform.pathSeparator}',
        )) {
          continue;
        }
        expect(
          f.readAsStringSync().contains(RegExp(r'debuggable\s*[=:"]\s*"?true')),
          isFalse,
          reason: f.path,
        );
      }
    });
  });

  group('iOS', () {
    final plist = read('ios/Runner/Info.plist');

    test('no privacy permission, URL scheme or query scheme', () {
      // Any NS…UsageDescription would mean a camera, location, photos,
      // contacts, microphone, Bluetooth or tracking prompt.
      expect(plist.contains('UsageDescription'), isFalse);
      expect(plist.contains('CFBundleURLTypes'), isFalse);
      expect(plist.contains('LSApplicationQueriesSchemes'), isFalse);
      expect(plist.contains('NSUserTrackingUsageDescription'), isFalse);
    });
  });

  group('secrets', () {
    test('no keys, tokens or signing material in tracked files', () {
      final tracked = (Process.runSync('git', ['ls-files']).stdout as String)
          .split('\n')
          .where((p) => p.isNotEmpty);
      final signing = RegExp(
        r'\.(jks|keystore|p12|pem|mobileprovision)$|key\.properties$|'
        r'google-services\.json$|GoogleService-Info\.plist$|(^|/)\.env',
      );
      final secret = RegExp(
        r'AIza[0-9A-Za-z_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY-----|'
        r'AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|xox[abprs]-[A-Za-z0-9-]+|'
        r'sk-[A-Za-z0-9]{32,}|(storePassword|keyPassword)\s*=',
      );
      var scanned = 0;
      for (final path in tracked) {
        expect(signing.hasMatch(path), isFalse, reason: path);
        final file = File(path);
        if (!file.existsSync() || file.lengthSync() > 2 * 1024 * 1024) {
          continue;
        }
        final String text;
        try {
          text = file.readAsStringSync();
        } on FileSystemException {
          continue; // binary (fonts, images)
        }
        scanned++;
        expect(secret.hasMatch(text), isFalse, reason: path);
      }
      expect(scanned, greaterThan(500));
    });

    test('signing files are git-ignored', () {
      final ignore = read('.gitignore') + read('android/.gitignore');
      for (final p in ['key.properties', '*.jks', '*.keystore', '.env']) {
        expect(ignore, contains(p), reason: p);
      }
    });
  });

  group('app code', () {
    test('no print, debugPrint or logging in lib', () {
      final logging = RegExp(
        r'(^|[^.\w])(print|debugPrint)\(|developer\.log\(|package:logging',
      );
      for (final f in libFiles) {
        expect(logging.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
      }
    });

    test('technical error details are shown in debug builds only', () {
      for (final f in libFiles) {
        for (final line in f.readAsLinesSync()) {
          if (line.contains('technicalDetails:')) {
            expect(line, contains('kDebugMode'), reason: '${f.path}: $line');
          }
        }
      }
    });

    test('only the documented keys are stored', () {
      // Every SharedPreferences write goes through these keys. A new key
      // must also be described in PRIVACY_POLICY.md.
      final writes = RegExp(r'_prefs\.set\w+\(\s*([^,]+),');
      final keys = <String>{};
      for (final f in libFiles) {
        for (final m in writes.allMatches(f.readAsStringSync())) {
          keys.add(m.group(1)!.trim());
        }
      }
      expect(keys, {
        'PrefKeys.languageCode',
        'PrefKeys.themeMode',
        'PrefKeys.textScale',
        'PrefKeys.arabicFont',
        'PrefKeys.lineHeight',
        'PrefKeys.focusMode',
        'PrefKeys.lastReadSurah',
        'PrefKeys.reminderTime',
        'PrefKeys.remindersShown',
        'PrefKeys.favorites',
        'PrefKeys.bookmarks',
        'PrefKeys.recents',
        'PrefKeys.positions',
        'PrefKeys.note(surahIdOf(number))',
        'copy', // recovery.v1.<one of the keys above>
      });
      final policy = File('PRIVACY_POLICY.md').readAsStringSync();
      for (final item in [
        'Arabic font',
        'Line spacing',
        'Focus mode',
        'Last Surah opened',
        'Daily reminder',
        'Reminders shown',
        'Favorites',
        'Bookmarks',
        'Recently viewed',
        'Reading position',
        'Personal notes',
        'Unreadable data',
      ]) {
        expect(policy, contains(item));
      }
    });
  });
}
