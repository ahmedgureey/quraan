// Renders the Phase 24 screens with the real fonts, for visual review.
//
//   flutter test tool/screenshots/capture_user_features_test.dart --update-goldens
//
// Output: docs/screenshots/phase24/. The note is placeholder text.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';

import '../../test/helpers/test_app.dart';
import 'real_fonts.dart';

void main() {
  setUpAll(loadRealFonts);

  for (final (lang, theme, note) in [
    ('so', 'light', 'Qoraal tijaabo ah oo ku saabsan suuraddan.'),
    ('ar', 'dark', 'ملاحظة تجريبية عن هذه السورة.'),
  ]) {
    testWidgets('$lang $theme library, note, details', (t) async {
      Future<void> shot(String name) async {
        await t.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            '../../docs/screenshots/phase24/${lang}_${theme}_$name.png',
          ),
        );
      }

      Future<void> tap(String key) async {
        await t.ensureVisible(find.byKey(ValueKey(key)));
        await t.pumpAndSettle();
        await t.tap(find.byKey(ValueKey(key)));
        await t.pumpAndSettle();
      }

      t.view.devicePixelRatio = 1.5;
      t.view.physicalSize = const Size(393 * 1.5, 852 * 1.5);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        await buildTestApp(
          prefs: {
            PrefKeys.languageCode: lang,
            PrefKeys.themeMode: theme,
            PrefKeys.favorites: ['002', '018', '036'],
            PrefKeys.bookmarks: ['002'],
            PrefKeys.recents: ['018', '002'],
            PrefKeys.note('112'): note,
          },
        ),
      );
      await settle(t);
      await tap('open-library');
      await shot('1_favorites');
      await tap('tab-recents');
      await shot('2_recents');
      await tap('tab-notes');
      await shot('3_notes');
      await tap('note-112');
      await shot('4_note_editor');
      await tapBack(t);
      await t.pumpAndSettle();
      await tapBack(t);
      await t.pumpAndSettle();
      await openSurah(t, 112);
      await scrollTo(t, find.byKey(const ValueKey('surah-next')));
      await shot('5_details_end');
      await tap('surah-menu');
      await tap('menu-share');
      await shot('6_share_not_approved');
    });
  }
}
