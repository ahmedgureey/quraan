import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/localization/app_locales.dart';

void main() {
  test('supports exactly so, ar, en', () {
    expect(AppLocales.supported.map((l) => l.languageCode), ['so', 'ar', 'en']);
  });

  test('picks the first supported device language, ignoring region', () {
    expect(AppLocales.resolve([const Locale('ar', 'EG')]), AppLanguage.ar);
    expect(AppLocales.resolve([const Locale('en', 'GB')]), AppLanguage.en);
    expect(AppLocales.resolve([const Locale('so', 'SO')]), AppLanguage.so);
    expect(
      AppLocales.resolve([
        const Locale('fr'),
        const Locale('ar'),
        const Locale('en'),
      ]),
      AppLanguage.ar,
    );
  });

  test('unsupported or missing device locales fall back to Somali (D-05)', () {
    expect(
      AppLocales.resolve([const Locale('fr'), const Locale('de')]),
      AppLanguage.so,
    );
    expect(AppLocales.resolve(const []), AppLanguage.so);
    expect(AppLocales.resolve(null), AppLanguage.so);
  });

  test('only Arabic is right-to-left', () {
    expect(AppLanguage.ar.isRtl, isTrue);
    expect(AppLanguage.so.isRtl, isFalse);
    expect(AppLanguage.en.isRtl, isFalse);
  });

  test('unknown codes are rejected', () {
    expect(AppLanguage.fromCode('xx'), isNull);
    expect(AppLanguage.fromCode(null), isNull);
    expect(AppLanguage.fromCode('AR'), isNull);
  });
}
