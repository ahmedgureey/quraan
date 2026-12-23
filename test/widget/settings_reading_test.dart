import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/core/widgets/app_top_bar.dart';
import 'package:hanuunkaquraanka/data/services/contact_service.dart';
import 'package:hanuunkaquraanka/features/settings/settings_screen.dart';
import 'package:hanuunkaquraanka/features/surah_details/surah_details_screen.dart';
import 'package:hanuunkaquraanka/features/surah_list/surah_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// Phase 16: settings, persistence across restarts and the reading size.
void main() {
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip(RegExp('Settings|Dejinta|الإعدادات')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  /// Simulates closing and reopening the app with what was saved.
  Future<void> restart(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = {for (final k in prefs.getKeys()) k: prefs.get(k)!};
    await tester.pumpWidget(const SizedBox());
    await launchApp(tester, prefs: saved);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.scrollUntilVisible(f, 200);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  double scaleAt(WidgetTester tester, Finder f) =>
      MediaQuery.textScalerOf(tester.element(f)).scale(10) / 10;

  TextDirection dir(WidgetTester tester, Type t) =>
      Directionality.of(tester.element(find.byType(t)));

  testWidgets('language: switches the whole UI, RTL for Arabic, persists', (
    tester,
  ) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'en'});
    await openSettings(tester);
    expect(dir(tester, SettingsScreen), TextDirection.ltr);

    await tapKey(tester, 'settings-language-ar');
    expect(find.text('الإعدادات'), findsOneWidget); // screen title
    expect(find.bySemanticsLabel('المظهر'), findsOneWidget); // section label
    expect(dir(tester, SettingsScreen), TextDirection.rtl);

    await tapKey(tester, 'settings-language-so');
    expect(find.text('Dejinta'), findsOneWidget);
    expect(dir(tester, SettingsScreen), TextDirection.ltr);

    await tapKey(tester, 'settings-language-ar');
    await restart(tester);
    expect(find.text('السور'), findsOneWidget);
    expect(dir(tester, SurahListScreen), TextDirection.rtl);
  });

  testWidgets('theme: light and dark apply, persist and keep the language', (
    tester,
  ) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'so'});
    await openSettings(tester);
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness;

    await tapKey(tester, 'theme-dark');
    expect(brightness(), Brightness.dark);
    await tapKey(tester, 'theme-light');
    expect(brightness(), Brightness.light);
    await tapKey(tester, 'theme-dark');

    await restart(tester);
    expect(
      Theme.of(tester.element(find.byType(SurahListScreen))).brightness,
      Brightness.dark,
    );
    expect(find.text('Suuradaha'), findsOneWidget); // language unchanged
  });

  testWidgets('theme: System default follows the device', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await launchApp(
      tester,
      prefs: {PrefKeys.languageCode: 'en', PrefKeys.themeMode: 'system'},
    );
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(SurahListScreen))).brightness;
    expect(brightness(), Brightness.dark);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
  });

  testWidgets('text size: buttons change it, preview follows, persists', (
    tester,
  ) async {
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'en'});
    await openSettings(tester);
    final preview = find.descendant(
      of: find.byKey(const ValueKey('text-size-preview')),
      matching: find.byType(Text),
    );
    expect(scaleAt(tester, preview), closeTo(1.0, 1e-9));

    await tapKey(tester, 'text-size-increase');
    await tapKey(tester, 'text-size-increase');
    expect(scaleAt(tester, preview), closeTo(1.3, 1e-9));
    expect(find.text('130%'), findsOneWidget);
    // Only the preview grows; the Settings UI itself keeps its size.
    expect(scaleAt(tester, find.text('Text size')), closeTo(1.0, 1e-9));

    await tapKey(tester, 'text-size-decrease');
    expect(scaleAt(tester, preview), closeTo(1.15, 1e-9));

    await restart(tester);
    await openSettings(tester);
    expect(find.text('115%'), findsOneWidget);
  });

  testWidgets('reading size applies to Surah content, not navigation', (
    tester,
  ) async {
    await launchApp(
      tester,
      prefs: {PrefKeys.languageCode: 'en', PrefKeys.textScale: 1.6},
    );
    // The list (navigation) keeps the OS scale.
    expect(scaleAt(tester, find.byType(SurahListScreen)), closeTo(1.0, 1e-9));
    await openSurah(tester, 1);
    final content = find.descendant(
      of: find.byKey(const ValueKey('reading-content')),
      matching: find.byType(Column),
    );
    expect(scaleAt(tester, content.first), closeTo(1.6, 1e-9));
    expect(scaleAt(tester, find.byType(AppTopBar)), closeTo(1.0, 1e-9));
    expect(tester.takeException(), isNull);
  });

  testWidgets('OS text scale and reading size combine, clamped at 2.0', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await launchApp(
      tester,
      prefs: {PrefKeys.languageCode: 'ar', PrefKeys.textScale: 1.6},
      size: kSmallAndroid,
    );
    // Navigation UI follows the OS scale only.
    expect(scaleAt(tester, find.byType(SurahListScreen)), closeTo(1.5, 1e-9));
    await openSurah(tester, 2);
    final content = find.descendant(
      of: find.byKey(const ValueKey('reading-content')),
      matching: find.byType(Column),
    );
    expect(scaleAt(tester, content.first), closeTo(2.0, 1e-9));
    expect(dir(tester, SurahDetailsScreen), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset: Cancel keeps settings; Reset restores defaults', (
    tester,
  ) async {
    await launchApp(
      tester,
      prefs: {
        PrefKeys.languageCode: 'en',
        PrefKeys.themeMode: 'dark',
        PrefKeys.textScale: 1.45,
      },
    );
    await openSettings(tester);
    await tapKey(tester, 'settings-reset');
    expect(find.text('Reset settings?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('145%'), findsOneWidget);

    await tapKey(tester, 'settings-reset');
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('145%'), findsNothing);
    expect(find.text('100%'), findsNWidgets(2)); // text size, line spacing
    expect(find.text('Settings'), findsOneWidget); // still English

    await restart(tester);
    expect(
      Theme.of(tester.element(find.byType(SurahListScreen))).brightness,
      Brightness.light, // test device default
    );
    expect(find.text('Surahs'), findsOneWidget);
  });

  for (final lang in AppLanguage.values) {
    for (final size in [kSmallAndroid, kIphonePro]) {
      testWidgets('Settings fits ${lang.code} at ${size.width.toInt()}dp, '
          'OS text 2.0, dark', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await launchApp(
          tester,
          size: size,
          prefs: {
            PrefKeys.languageCode: lang.code,
            PrefKeys.themeMode: 'dark',
            PrefKeys.textScale: 1.6,
          },
        );
        await openSettings(tester);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('settings-reset')),
          200,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('contact: a tap opens WhatsApp or the email app, no copy icon', (
    tester,
  ) async {
    final opened = <(String, Object?)>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(ContactService.channel, (call) async {
      opened.add((call.method, call.arguments));
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(ContactService.channel, null),
    );
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'en'});
    await openSettings(tester);
    expect(find.text('0612341376'), findsOneWidget);
    expect(find.text('ahmedgureey2018@gmail.com'), findsOneWidget);
    expect(find.byIcon(AppIcons.copy), findsNothing);
    await tapKey(tester, 'contact-whatsapp');
    await tapKey(tester, 'contact-email');
    expect(opened, [
      ('whatsapp', '252612341376'),
      ('email', 'ahmedgureey2018@gmail.com'),
    ]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('contact: without such an app it is copied, and says so', (
    tester,
  ) async {
    final copied = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      ContactService.channel,
      (_) async => throw PlatformException(code: 'no_app'),
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(ContactService.channel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
    await launchApp(tester, prefs: {PrefKeys.languageCode: 'en'});
    await openSettings(tester);
    await tapKey(tester, 'contact-whatsapp');
    expect(copied, ['0612341376']);
    expect(find.textContaining('it was copied'), findsOneWidget);
  });
}
