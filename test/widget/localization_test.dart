import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/localization/generated/app_localizations.dart';
import 'package:hanuunkaquraanka/core/widgets/locale_tagged.dart';
import 'package:hanuunkaquraanka/features/about/about_screen.dart';
import 'package:hanuunkaquraanka/features/language/language_screen.dart';
import 'package:hanuunkaquraanka/features/search/search_screen.dart';
import 'package:hanuunkaquraanka/features/settings/settings_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

TextDirection dirOf(WidgetTester tester, Type screen) =>
    Directionality.of(tester.element(find.byType(screen)));

void main() {
  group('first launch and persistence', () {
    testWidgets('device language (ar-EG) is preselected and previewed in RTL', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [Locale('ar', 'EG')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await launchApp(tester);
      expect(find.byType(LanguageScreen), findsOneWidget);
      expect(find.text('مرحبًا بك'), findsOneWidget);
      expect(dirOf(tester, LanguageScreen), TextDirection.rtl);
    });

    testWidgets('unsupported device language falls back to Somali', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await launchApp(tester);
      expect(find.text('Soo dhawoow'), findsOneWidget);
      expect(dirOf(tester, LanguageScreen), TextDirection.ltr);
    });

    testWidgets('choice is saved and restored after a restart', (tester) async {
      await launchApp(tester);
      await tester.tap(find.byKey(const ValueKey('language-en')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-confirm')));
      await settle(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(PrefKeys.languageCode), 'en');

      // Simulated restart with the stored preferences: no language screen.
      await tester.pumpWidget(const SizedBox());
      await launchApp(tester, prefs: {PrefKeys.languageCode: 'en'});
      expect(find.byType(LanguageScreen), findsNothing);
      expect(find.text('Surahs'), findsOneWidget);
    });

    testWidgets('an invalid stored language is treated as a first launch', (
      tester,
    ) async {
      await launchApp(tester, prefs: {PrefKeys.languageCode: 'xx'});
      expect(find.byType(LanguageScreen), findsOneWidget);
    });
  });

  group('switching language in Settings', () {
    testWidgets('applies immediately, keeps the screen and other settings', (
      tester,
    ) async {
      await launchApp(
        tester,
        prefs: {
          PrefKeys.languageCode: 'so',
          PrefKeys.themeMode: 'dark',
          PrefKeys.textScale: 1.3,
        },
      );
      await tester.tap(find.byTooltip('Dejinta'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-language-ar')));
      await tester.pumpAndSettle();

      // Same screen, now Arabic and RTL; dark theme and text size kept.
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(dirOf(tester, SettingsScreen), TextDirection.rtl);
      final context = tester.element(find.byType(SettingsScreen));
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(find.text('130%'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(PrefKeys.languageCode), 'ar');
      expect(prefs.getString(PrefKeys.themeMode), 'dark');

      // The list underneath was rebuilt in Arabic too.
      await tapBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('السور'), findsOneWidget);
      expect(dirOf(tester, SurahListScreen), TextDirection.rtl);
    });
  });

  group('Surah names per language', () {
    Future<void> openList(WidgetTester tester, String code) =>
        launchApp(tester, prefs: {PrefKeys.languageCode: code});

    testWidgets('Somali: Somali name + Arabic name', (tester) async {
      await openList(tester, 'so');
      expect(find.text('Aali-Cimraan'), findsOneWidget);
      expect(find.text('آل عمران'), findsOneWidget);
    });

    testWidgets('English: English name + Arabic name', (tester) async {
      await openList(tester, 'en');
      expect(find.text("Ali 'Imran"), findsOneWidget);
      expect(find.text('آل عمران'), findsOneWidget);
    });

    testWidgets('Arabic: Arabic name once, no duplicate', (tester) async {
      await openList(tester, 'ar');
      expect(find.text('آل عمران'), findsOneWidget);
      expect(find.text("Ali 'Imran"), findsNothing);
      expect(find.text('Aali-Cimraan'), findsNothing);
    });

    testWidgets('Arabic names are tagged for screen readers in LTR UIs', (
      tester,
    ) async {
      await openList(tester, 'so');
      final tagged = tester.widgetList<LocaleTagged>(find.byType(LocaleTagged));
      expect(
        tagged.any(
          (t) => t.text == 'آل عمران' && t.locale == const Locale('ar'),
        ),
        isTrue,
      );
    });
  });

  testWidgets('search finds English names from the Arabic interface', (
    tester,
  ) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'ar'});
    await tester.tap(find.byTooltip('البحث'));
    await tester.pumpAndSettle();
    expect(dirOf(tester, SearchScreen), TextDirection.rtl);
    for (final (q, n) in [
      ('Al-Falaq', 113),
      ('Aali-Cimraan', 3),
      ('الناس', 114),
    ]) {
      await tester.enterText(find.byType(TextField), q);
      await tester.pump();
      expect(find.byKey(ValueKey('result-$n')), findsOneWidget, reason: q);
    }
  });

  group('every screen in every language', () {
    for (final language in AppLanguage.values) {
      testWidgets(
        '${language.code}: direction and no strings from other languages',
        (tester) async {
          await launchApp(
            tester,
            prefs: {PrefKeys.languageCode: language.code},
          );
          final expected = language.isRtl
              ? TextDirection.rtl
              : TextDirection.ltr;
          final l10n = AppLocalizations.of(
            tester.element(find.byType(SurahListScreen)),
          );
          final others = [
            for (final other in AppLanguage.values)
              if (other != language) lookupAppLocalizations(other.locale),
          ];

          void expectOnlyOwnLanguage(String screen) {
            for (final o in others) {
              for (final s in [
                o.settingsTitle,
                o.searchTitle,
                o.surahListTitle,
                o.aboutTitle,
                o.sectionOverview,
                o.settingsTheme,
              ]) {
                if (s == l10n.settingsTitle) continue;
                expect(
                  find.text(s),
                  findsNothing,
                  reason: '$screen shows "$s"',
                );
              }
            }
          }

          expect(dirOf(tester, SurahListScreen), expected);
          expectOnlyOwnLanguage('list');

          await openSurah(tester, 2);
          expect(dirOf(tester, SurahDetailsScreen), expected);
          expect(find.text(l10n.sectionOverview), findsOneWidget);
          expectOnlyOwnLanguage('details');
          await tapBack(tester);
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip(l10n.searchTitle));
          await tester.pumpAndSettle();
          expect(dirOf(tester, SearchScreen), expected);
          expect(find.text(l10n.searchInitialTitle), findsOneWidget);
          await tapBack(tester);
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip(l10n.settingsTitle));
          await tester.pumpAndSettle();
          expect(dirOf(tester, SettingsScreen), expected);
          expectOnlyOwnLanguage('settings');
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('settings-about')),
            300,
          );
          await tester.ensureVisible(
            find.byKey(const ValueKey('settings-about')),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('settings-about')));
          await tester.pumpAndSettle();
          expect(dirOf(tester, AboutScreen), expected);
          expect(find.text(l10n.aboutPurposeTitle), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
