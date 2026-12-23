import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_theme.dart';
import 'package:hanuunkaquraanka/core/theme/app_typography.dart';

/// Fonts must be bundled locally and load with no network access.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const families = {
    AppFonts.latin: [
      'assets/fonts/Inter-Regular.ttf',
      'assets/fonts/Inter-Medium.ttf',
      'assets/fonts/Inter-SemiBold.ttf',
    ],
    AppFonts.arabicUi: [
      'assets/fonts/NotoSansArabic-Regular.ttf',
      'assets/fonts/NotoSansArabic-Medium.ttf',
      'assets/fonts/NotoSansArabic-SemiBold.ttf',
    ],
    AppFonts.arabicReading: [
      'assets/fonts/NotoNaskhArabic-Regular.ttf',
      'assets/fonts/NotoNaskhArabic-SemiBold.ttf',
    ],
  };

  for (final entry in families.entries) {
    test('${entry.key} loads from the local asset bundle', () async {
      final loader = FontLoader('${entry.key}-test');
      for (final path in entry.value) {
        final data = await rootBundle.load(path);
        // TrueType signature 0x00010000.
        expect(data.getUint32(0), 0x00010000, reason: path);
        loader.addFont(Future.value(data));
      }
      await loader.load();
    });
  }

  test('font licenses are bundled', () async {
    for (final path in [
      'assets/fonts/licenses/Inter-OFL.txt',
      'assets/fonts/licenses/Noto-OFL.txt',
      'assets/fonts/licenses/Amiri-OFL.txt',
      'assets/fonts/licenses/ScheherazadeNew-OFL.txt',
    ]) {
      final text = await rootBundle.loadString(path);
      expect(text, contains('Open Font License'), reason: path);
    }
  });

  test('no runtime font-download package is used', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('google_fonts')));
  });

  test('themes use Inter for so/en and Noto Arabic for ar', () {
    for (final lang in [AppLanguage.so, AppLanguage.en]) {
      final t = AppTheme.light(lang).extension<AppTypography>()!;
      expect(t.body.fontFamily, AppFonts.latin);
      expect(t.pageTitle.fontFamily, AppFonts.latin);
      expect(t.surahNameArabic.fontFamily, AppFonts.arabicReading);
    }
    final ar = AppTheme.dark(AppLanguage.ar).extension<AppTypography>()!;
    expect(ar.body.fontFamily, AppFonts.arabicReading);
    expect(ar.pageTitle.fontFamily, AppFonts.arabicUi);
    // Arabic reading text needs taller lines than Latin.
    final en = AppTheme.dark(AppLanguage.en).extension<AppTypography>()!;
    expect(ar.body.height!, greaterThan(en.body.height!));
  });
}
