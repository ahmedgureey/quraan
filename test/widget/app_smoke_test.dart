import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/widgets/brand_mark.dart';
import 'package:hanuunkaquraanka/features/splash/splash_screen.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('splash shows the brand, then first launch goes to language', (
    tester,
  ) async {
    setScreenSize(tester, kIphonePro);
    await tester.pumpWidget(await buildTestApp());
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(BrandMark), findsOneWidget);

    await settle(tester);
    expect(find.byType(SplashScreen), findsNothing);
    // Welcome heading + three native language names.
    expect(find.text('Af-Soomaali'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('choosing a language previews it and continues to home', (
    tester,
  ) async {
    await launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-confirm')));
    await settle(tester);
    expect(find.text('Surahs'), findsOneWidget);
    expect(find.byKey(const ValueKey('surah-1')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Back from home must not return to the language screen.
    expect(Navigator.of(tester.element(find.text('Surahs'))).canPop(), isFalse);
  });

  testWidgets('returning Arabic user goes straight to home in RTL', (
    tester,
  ) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'ar'});
    expect(find.text('السور'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('السور'))),
      TextDirection.rtl,
    );
  });

  testWidgets('Somali works via fallback framework localizations', (
    tester,
  ) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'so'});
    final context = tester.element(find.text('Suuradaha'));
    expect(Directionality.of(context), TextDirection.ltr);
    expect(MaterialLocalizations.of(context), isNotNull);
    expect(find.text('Al-Faatixah'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
