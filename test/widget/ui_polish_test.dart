import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/app_buttons.dart';
import 'package:hanuunkaquraanka/core/widgets/teaching_item.dart';

import '../helpers/test_app.dart';

/// Phase 17: visual fixes found in the UI audit (UI_UX_AUDIT_REPORT.md).
void main() {
  Map<String, Object> prefs(String lang, [String theme = 'light']) => {
    PrefKeys.languageCode: lang,
    PrefKeys.themeMode: theme,
  };

  double baselineY(WidgetTester tester, Finder text) {
    final box = tester.renderObject<RenderBox>(text);
    // Baselines may only be read during layout; this flag allows a read of
    // the already laid-out value from a test.
    RenderObject.debugCheckingIntrinsics = true;
    try {
      final distance = box.getDistanceToBaseline(TextBaseline.alphabetic)!;
      return box.localToGlobal(Offset(0, distance)).dy;
    } finally {
      RenderObject.debugCheckingIntrinsics = false;
    }
  }

  for (final lang in AppLanguage.values) {
    testWidgets('teaching number sits on the title baseline (${lang.code})', (
      tester,
    ) async {
      await launchApp(tester, prefs: prefs(lang.code));
      await openSurah(tester, 1);
      await scrollTo(tester, find.byType(TeachingItem));
      final item = find.byType(TeachingItem).first;
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      final index = find.descendant(of: item, matching: find.text('1.'));
      final title = find
          .descendant(of: item, matching: find.byType(RichText))
          .at(1); // after the index
      expect(baselineY(tester, index), closeTo(baselineY(tester, title), 1.0));
    });
  }

  testWidgets('Details shows the name in the app bar only after scrolling', (
    tester,
  ) async {
    await launchApp(tester, prefs: prefs('en'));
    await openSurah(tester, 2);
    final inAppBar = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Al-Baqarah'),
    );
    expect(inAppBar, findsNothing);
    expect(find.text('Al-Baqarah'), findsOneWidget); // the header

    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(inAppBar, findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(inAppBar, findsNothing);
  });

  for (final (lang, dir) in [
    ('en', TextDirection.ltr),
    ('ar', TextDirection.rtl),
  ]) {
    testWidgets('Next uses the shared button, arrow on the end side ($lang)', (
      tester,
    ) async {
      await launchApp(tester, prefs: prefs(lang, 'dark'));
      await openSurah(tester, 2);
      final next = find.byKey(const ValueKey('surah-next'));
      await tester.scrollUntilVisible(next, 400);
      await tester.pumpAndSettle();
      expect(tester.widget(next), isA<AppSecondaryButton>());
      final iconX = tester
          .getCenter(
            find.descendant(of: next, matching: find.byIcon(AppIcons.next)),
          )
          .dx;
      final labelX = tester
          .getCenter(find.descendant(of: next, matching: find.byType(Text)))
          .dx;
      expect(
        dir == TextDirection.ltr ? iconX > labelX : iconX < labelX,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
