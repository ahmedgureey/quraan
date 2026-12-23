import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/constants/app_constants.dart';
import '../core/localization/app_locales.dart';
import '../core/localization/generated/app_localizations.dart';
import '../core/localization/somali_fallback_localizations.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/text_scale.dart';
import '../core/widgets/reading_text_scale.dart';
import '../data/repositories/surah_repository.dart';
import '../features/library/user_data_controller.dart';
import '../features/settings/settings_controller.dart';
import 'app_scope.dart';
import 'routes.dart';

/// Root widget: wires settings (language, theme, text size) into MaterialApp.
class HanuunkaApp extends StatelessWidget {
  const HanuunkaApp({
    super.key,
    required this.settingsController,
    required this.surahRepository,
    required this.userData,
    this.storageAvailable = true,
    this.remindOnOpen = true,
  });

  final SettingsController settingsController;
  final SurahRepository surahRepository;
  final UserDataController userData;

  /// See [AppScope.storageAvailable].
  final bool storageAvailable;

  /// See [AppScope.remindOnOpen].
  final bool remindOnOpen;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settingsController: settingsController,
      surahRepository: surahRepository,
      userData: userData,
      storageAvailable: storageAvailable,
      remindOnOpen: remindOnOpen,
      child: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          final settings = settingsController.settings;
          // Fonts depend on language; before first selection use the
          // language the locale resolution below will pick.
          final themeLanguage =
              settings.language ??
              AppLocales.resolve(
                WidgetsBinding.instance.platformDispatcher.locales,
              );
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(themeLanguage),
            darkTheme: AppTheme.dark(themeLanguage),
            themeMode: settings.themeMode,
            // null on first launch: resolved from the device locale below.
            locale: settings.language?.locale,
            supportedLocales: AppLocales.supported,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...somaliFallbackDelegates,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            // First run only (no saved language): the first supported device
            // language, in the user's order of preference.
            localeListResolutionCallback: (deviceLocales, _) =>
                AppLocales.resolve(deviceLocales).locale,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              // UI text follows the OS scale (clamped); the in-app reading
              // size applies only to reading content (ReadingTextScale).
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: effectiveTextScaler(mediaQuery.textScaler, 1.0),
                ),
                child: ReadingScale(
                  scale: settings.textScale,
                  preferences: settings.reading,
                  child: child!,
                ),
              );
            },
            initialRoute: AppRoutes.splash,
            onGenerateRoute: onGenerateRoute,
          );
        },
      ),
    );
  }
}
