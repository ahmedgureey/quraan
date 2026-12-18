import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_language.dart';
import 'package:hanuunkaquraanka/data/content_exception.dart';
import 'package:hanuunkaquraanka/data/models/content_metadata.dart';
import 'package:hanuunkaquraanka/data/models/localized_text.dart';
import 'package:hanuunkaquraanka/data/models/surah.dart';
import 'package:hanuunkaquraanka/data/models/surah_summary.dart';
import 'package:hanuunkaquraanka/data/models/teaching.dart';
import 'package:hanuunkaquraanka/data/models/verification.dart';

import 'fixtures.dart';

void main() {
  group('LocalizedText', () {
    test('selects the requested language with no fallback', () {
      final t = LocalizedText.fromJson({'so': 'S', 'ar': 'ع', 'en': null}, 'x');
      expect(t.of(AppLanguage.so), 'S');
      expect(t.of(AppLanguage.ar), 'ع');
      expect(t.of(AppLanguage.en), isNull);
      expect(t.missing, [AppLanguage.en]);
      expect(t.isComplete, isFalse);
    });

    test('empty strings count as missing translations', () {
      final t = LocalizedText.fromJson({'so': ' ', 'ar': 'ع', 'en': 'E'}, 'x');
      expect(t.of(AppLanguage.so), isNull);
    });

    test('preserves Arabic Unicode exactly', () {
      const arabic = 'الفاتحة — الإخلاص';
      final t = LocalizedText.fromJson({
        'so': 'a',
        'ar': arabic,
        'en': 'b',
      }, 'x');
      expect(t.ar, arabic);
    });

    test('all three language keys are required (structure stays aligned)', () {
      expect(
        () => LocalizedText.fromJson({'so': 'a', 'ar': 'b'}, 'item.title'),
        throwsA(
          isA<ContentFormatException>().having(
            (e) => e.path,
            'path',
            'item.title.en',
          ),
        ),
      );
    });

    test('non-string values are rejected', () {
      expect(
        () => LocalizedText.fromJson({'so': 1, 'ar': 'b', 'en': 'c'}, 'x'),
        throwsA(isA<ContentFormatException>()),
      );
    });
  });

  group('Surah', () {
    test('parses a complete file into typed models', () {
      final s = Surah.fromJson(
        surah(number: 2, ayahCount: 286),
        'surahs/002.json',
      );
      expect(s.id, '002');
      expect(s.number, 2);
      expect(s.names.ar, 'اسم 2');
      expect(s.revelation, RevelationType.makki);
      expect(s.commands.single.type, TeachingType.explicitCommand);
      expect(s.prohibitions.single.type, TeachingType.derivedWarning);
      expect(s.overview.references.single.sourceId, 'saadi');
      expect(s.overview.references.single.location!.page, 10);
      expect(s.status, VerificationStatus.verified);
      expect(s.verification.reviewedBy, 'R-01');
      expect(
        s.verification.translations[AppLanguage.so]!.status,
        TranslationStatus.approved,
      );
    });

    test('teachings are sorted by display order', () {
      final s = Surah.fromJson(
        surah(
          commands: [
            teaching('001-c02', 2, 'derived_guidance'),
            teaching('001-c01', 1, 'explicit_command'),
          ],
        ),
        'f',
      );
      expect(s.commands.map((t) => t.order), [1, 2]);
    });

    test('empty sections are allowed', () {
      final s = Surah.fromJson(surah(commands: [], prohibitions: []), 'f');
      expect(s.commands, isEmpty);
      expect(s.prohibitions, isEmpty);
    });

    test('unsupported schema version throws UnsupportedSchemaException', () {
      expect(
        () => Surah.fromJson(surah(schemaVersion: 99), 'surahs/001.json'),
        throwsA(
          isA<UnsupportedSchemaException>().having((e) => e.found, 'found', 99),
        ),
      );
    });

    test('wrong types report the exact field path', () {
      final bad = surah()..['ayahCount'] = 'seven';
      expect(
        () => Surah.fromJson(bad, 'surahs/001.json'),
        throwsA(
          isA<ContentFormatException>().having(
            (e) => e.path,
            'path',
            'surahs/001.json.ayahCount',
          ),
        ),
      );
    });

    test('missing required field is reported', () {
      final bad = surah()..remove('overview');
      expect(
        () => Surah.fromJson(bad, 'f'),
        throwsA(
          isA<ContentFormatException>()
              .having((e) => e.message, 'message', 'missing required field')
              .having((e) => e.path, 'path', 'f.overview'),
        ),
      );
    });
  });

  group('Teaching classification', () {
    test('four classifications map to command/explicit flags', () {
      expect(TeachingType.explicitCommand.isCommand, isTrue);
      expect(TeachingType.explicitCommand.isExplicit, isTrue);
      expect(TeachingType.derivedGuidance.isCommand, isTrue);
      expect(TeachingType.derivedGuidance.isExplicit, isFalse);
      expect(TeachingType.explicitProhibition.isCommand, isFalse);
      expect(TeachingType.explicitProhibition.isExplicit, isTrue);
      expect(TeachingType.derivedWarning.isCommand, isFalse);
      expect(TeachingType.derivedWarning.isExplicit, isFalse);
    });

    test('a prohibition type in the commands section is rejected', () {
      final bad = surah(
        commands: [teaching('001-c01', 1, 'explicit_prohibition')],
      );
      expect(
        () => Surah.fromJson(bad, 'f'),
        throwsA(
          isA<ContentFormatException>().having(
            (e) => e.path,
            'path',
            'f.commands[0].type',
          ),
        ),
      );
    });

    test('unknown classification is rejected', () {
      final bad = surah(commands: [teaching('001-c01', 1, 'suggestion')]);
      expect(
        () => Surah.fromJson(bad, 'f'),
        throwsA(isA<ContentFormatException>()),
      );
    });
  });

  group('Verification status', () {
    test('parses all five states', () {
      expect(VerificationStatus.byJson.keys, [
        'placeholder',
        'draft',
        'under_review',
        'revision_required',
        'verified',
      ]);
      expect(VerificationStatus.verified.isVerified, isTrue);
      expect(VerificationStatus.underReview.isVerified, isFalse);
    });

    test('invalid state is rejected', () {
      final bad = surah();
      (bad['verification']! as Map)['status'] = 'approved';
      expect(
        () => Surah.fromJson(bad, 'f'),
        throwsA(
          isA<ContentFormatException>().having(
            (e) => e.path,
            'path',
            'f.verification.status',
          ),
        ),
      );
    });
  });

  group('Index and metadata', () {
    test('index parses entries and looks up by number', () {
      final i = SurahIndex.fromJson(index([surah(), surah(number: 2)]), 'idx');
      expect(i.surahs.length, 2);
      expect(i.byNumber(2)!.path, 'surahs/002.json');
      expect(i.byNumber(3), isNull);
      expect(SurahSummary.idFor(7), '007');
    });

    test('metadata parses sources and flags the placeholder source', () {
      final m = ContentMetadata.fromJson(metadata(withSample: true), 'meta');
      expect(m.source('saadi')!.edition, 'Test edition');
      expect(m.source('sample')!.isPlaceholder, isTrue);
      expect(m.source('nope'), isNull);
    });
  });
}
