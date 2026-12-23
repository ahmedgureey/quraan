import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_theme.dart';
import 'package:hanuunkaquraanka/core/theme/app_typography.dart';

/// Phase 25: every selectable Arabic font covers the characters the app
/// needs, joins letters and places vowel marks (ARABIC_FONT_AUDIT.md).
/// The sample words here are neutral; none is a verse.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const files = {
    ArabicFont.naskh: ['NotoNaskhArabic-Regular', 'NotoNaskhArabic-SemiBold'],
    ArabicFont.amiri: ['Amiri-Regular', 'Amiri-Bold'],
    ArabicFont.scheherazade: [
      'ScheherazadeNew-Regular',
      'ScheherazadeNew-SemiBold',
    ],
    ArabicFont.sans: [
      'NotoSansArabic-Regular',
      'NotoSansArabic-Medium',
      'NotoSansArabic-SemiBold',
    ],
  };
  ByteData bytes(String name) =>
      ByteData.sublistView(File('assets/fonts/$name.ttf').readAsBytesSync());

  /// Every Arabic character in the bundled content and the Arabic UI.
  Set<int> usedCharacters() {
    final used = <int>{};
    void walk(Object? o) {
      if (o is Map) o.values.forEach(walk);
      if (o is List) o.forEach(walk);
      if (o is String) {
        used.addAll(o.runes.where((c) => c >= 0x600 && c <= 0x6FF));
      }
    }

    for (final f in Directory(
      'assets/data',
    ).listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.json')) walk(jsonDecode(f.readAsStringSync()));
    }
    walk(
      jsonDecode(
        File('lib/core/localization/arb/app_ar.arb').readAsStringSync(),
      ),
    );
    return used;
  }

  /// Letters, all vowel marks (fathatan … sukun), dagger alef, tatweel,
  /// alef wasla, punctuation and Arabic-Indic digits.
  final required = {
    for (var c = 0x621; c <= 0x63A; c++) c,
    for (var c = 0x640; c <= 0x652; c++) c,
    0x670,
    0x671,
    0x60C,
    0x61B,
    0x61F,
    for (var c = 0x660; c <= 0x669; c++) c,
  };

  setUpAll(() async {
    for (final e in files.entries) {
      final loader = FontLoader(e.key.family);
      for (final n in e.value) {
        loader.addFont(Future.value(bytes(n)));
      }
      await loader.load();
    }
  });

  double width(ArabicFont font, String text, [FontWeight? weight]) {
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: font.family,
          fontSize: 100,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    addTearDown(p.dispose);
    return p.width;
  }

  test('every font in the list is audited here', () {
    expect(files.keys, containsAll(ArabicFont.values));
    expect(usedCharacters().length, greaterThan(35));
  });

  for (final MapEntry(key: font, value: names) in files.entries) {
    group(font.displayName, () {
      for (final name in names) {
        test('$name: characters, shaping tables, licence to embed', () {
          final data = bytes(name);
          final tables = _tables(data);
          final cmap = _characters(data, tables['cmap']!);
          final missing = {
            for (final c in {...required, ...usedCharacters()})
              if (!cmap.contains(c)) c.toRadixString(16),
          };
          expect(missing, isEmpty);
          // Joining forms (initial, medial, final), and marks placed on
          // letters and on other marks (shadda with a vowel).
          expect(
            _features(data, tables['GSUB']!),
            containsAll(['init', 'medi', 'fina', 'rlig']),
          );
          expect(
            _features(data, tables['GPOS']!),
            containsAll(['mark', 'mkmk']),
          );
          // OS/2 fsType 0: installable embedding, no restriction.
          expect(data.getUint16(tables['OS/2']! + 8), 0);
        });
      }

      test('letters join, and vowel marks take no width of their own', () {
        for (final weight in [FontWeight.w400, FontWeight.w600]) {
          // Zero-width non-joiners force the isolated letter forms.
          final joined = width(font, 'ههه', weight);
          final apart = width(font, 'ه\u200cه\u200cه', weight);
          expect((joined - apart).abs(), greaterThan(1), reason: '$weight');
          expect(
            width(font, 'كُتُبٌ', weight),
            closeTo(width(font, 'كتب', weight), 6),
            reason: '$weight',
          );
          // Shadda + vowel stack instead of standing side by side. (A word
          // without lam-meem: Amiri joins those two in a ligature of its own
          // when no mark stands between them.)
          expect(
            width(font, 'مُدَرِّسٌ', weight),
            closeTo(width(font, 'مدرس', weight), 8),
            reason: '$weight',
          );
        }
        // Lam-alef is one shape, narrower than the two letters apart.
        expect(width(font, 'لا'), lessThan(width(font, 'ل\u200cا')));
      });
    });
  }

  test('reading styles: font and line height change reading text only', () {
    final base = AppTheme.light(AppLanguage.ar).extension<AppTypography>()!;
    expect(identical(base.forReading(ArabicFont.naskh, 1), base), isTrue);
    for (final font in ArabicFont.values) {
      for (final step in kLineHeightSteps) {
        final t = base.forReading(font, step);
        for (final (style, original) in [
          (t.body, base.body),
          (t.teaching, base.teaching),
          (t.teachingTitle, base.teachingTitle),
        ]) {
          expect(style.fontFamily, font.family);
          expect(style.height, closeTo(original.height! * step, 1e-9));
        }
        expect(t.surahTitleArabic.fontFamily, font.family);
        expect(t.surahTitleArabic.height, base.surahTitleArabic.height);
        expect(t.label, base.label);
        expect(t.reference, base.reference);
        expect(t.sectionHeading, base.sectionHeading);
      }
    }
    // Somali and English text keeps Inter; only the Arabic name changes.
    final so = AppTheme.dark(AppLanguage.so)
        .extension<AppTypography>()!
        .forReading(ArabicFont.amiri, 1.3);
    expect(so.body.fontFamily, AppFonts.latin);
    expect(so.surahTitleArabic.fontFamily, 'Amiri');
  });

  test('all font files are declared in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final e in files.entries) {
      expect(pubspec, contains('- family: ${e.key.family}'));
      for (final n in e.value) {
        expect(pubspec, contains('asset: assets/fonts/$n.ttf'));
      }
    }
  });
}

String _tag(ByteData d, int at) =>
    String.fromCharCodes([for (var i = 0; i < 4; i++) d.getUint8(at + i)]);

/// Table offsets of a TrueType file.
Map<String, int> _tables(ByteData d) => {
  for (var i = 0; i < d.getUint16(4); i++)
    _tag(d, 12 + i * 16): d.getUint32(12 + i * 16 + 8),
};

/// Feature tags of a GSUB or GPOS table.
Set<String> _features(ByteData d, int table) {
  final list = table + d.getUint16(table + 6);
  return {
    for (var i = 0; i < d.getUint16(list); i++) _tag(d, list + 2 + i * 6),
  };
}

/// Characters below U+10000 that map to a real glyph (cmap format 4 or 12).
Set<int> _characters(ByteData d, int cmap) {
  final result = <int>{};
  for (var i = 0; i < d.getUint16(cmap + 2); i++) {
    final t = cmap + d.getUint32(cmap + 4 + i * 8 + 4);
    switch (d.getUint16(t)) {
      case 4:
        final n = d.getUint16(t + 6) ~/ 2;
        for (var s = 0; s < n; s++) {
          final end = d.getUint16(t + 14 + s * 2);
          final start = d.getUint16(t + 16 + n * 2 + s * 2);
          final delta = d.getUint16(t + 16 + n * 4 + s * 2);
          final at = t + 16 + n * 6 + s * 2;
          final offset = d.getUint16(at);
          for (var c = start; c <= end && c != 0xFFFF; c++) {
            final raw = offset == 0
                ? c
                : d.getUint16(at + offset + (c - start) * 2);
            if (offset != 0 && raw == 0) continue;
            if ((raw + delta) & 0xFFFF != 0) result.add(c);
          }
        }
      case 12:
        for (var g = 0; g < d.getUint32(t + 12); g++) {
          final at = t + 16 + g * 12;
          for (var c = d.getUint32(at); c <= d.getUint32(at + 4); c++) {
            if (d.getUint32(at + 8) + c - d.getUint32(at) != 0) result.add(c);
          }
        }
    }
  }
  return result;
}
