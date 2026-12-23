import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';

import '../../tool/screenshots/real_fonts.dart';
import '../helpers/test_app.dart';

/// Settings is one page (owner's request, 2026-12-23). Measured with the
/// app's own fonts: the test font is far wider and would wrap every label.
void main() {
  setUpAll(loadRealFonts);

  // 360x800 and, for Arabic with its taller lines, 412x915; less a status
  // bar of 24 and a gesture bar of 24.
  for (final (lang, size) in const [
    (AppLanguage.so, Size(360, 752)),
    (AppLanguage.en, Size(360, 752)),
    (AppLanguage.ar, Size(412, 867)),
  ]) {
    testWidgets('no scrolling on a common phone: ${lang.code}', (t) async {
      await launchApp(t, size: size, prefs: {PrefKeys.languageCode: lang.code});
      await t.tap(find.byIcon(AppIcons.settings).first);
      await t.pumpAndSettle();
      final position = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      // Debug builds have one more row, for developers only.
      final devRow = t.getSize(
        find.byKey(
          const ValueKey('settings-design-showcase'),
          skipOffstage: false,
        ),
      );
      expect(position.maxScrollExtent, lessThanOrEqualTo(devRow.height));
    });
  }
}
