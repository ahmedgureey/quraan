import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/localization/arb_validator.dart';

const dev = L10nMode.development;
const prod = L10nMode.production;

String arb(String locale, Map<String, Object?> messages) =>
    jsonEncode({'@@locale': locale, ...messages});

/// A small valid set: template with descriptions and one placeholder.
Map<String, String> validSet() => {
  'app_en.arb': arb('en', {
    'hello': 'Hello',
    '@hello': {'description': 'Greeting'},
    'count': '{n, plural, =1{1 item} other{{n} items}}',
    '@count': {
      'description': 'Count',
      'placeholders': {
        'n': {'type': 'int'},
      },
    },
  }),
  'app_so.arb': arb('so', {
    'hello': 'Salaan',
    'count': '{n, plural, =1{1 qodob} other{{n} qodob}}',
  }),
  'app_ar.arb': arb('ar', {
    'hello': 'مرحبًا',
    'count': '{n, plural, =1{عنصر واحد} other{{n} عنصر}}',
  }),
};

L10nReport check(
  Map<String, String> files, {
  L10nMode mode = dev,
  Map<String, String> sources = const {},
}) => ArbValidator(mode: mode).validate(files, dartSources: sources);

void main() {
  test('a valid set passes in both modes', () {
    expect(check(validSet()).issues, isEmpty);
    expect(check(validSet(), mode: prod).passed, isTrue);
  });

  test('missing translation key', () {
    final f = validSet()..['app_so.arb'] = arb('so', {'hello': 'Salaan'});
    expect(check(f).has('MISSING_KEY'), isTrue);
    expect(check(f).passed, isFalse);
  });

  test('extra key not in the template (inconsistent structure)', () {
    final f = validSet()
      ..['app_ar.arb'] = arb('ar', {
        'hello': 'مرحبًا',
        'count': '{n, plural, other{{n} عنصر}}',
        'bye': 'وداعًا',
      });
    expect(check(f).has('EXTRA_KEY'), isTrue);
  });

  test('empty translation', () {
    final f = validSet()
      ..['app_so.arb'] = arb('so', {
        'hello': ' ',
        'count': '{n, plural, other{{n} qodob}}',
      });
    expect(check(f).has('EMPTY_TRANSLATION'), isTrue);
  });

  test('inconsistent placeholder variables', () {
    final f = validSet()
      ..['app_so.arb'] = arb('so', {
        'hello': 'Salaan',
        'count': '{m, plural, other{{m} qodob}}',
      });
    expect(check(f).has('PLACEHOLDER_MISMATCH'), isTrue);
  });

  test('invalid JSON file', () {
    final f = validSet()..['app_ar.arb'] = '{"@@locale": "ar",';
    expect(check(f).has('INVALID_ARB_FILE'), isTrue);
  });

  test('@@locale must match the file name', () {
    final f = validSet()
      ..['app_ar.arb'] = arb('en', {
        'hello': 'مرحبًا',
        'count': '{n, plural, other{{n} عنصر}}',
      });
    expect(check(f).has('LOCALE_MISMATCH'), isTrue);
  });

  test('unsupported locale identifier', () {
    final f = validSet()..['app_fr.arb'] = arb('fr', {'hello': 'Bonjour'});
    expect(check(f).has('UNSUPPORTED_LOCALE'), isTrue);
  });

  test('missing required locale file', () {
    final f = validSet()..remove('app_so.arb');
    expect(check(f).has('MISSING_LOCALE_FILE'), isTrue);
  });

  test('unbalanced ICU braces', () {
    final f = validSet()
      ..['app_so.arb'] = arb('so', {
        'hello': 'Salaan',
        'count': '{n, plural, other{{n} qodob}',
      });
    expect(check(f).has('ICU_SYNTAX'), isTrue);
  });

  test('placeholder used but not declared in the template', () {
    final f = validSet()
      ..['app_en.arb'] = arb('en', {
        'hello': 'Hello {name}',
        '@hello': {'description': 'Greeting'},
        'count': '{n, plural, other{{n} items}}',
        '@count': {
          'description': 'Count',
          'placeholders': {
            'n': {'type': 'int'},
          },
        },
      });
    expect(check(f).has('UNDECLARED_PLACEHOLDER'), isTrue);
  });

  test('untranslated value: warning in dev, error in production', () {
    final f = validSet()
      ..['app_so.arb'] = arb('so', {
        'hello': 'Hello',
        'count': '{n, plural, other{{n} qodob}}',
      });
    expect(check(f).passed, isTrue);
    expect(check(f).has('UNTRANSLATED'), isTrue);
    expect(check(f, mode: prod).passed, isFalse);
  });

  group('source scan', () {
    test('hard-coded user-facing text is flagged', () {
      final r = check(
        validSet(),
        sources: {'lib/a.dart': "Text('Hello there')\nTooltip(message: 'x')"},
      );
      expect(r.has('HARDCODED_STRING'), isTrue);
      expect(
        check(
          validSet(),
          mode: prod,
          sources: {'lib/a.dart': "title: 'Settings',"},
        ).passed,
        isFalse,
      );
    });

    test(
      'interpolation-only literals, l10n-ignore and dev files are allowed',
      () {
        final r = check(
          validSet(),
          sources: {
            'lib/a.dart':
                "Text('•  \$source')\n// l10n-ignore: dev\ntitle: 'Debug',",
            'lib/features/dev_showcase/x.dart': "Text('Sample')",
            'lib/core/localization/generated/x.dart': "Text('Generated')",
            'lib/b.dart': 'l.hello; l.count(1);',
          },
        );
        expect(r.has('HARDCODED_STRING'), isFalse, reason: r.issues.join('\n'));
      },
    );

    test('unused keys are reported as warnings', () {
      final r = check(validSet(), sources: {'lib/a.dart': 'l.hello;'});
      expect(r.has('UNUSED_KEY'), isTrue);
      expect(r.passed, isTrue);
    });
  });

  group('the real ARB files and sources', () {
    Map<String, String> files() => {
      for (final f in Directory(
        'lib/core/localization/arb',
      ).listSync().whereType<File>())
        f.uri.pathSegments.last: f.readAsStringSync(),
    };
    Map<String, String> sources() => {
      for (final f in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart'))
          f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
    };

    test('all three languages are complete and consistent (production)', () {
      final r = ArbValidator(mode: prod)
          .validate(files(), dartSources: sources());
      expect(r.issues, isEmpty, reason: r.issues.join('\n'));
    });

    test('Somali and Arabic each translate every key', () {
      final en = jsonDecode(files()['app_en.arb']!) as Map<String, Object?>;
      final keys = en.keys.where((k) => !k.startsWith('@')).toSet();
      for (final code in ['so', 'ar']) {
        final m = jsonDecode(files()['app_$code.arb']!) as Map<String, Object?>;
        expect(
          m.keys.where((k) => !k.startsWith('@')).toSet(),
          keys,
          reason: code,
        );
      }
      expect(keys.length, greaterThan(80));
    });
  });
}
