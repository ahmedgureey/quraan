import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/data/validators/content_hash.dart';
import 'package:hanuunkaquraanka/data/validators/surah_validator.dart';

import 'fixtures.dart';

/// Phase 12 rules: per-language translation records linked to the Arabic
/// source, review roles, text integrity. All data is fictional.

ValidationReport check(
  List<Map<String, Object?>> surahs, {
  ValidationMode mode = ValidationMode.development,
}) => ContentValidator(mode).validate(
  ContentFiles(
    metadata: enc(metadata()),
    index: enc(index(surahs)),
    surahFiles: {for (final s in surahs) 'surahs/${s['id']}.json': enc(s)},
  ),
);

Iterable<ValidationIssue> issues(ValidationReport r, String code) =>
    r.issues.where((i) => i.code == code);

Map<String, Object?> v(Map<String, Object?> s) =>
    s['verification']! as Map<String, Object?>;

Map<String, Object?> tr(Map<String, Object?> s, String l) =>
    (v(s)['translations']! as Map<String, Object?>)[l]! as Map<String, Object?>;

Map<String, Object?> overviewText(Map<String, Object?> s) =>
    (s['overview']! as Map<String, Object?>)['text']! as Map<String, Object?>;

void main() {
  test('a draft with linked translations has no translation issues', () {
    final r = check([surah(status: 'draft')]);
    expect(r.errors, isEmpty, reason: r.issues.join('\n'));
    expect(
      r.issues.where((i) => i.code.startsWith('TRANSLATION')),
      isEmpty,
      reason: r.issues.join('\n'),
    );
  });

  group('canonical hash', () {
    test('ignores Somali and English, follows Arabic', () {
      final s = surah(status: 'draft');
      final before = canonicalHash(s);
      overviewText(s)
        ..['so'] = 'PLACEHOLDER changed so'
        ..['en'] = 'PLACEHOLDER changed en';
      expect(canonicalHash(s), before);
      overviewText(s)['ar'] = 'مؤقت تغيير';
      expect(canonicalHash(s), isNot(before));
    });

    test('follows verses and classification', () {
      final s = surah(status: 'draft');
      final before = canonicalHash(s);
      ((s['commands']! as List).first as Map)['type'] = 'derived_guidance';
      expect(canonicalHash(s), isNot(before));
    });
  });

  group('source link', () {
    test('Arabic edit after translation: warning while unreviewed', () {
      final s = surah(status: 'draft');
      overviewText(s)['ar'] = 'مؤقت تغيير';
      final found = issues(check([s]), 'TRANSLATION_SOURCE_CHANGED');
      expect(found, hasLength(3));
      expect(found.every((i) => !i.isError), isTrue);
    });

    test('Arabic edit after review: error', () {
      final s = surah(status: 'draft');
      tr(s, 'so')['status'] = 'language_reviewed';
      v(s)['history'] = [
        {
          'date': '2026-11-30',
          'status': 'language_reviewed',
          'reviewerId': 'R-02',
          'role': 'language_reviewer',
          'contentVersion': 1,
          'language': 'so',
        },
      ];
      overviewText(s)['ar'] = 'مؤقت تغيير';
      final found = issues(check([s]), 'TRANSLATION_SOURCE_CHANGED');
      expect(found.where((i) => i.isError).map((i) => i.location), [
        'surahs/001.json.verification.translations.so',
      ]);
    });

    test('Arabic edit after review: error in production too', () {
      final s = surah(status: 'draft');
      overviewText(s)['ar'] = 'مؤقت تغيير';
      final r = check([s], mode: ValidationMode.production);
      expect(
        issues(r, 'TRANSLATION_SOURCE_CHANGED').every((i) => i.isError),
        isTrue,
      );
    });

    test('a translated record needs its source link', () {
      final s = surah(status: 'draft');
      tr(s, 'en').remove('sourceHash');
      expect(
        issues(check([s]), 'MISSING_FIELD').map((i) => i.location),
        contains('surahs/001.json.verification.translations.en'),
      );
    });

    test('source version cannot be ahead of the content', () {
      final s = surah(status: 'draft');
      tr(s, 'en')['sourceContentVersion'] = 5;
      expect(check([s]).has('INCONSISTENT_VERSION'), isTrue);
    });
  });

  group('status', () {
    test('unknown translation status is rejected', () {
      final s = surah(status: 'draft');
      tr(s, 'so')['status'] = 'verified';
      expect(check([s]).has('INVALID_VERIFICATION_STATE'), isTrue);
    });

    test('translated with missing text is an error', () {
      final s = surah(status: 'draft');
      overviewText(s)['so'] = null;
      expect(
        issues(check([s]), 'TRANSLATION_STATUS').any((i) => i.isError),
        isTrue,
      );
    });

    test('not_translated with complete text is a warning', () {
      final s = surah(status: 'draft');
      tr(s, 'so')
        ..['status'] = 'not_translated'
        ..remove('sourceHash')
        ..remove('sourceContentVersion');
      final found = issues(check([s]), 'TRANSLATION_STATUS');
      expect(found, isNotEmpty);
      expect(found.every((i) => !i.isError), isTrue);
    });

    test('a reviewed status needs a review entry', () {
      final s = surah(status: 'draft');
      tr(s, 'ar')['status'] = 'meaning_reviewed';
      expect(check([s]).has('MISSING_APPROVAL_RECORD'), isTrue);
    });

    test('production requires every translation approved', () {
      final s = surah(status: 'draft');
      final r = check([s], mode: ValidationMode.production);
      expect(issues(r, 'TRANSLATION_NOT_APPROVED'), hasLength(3));
    });

    test('a verified Surah requires approved translations', () {
      final s = surah();
      tr(s, 'en')['status'] = 'meaning_reviewed';
      expect(check([s]).has('TRANSLATION_NOT_APPROVED'), isTrue);
    });
  });

  group('review roles', () {
    Map<String, Object?> withStep(String status, String role) {
      final s = surah(status: 'draft');
      tr(s, 'so')['status'] = status;
      v(s)['history'] = [
        {
          'date': '2026-11-30',
          'status': status,
          'reviewerId': 'R-02',
          'role': role,
          'contentVersion': 1,
          'language': 'so',
        },
      ];
      return s;
    }

    test('a translator cannot approve', () {
      expect(
        check([withStep('approved', 'translator')]).has('TRANSLATION_ROLE'),
        isTrue,
      );
    });

    test('a scholar may record a meaning review', () {
      final r = check([withStep('meaning_reviewed', 'scholar')]);
      expect(r.has('TRANSLATION_ROLE'), isFalse, reason: r.issues.join('\n'));
    });

    test('a review cannot result in not_translated', () {
      expect(
        check([withStep('not_translated', 'language_reviewer')])
            .has('TRANSLATION_ROLE'),
        isTrue,
      );
    });
  });

  group('text integrity', () {
    test('Latin words in Arabic text', () {
      final s = surah(status: 'draft');
      overviewText(s)['ar'] = 'مؤقت Tawheed';
      expect(check([s]).has('TEXT_INTEGRITY'), isTrue);
    });

    test('Arabic words in Somali or English text', () {
      final s = surah(status: 'draft');
      overviewText(s)['en'] = 'PLACEHOLDER مؤقت';
      expect(check([s]).has('TEXT_INTEGRITY'), isTrue);
    });

    test('the honorific ﷺ is allowed in Somali and English', () {
      final s = surah(status: 'draft');
      overviewText(s)['en'] = 'PLACEHOLDER text ﷺ';
      expect(check([s]).has('TEXT_INTEGRITY'), isFalse);
    });

    test('bidi control or replacement characters', () {
      final s = surah(status: 'draft');
      overviewText(s)['ar'] = '\u202Eمؤقت';
      expect(check([s]).has('TEXT_INTEGRITY'), isTrue);
      overviewText(s)['ar'] = 'مؤقت �';
      expect(check([s]).has('TEXT_INTEGRITY'), isTrue);
    });

    test('control and zero-width characters (Phase 13)', () {
      final s = surah(status: 'draft');
      overviewText(s)['en'] = 'PLACEHOLDER\u200Btext';
      expect(check([s]).has('TEXT_INTEGRITY'), isTrue);
      overviewText(s)['en'] = 'PLACEHOLDER\u0007text';
      expect(check([s]).has('TEXT_INTEGRITY'), isTrue);
    });

    test('typography problems are warnings (Phase 13)', () {
      for (final (lang, value) in [
        ('en', 'PLACEHOLDER  text'),
        ('en', ' PLACEHOLDER text'),
        ('en', 'PLACEHOLDER text , more'),
        ('en', 'PLACEHOLDER (text'),
        ('en', 'placeholder text'),
        ('ar', 'مؤقت, نص'),
        ('ar', 'مؤقت ١٢'),
      ]) {
        final s = surah(status: 'draft');
        overviewText(s)[lang] = value;
        final found = issues(check([s]), 'TEXT_TYPOGRAPHY');
        expect(found, isNotEmpty, reason: '$lang "$value"');
        expect(found.every((i) => !i.isError), isTrue);
      }
      final ok = surah(status: 'draft');
      overviewText(ok)['ar'] = 'مؤقت، نص (1–7)؟';
      expect(check([ok]).has('TEXT_TYPOGRAPHY'), isFalse);
    });

    test('text copied from another language is untranslated', () {
      final s = surah(status: 'draft');
      overviewText(s)['so'] = overviewText(s)['en'];
      expect(
        issues(check([s]), 'UNTRANSLATED_TEXT').every((i) => !i.isError),
        isTrue,
      );
      overviewText(s)['en'] = overviewText(s)['ar'];
      expect(
        issues(check([s]), 'UNTRANSLATED_TEXT').any((i) => i.isError),
        isTrue,
      );
    });

    test('unknown language keys are rejected', () {
      final s = surah(status: 'draft');
      overviewText(s)['fr'] = 'PLACEHOLDER';
      expect(check([s]).has('INVALID_LOCALIZATION_KEY'), isTrue);
    });
  });
}
