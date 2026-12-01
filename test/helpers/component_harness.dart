import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/localization/generated/app_localizations.dart';
import 'package:hanuunkaquraanka/core/localization/somali_fallback_localizations.dart';
import 'package:hanuunkaquraanka/core/theme/app_theme.dart';

/// Every combination the design system must survive.
const List<Brightness> kBrightnesses = Brightness.values;
const List<double> kStressScales = [1.0, 2.0];

/// Pumps [child] inside the real theme + localizations, at a given phone
/// width and text scale, inside a scroll view (as screens use).
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  AppLanguage language = AppLanguage.en,
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
  double width = 360,
  double height = 800,
  bool scrollable = true,
  // Set false for widgets with endless animations (e.g. spinners).
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: brightness == Brightness.light
          ? AppTheme.light(language)
          : AppTheme.dark(language),
      locale: language.locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...somaliFallbackDelegates,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(
        body: scrollable ? SingleChildScrollView(child: child) : child,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// Runs [build] in every language × brightness × stress scale at the
/// narrowest supported width, failing on any layout overflow.
Future<void> expectNoOverflowEverywhere(
  WidgetTester tester,
  Widget Function() build, {
  double width = 320,
}) async {
  for (final language in AppLanguage.values) {
    for (final brightness in kBrightnesses) {
      for (final scale in kStressScales) {
        await pumpComponent(
          tester,
          build(),
          language: language,
          brightness: brightness,
          textScale: scale,
          width: width,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'overflow in ${language.code}/${brightness.name}/${scale}x',
        );
      }
    }
  }
}
