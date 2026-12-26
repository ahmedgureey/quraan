import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/theme/app_typography.dart';
import 'package:hanuunkaquraanka/features/topics/topic_grid.dart';

import '../helpers/test_app.dart';

/// No word of a topic name is split on a 360 dp phone, with the real fonts
/// ("Walaalnimada" and "Dhawrsanaanta" were).
void main() {
  setUpAll(() async {
    for (final (family, file) in [
      (AppFonts.latin, 'Inter-SemiBold'),
      (AppFonts.arabicUi, 'NotoSansArabic-SemiBold'),
    ]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
  });

  for (final language in AppLanguage.values) {
    testWidgets('every word fits: ${language.code}', (t) async {
      await launchApp(
        t,
        prefs: {PrefKeys.languageCode: language.code},
        size: const Size(360, 740),
      );
      await t.tap(find.byIcon(AppIcons.search).first);
      await settle(t);
      expect(
        t.getRect(find.byKey(const ValueKey('topic-tawhid'))).top,
        t.getRect(find.byKey(const ValueKey('topic-prayer'))).top,
      );
      final names = t.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(TopicGrid),
          matching: find.byType(RichText),
        ),
      );
      expect(names.length, greaterThan(25));
      for (final p in names) {
        expect(
          p.getMinIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(p.size.width),
          reason: p.text.toPlainText(),
        );
      }
    });
  }
}
