import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_language.dart';
import 'package:hanuunkaquraanka/core/localization/generated/app_localizations.dart';
import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/reminder.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/data/validators/reminder_validator.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';
import 'package:hanuunkaquraanka/features/reminder/daily_reminder.dart';

import '../../scripts/src/content_io.dart';
import 'fake_bundle.dart';

typedef _Json = Map<String, Object?>;

/// The short reminders (assets/data/reminders.json).
void main() {
  final raw = File('assets/data/reminders.json').readAsStringSync();
  final surahs = {
    for (final f in Directory('assets/data/surahs').listSync())
      if (f is File) 'surahs/${f.uri.pathSegments.last}': f.readAsStringSync(),
  };
  _Json fresh() => jsonDecode(raw) as _Json;
  _Json item(_Json json, int i) => (json['items']! as List)[i] as _Json;

  Set<String> codes(
    void Function(_Json json) edit, {
    ValidationMode mode = ValidationMode.development,
  }) {
    final json = fresh();
    edit(json);
    return {
      for (final i in ReminderValidator(
        mode,
      ).validate(jsonEncode(json), surahs).issues)
        i.code,
    };
  }

  test('the bundled file is valid and matches its schema', () {
    final report = ReminderValidator(ValidationMode.development)
        .validate(raw, surahs);
    expect(report.issues, isEmpty);
    expect(readSchemas().validate('reminders.schema.json', fresh()), isEmpty);
  });

  test('every Surah has one, and lessons are not called commands', () {
    final items = ReminderFile.fromJson(fresh(), 'x').items;
    expect(items.map((r) => r.surahNumber).toSet(), hasLength(114));
    final l10n = lookupAppLocalizations(const Locale('en'));
    for (final r in items) {
      expect(
        reminderHeading(l10n, r).startsWith('Allah'),
        r.isExplicit,
        reason: r.teaching,
      );
    }
  });

  test('it is an unreviewed AI-assisted draft', () {
    final v = ReminderFile.fromJson(fresh(), 'x').verification;
    expect(v.status, VerificationStatus.draft);
    expect(v.aiAssisted, isTrue);
    expect(v.history, isEmpty);
    expect(v.reviewedBy, isNull);
    for (final t in v.translations.values) {
      expect(t.status.isHumanReviewed, isFalse);
    }
    expect(
      codes((_) {}, mode: ValidationMode.production),
      contains('UNVERIFIED_CONTENT'),
    );
  });

  test('the validator reports damage', () {
    expect(codes((j) => item(j, 0)['teaching'] = '002-c99'), {
      'UNKNOWN_TEACHING',
      'TRANSLATION_SOURCE_CHANGED',
    });
    expect(
      codes((j) => item(j, 0)['basis'] = 'explicit'),
      contains('BASIS_MISMATCH'),
    );
    expect(
      codes((j) => item(j, 0)['text'] = item(j, 1)['text']),
      contains('DUPLICATE_TEXT'),
    );
    expect(
      codes(
        (j) => item(j, 0)['verses'] = [
          {'from': 1, 'to': 1},
        ],
      ),
      contains('INVALID_VERSE_REF'),
    );
    expect(
      codes((j) => (item(j, 0)['text']! as _Json)['so'] = 'PLACEHOLDER ' * 9),
      {'TEXT_TOO_LONG'},
    );
    expect(codes((j) => (item(j, 0)['text']! as _Json)['en'] = null), {
      'MISSING_TRANSLATION',
    });
    expect(
      codes((j) => (j['items']! as List).add(item(j, 0))),
      contains('DUPLICATE_ID'),
    );
    expect(
      codes((j) => (j['verification']! as _Json)['status'] = 'verified'),
      contains('MISSING_APPROVAL'),
    );
  });

  group('the gate', () {
    JsonSurahRepository repo(
      Map<String, String> files, {
      bool allowsUnverified = false,
    }) => JsonSurahRepository(
      service: LocalJsonService(
        bundle: FakeBundle({
          for (final e in files.entries) 'assets/data/${e.key}': e.value,
        }),
      ),
      allowsUnverified: allowsUnverified,
    );
    final indexJson = jsonDecode(
      File('assets/data/surah_index.json').readAsStringSync(),
    ) as _Json;

    String approved({required bool somali}) {
      final json = fresh();
      final v = json['verification']! as _Json;
      v['status'] = 'verified';
      if (somali) {
        ((v['translations']! as _Json)['so']! as _Json)['status'] = 'approved';
      }
      return jsonEncode(json);
    }

    /// The index with only Surah 2 verified.
    String index() {
      final json = jsonDecode(jsonEncode(indexJson)) as _Json;
      for (final s in (json['surahs']! as List).cast<_Json>()) {
        if (s['number'] == 2) s['status'] = 'verified';
      }
      return jsonEncode(json);
    }

    test('a release build shows no unreviewed reminder', () async {
      final r = repo({
        'reminders.json': raw,
        'surah_index.json': jsonEncode(indexJson),
      });
      for (final l in AppLanguage.values) {
        expect(await r.reminders(l), isEmpty);
      }
    });

    test('file, language and Surah must each be approved', () async {
      expect(
        await repo({
          'reminders.json': approved(somali: false),
          'surah_index.json': index(),
        }).reminders(AppLanguage.so),
        isEmpty,
      );
      final r = repo({
        'reminders.json': approved(somali: true),
        'surah_index.json': index(),
      });
      final shown = await r.reminders(AppLanguage.so);
      expect(shown, isNotEmpty);
      expect(shown.map((x) => x.surahNumber).toSet(), {2});
      expect(await r.reminders(AppLanguage.en), isEmpty);
    });

    test('a test build shows all; damage is an error', () async {
      final index = {'surah_index.json': jsonEncode(indexJson)};
      final all = await repo({
        ...index,
        'reminders.json': raw,
      }, allowsUnverified: true).reminders(AppLanguage.so);
      expect(all, hasLength((fresh()['items']! as List).length));
      for (final bad in ['{', '{"schemaVersion": 9}', '[]']) {
        await expectLater(
          repo({
            ...index,
            'reminders.json': bad,
          }, allowsUnverified: true).reminders(AppLanguage.so),
          throwsA(isA<ContentException>()),
        );
      }
    });
  });

  test('a month has 31 entries and the next goes on from there', () {
    final items = ReminderFile.fromJson(fresh(), 'x').items;
    final seen = <String>{};
    for (var month = 1; month <= 12; month++) {
      final entries = remindersOfMonth(items, month);
      expect(entries, hasLength(31));
      seen.addAll(entries.map((r) => r.teaching));
    }
    expect(seen, hasLength(items.length));
    expect(remindersOfMonth(items.take(1).toList(), 5), hasLength(31));
  });
}
