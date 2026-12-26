import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_language.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/topic.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';
import 'package:hanuunkaquraanka/data/validators/topic_validator.dart';

import '../../scripts/src/content_io.dart';
import 'fake_bundle.dart';

typedef _Json = Map<String, Object?>;

/// The topics (assets/data/topics.json).
void main() {
  final raw = File('assets/data/topics.json').readAsStringSync();
  final surahs = {
    for (final f in Directory('assets/data/surahs').listSync())
      if (f is File) 'surahs/${f.uri.pathSegments.last}': f.readAsStringSync(),
  };
  _Json fresh() => jsonDecode(raw) as _Json;
  _Json topic(_Json json, int i) => (json['topics']! as List)[i] as _Json;
  List<Object?> teachings(_Json json, int i) =>
      topic(json, i)['teachings']! as List<Object?>;

  Set<String> codes(
    void Function(_Json json) edit, {
    ValidationMode mode = ValidationMode.development,
  }) {
    final json = fresh();
    edit(json);
    return {
      for (final i in TopicValidator(
        mode,
      ).validate(jsonEncode(json), surahs).issues)
        i.code,
    };
  }

  test('the bundled file is valid and matches its schema', () {
    final report = TopicValidator(ValidationMode.development)
        .validate(raw, surahs);
    expect(report.issues, isEmpty);
    expect(readSchemas().validate('topics.schema.json', fresh()), isEmpty);
  });

  test('it holds the 25 approved topics, each with an icon', () {
    final ids = TopicFile.fromJson(fresh(), 'x').topics.map((t) => t.id);
    expect(ids, hasLength(25));
    expect(AppIcons.topics.keys.toSet(), ids.toSet());
  });

  test('it is an unreviewed AI-assisted draft', () {
    final v = TopicFile.fromJson(fresh(), 'x').verification;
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
    expect(
      codes((j) => teachings(j, 0).add('114-c99')),
      contains('UNKNOWN_TEACHING'),
    );
    expect(codes((j) => teachings(j, 0)[0] = 'x'), {'INVALID_FIELD'});
    expect(
      codes((j) => teachings(j, 0).add(teachings(j, 0).last)),
      contains('WRONG_ORDER'),
    );
    expect(codes((j) => teachings(j, 0).clear()), contains('EMPTY_TOPIC'));
    expect(
      codes((j) {
        for (var i = 0; i < 4; i++) {
          teachings(j, i)
            ..clear()
            ..add('001-c01');
        }
      }),
      contains('TOO_MANY_TOPICS'),
    );
    expect(
      codes((j) => topic(j, 0)['name'] = topic(j, 1)['name']),
      contains('DUPLICATE_TEXT'),
    );
    expect(
      codes((j) => (topic(j, 0)['name']! as _Json)['en'] = null),
      contains('MISSING_TRANSLATION'),
    );
    expect(
      codes((j) => (j['topics']! as List).add(topic(j, 0))),
      contains('DUPLICATE_ID'),
    );
    expect(
      codes((j) => (j['verification']! as _Json)['status'] = 'verified'),
      contains('MISSING_APPROVAL'),
    );
  });

  group('the gate', () {
    JsonSurahRepository repo(
      String topics, {
      int? verifiedSurah,
      bool allowsUnverified = false,
    }) {
      final index = jsonDecode(
        File('assets/data/surah_index.json').readAsStringSync(),
      ) as _Json;
      for (final s in (index['surahs']! as List).cast<_Json>()) {
        if (s['number'] == verifiedSurah) s['status'] = 'verified';
      }
      return JsonSurahRepository(
        service: LocalJsonService(
          bundle: FakeBundle({
            'assets/data/topics.json': topics,
            'assets/data/surah_index.json': jsonEncode(index),
          }),
        ),
        allowsUnverified: allowsUnverified,
      );
    }

    String approved({required bool somali}) {
      final json = fresh();
      final v = json['verification']! as _Json;
      v['status'] = 'verified';
      if (somali) {
        ((v['translations']! as _Json)['so']! as _Json)['status'] = 'approved';
      }
      return jsonEncode(json);
    }

    test('a release build shows no unreviewed topic', () async {
      for (final l in AppLanguage.values) {
        expect(await repo(raw, verifiedSurah: 2).topics(l), isEmpty);
      }
    });

    test('file, language and a Surah must each be approved', () async {
      const so = AppLanguage.so;
      expect(
        await repo(approved(somali: false), verifiedSurah: 114).topics(so),
        isEmpty,
      );
      expect(await repo(approved(somali: true)).topics(so), isEmpty);
      // Only topics with a teaching from a Surah that may be opened.
      final r = repo(approved(somali: true), verifiedSurah: 114);
      final shown = await r.topics(so);
      expect(shown.map((t) => t.id), ['remembrance', 'satan']);
      expect(await r.topics(AppLanguage.en), isEmpty);
    });

    test('a test build shows all; damage is an error', () async {
      expect(
        await repo(raw, allowsUnverified: true).topics(AppLanguage.ar),
        hasLength(25),
      );
      for (final bad in ['{', '{"schemaVersion": 9}', '[]']) {
        await expectLater(
          repo(bad, allowsUnverified: true).topics(AppLanguage.so),
          throwsA(isA<ContentException>()),
        );
      }
    });
  });
}
