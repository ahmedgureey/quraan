import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/widgets/brand_mark.dart';
import 'package:hanuunkaquraanka/core/widgets/language_option_tile.dart';
import 'package:hanuunkaquraanka/features/splash/splash_screen.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('first run shows only the logo, the name and a short line, then '
      'the list opens by itself', (tester) async {
    setScreenSize(tester, kIphonePro);
    await tester.pumpWidget(await buildTestApp());
    await settle(tester);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(BrandMark), findsOneWidget);
    expect(find.byType(Text), findsNWidgets(2));
    expect(find.text('Hanuunka Quraanka'), findsOneWidget);
    expect(find.text('Key teachings of the 114 Surahs'), findsOneWidget);
    expect(find.byType(LanguageOptionTile), findsNothing);
    expect(find.bySubtype<ButtonStyleButton>(), findsNothing);

    await tester.pump(SplashScreen.firstRunTime);
    await settle(tester);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byKey(const ValueKey('surah-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Back from home must not return to the welcome.
    expect(Navigator.of(tester.element(find.text('Surahs'))).canPop(), isFalse);
  });

  testWidgets('later runs do not wait', (tester) async {
    setScreenSize(tester, kIphonePro);
    await tester.pumpWidget(
      await buildTestApp(prefs: {PrefKeys.languageCode: 'en'}),
    );
    await settle(tester);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Surahs'), findsOneWidget);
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
