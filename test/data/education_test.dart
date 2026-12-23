import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_language.dart';
import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/surah_education.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';
import 'package:hanuunkaquraanka/data/repositories/surah_repository.dart';
import 'package:hanuunkaquraanka/data/services/local_json_service.dart';
import 'package:hanuunkaquraanka/data/validators/education_validator.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'fake_bundle.dart';

/// Phase 26: the educational sections (assets/data/education).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final indexRaw = File('assets/data/surah_index.json').readAsStringSync();
  final index = SurahIndex.fromJson(jsonDecode(indexRaw), 'surah_index.json');
  final files = {
    for (final f in Directory('assets/data/education').listSync())
      if (f is File)
        'education/${f.uri.pathSegments.last}': f.readAsStringSync(),
  };

  Map<String, Object?> file(int n) =>
      jsonDecode(files['education/${'$n'.padLeft(3, '0')}.json']!)
          as Map<String, Object?>;

  /// Codes reported for the files with [edit] applied to Surah 112.
  Set<String> codes(
    void Function(Map<String, Object?> json) edit, {
    ValidationMode mode = ValidationMode.development,
  }) {
    final json = file(112);
    edit(json);
    return {
      for (final i in EducationValidator(mode).validate(index, {
        ...files,
        'education/112.json': jsonEncode(json),
      }).issues)
        if (i.location.contains('112')) i.code,
    };
  }

  Map<String, Object?> at(Map<String, Object?> json, String list) =>
      (json[list]! as List).first as Map<String, Object?>;

  group('the bundled files', () {
    test('all 114 are present and structurally valid', () {
      expect(files, hasLength(114));
      final report = EducationValidator(ValidationMode.development)
          .validate(index, files);
      expect(report.issues, isEmpty, reason: report.issues.take(5).join('\n'));
    });

    test('every one is an unreviewed AI-assisted draft', () {
      for (var n = 1; n <= 114; n++) {
        final json = file(n);
        final e = SurahEducation.fromJson(json, '$n');
        final v = e.verification;
        expect(v.status, VerificationStatus.draft, reason: '$n');
        expect(v.aiAssisted, isTrue, reason: '$n');
        expect(v.history, isEmpty, reason: '$n');
        expect(v.reviewedBy, isNull, reason: '$n');
        expect(v.reviewedAt, isNull, reason: '$n');
        expect(v.approvedContentHash, isNull, reason: '$n');
        for (final l in AppLanguage.values) {
          expect(
            v.translations[l]?.status.isApproved ?? false,
            isFalse,
            reason: '$n ${l.code}',
          );
        }
        for (final r in e.references) {
          expect(r.location?.isEmpty ?? true, isTrue, reason: '$n: page?');
          expect(r.digitalReference, isNotNull, reason: '$n');
        }
      }
    });

    test('the production gate refuses them', () {
      final report = EducationValidator(ValidationMode.production)
          .validate(index, files);
      expect(report.passed, isFalse);
      expect(
        report.errors.where((i) => i.code == 'UNVERIFIED_CONTENT'),
        hasLength(114),
      );
    });

    test('a lesson does not repeat a teaching of the same Surah', () {
      for (final s in index.surahs) {
        final surah = jsonDecode(
          File('assets/data/surahs/${s.id}.json').readAsStringSync(),
        ) as Map<String, Object?>;
        final existing = {
          for (final list in ['commands', 'prohibitions'])
            for (final t in surah[list]! as List)
              ...((t as Map)['title'] as Map).values,
        };
        final e = SurahEducation.fromJson(file(s.number), s.id);
        for (final l in e.lessons) {
          for (final lang in AppLanguage.values) {
            expect(existing, isNot(contains(l.text.of(lang))), reason: l.id);
          }
        }
      }
    });
  });

  group('validator', () {
    test('accepts the unchanged file', () => expect(codes((_) {}), isEmpty));

    test('missing translation, wrong script, repetition', () {
      expect(
        codes((j) => (at(j, 'themes')['text']! as Map)['so'] = null),
        contains('MISSING_TRANSLATION'),
      );
      expect(
        codes((j) => (at(j, 'themes')['text']! as Map)['ar'] = 'PLACEHOLDER'),
        contains('WRONG_SCRIPT'),
      );
      expect(
        codes((j) {
          final themes = j['themes']! as List;
          (themes[1] as Map)['text'] = (themes[0] as Map)['text'];
        }),
        contains('DUPLICATE_CONTENT'),
      );
    });

    test('verses, IDs and related Surahs', () {
      expect(
        codes(
          (j) => at(j, 'lessons')['verses'] = [
            {'from': 1, 'to': 9},
          ],
        ),
        contains('INVALID_VERSE_REF'),
      );
      expect(
        codes((j) => at(j, 'lessons')['id'] = '112-l07'),
        contains('INVALID_ID'),
      );
      expect(
        codes((j) => at(j, 'relatedSurahs')['number'] = 112),
        contains('INVALID_RELATED'),
      );
    });

    test('every statement needs a traceable source with a topic', () {
      expect(
        codes((j) => at(j, 'lessons')['references'] = <Object?>[]),
        contains('MISSING_REFERENCE'),
      );
      Map<String, Object?> ref(Map<String, Object?> j) =>
          at(at(j, 'lessons'), 'references');
      expect(codes((j) => ref(j)['topic'] = ' '), contains('MISSING_TOPIC'));
      expect(
        codes((j) => ref(j)['digitalReference'] = null),
        contains('UNTRACEABLE_REFERENCE'),
      );
      expect(
        codes((j) => ref(j)['sourceId'] = 'other'),
        contains('UNKNOWN_SOURCE'),
      );
    });

    test('"verified" without a scholar\'s record is an error', () {
      expect(
        codes((j) => (j['verification']! as Map)['status'] = 'verified'),
        containsAll(['MISSING_APPROVAL', 'APPROVAL_INVALIDATED']),
      );
    });

    test('changed Arabic makes the translations stale', () {
      expect(
        codes((j) => (at(j, 'themes')['text']! as Map)['ar'] = 'نص مؤقت'),
        contains('TRANSLATION_SOURCE_CHANGED'),
      );
    });

    test('a missing file is a warning, and an error for a release', () {
      final missing = {...files}..remove('education/050.json');
      for (final (mode, passes) in [
        (ValidationMode.development, true),
        (ValidationMode.production, false),
      ]) {
        final issue = EducationValidator(mode)
            .validate(index, missing)
            .issues
            .singleWhere((i) => i.code == 'MISSING_EDUCATION');
        expect(issue.severity != IssueSeverity.error, passes);
      }
    });
  });

  group('repository', () {
    JsonSurahRepository repo(
      Map<String, String> education, {
      bool allowsUnverified = true,
    }) => JsonSurahRepository(
      service: LocalJsonService(
        bundle: FakeBundle({
          'assets/data/surah_index.json': indexRaw,
          for (final e in education.entries) 'assets/data/${e.key}': e.value,
        }),
      ),
      allowsUnverified: allowsUnverified,
    );

    test('loads a file; null when it does not exist', () async {
      final r = repo(files);
      final e = (await r.education(112))!;
      expect(e.number, 112);
      expect(r.educationLanguageApproved(e, AppLanguage.so), isTrue);
      expect(await repo({}).education(112), isNull);
      expect(await r.education(500), isNull);
    });

    test('a release build never returns a draft', () async {
      final r = repo(files, allowsUnverified: false);
      expect(await r.education(112), isNull);
      final e = SurahEducation.fromJson(file(112), '112');
      for (final l in AppLanguage.values) {
        expect(r.educationLanguageApproved(e, l), isFalse);
      }
    });

    test('a file for another Surah or a newer format is refused', () async {
      await expectLater(
        repo({'education/112.json': files['education/113.json']!})
            .education(112),
        throwsA(isA<ContentException>()),
      );
      await expectLater(
        repo({
          'education/112.json': jsonEncode({...file(112), 'schemaVersion': 9}),
        }).education(112),
        throwsA(isA<UnsupportedSchemaException>()),
      );
    });
  });
}
