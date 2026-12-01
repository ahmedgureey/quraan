import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/constants/app_constants.dart';
import '../core/localization/generated/app_localizations.dart';
import '../core/localization/somali_fallback_localizations.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/text_scale.dart';
import '../data/repositories/surah_repository.dart';
import '../data/services/asset_json_loader.dart';
import '../features/settings/settings_controller.dart';
import 'app_scope.dart';
import 'routes.dart';

/// Root widget: wires settings (language, theme, text size) into MaterialApp.
class HanuunkaApp extends StatelessWidget {
  const HanuunkaApp({
    super.key,
    required this.settingsController,
    required this.assetLoader,
    this.surahRepository = const SampleSurahRepository(),
  });

  final SettingsController settingsController;
  final AssetJsonLoader assetLoader;
  final SurahRepository surahRepository;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settingsController: settingsController,
      assetLoader: assetLoader,
      surahRepository: surahRepository,
      child: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          final settings = settingsController.settings;
          // Fonts depend on language; before first selection use the
          // language the locale resolution below will pick.
          final themeLanguage =
              settings.language ??
              AppLanguage.fromCode(
                WidgetsBinding.instance.platformDispatcher.locale.languageCode,
              ) ??
              kFallbackLanguage;
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(themeLanguage),
            darkTheme: AppTheme.dark(themeLanguage),
            themeMode: settings.themeMode,
            // null on first launch: resolved from the device locale below.
            locale: settings.language?.locale,
            supportedLocales: [for (final l in AppLanguage.values) l.locale],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...somaliFallbackDelegates,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeResolutionCallback: (deviceLocale, _) =>
                (AppLanguage.fromCode(deviceLocale?.languageCode) ??
                        kFallbackLanguage)
                    .locale,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: effectiveTextScaler(
                    mediaQuery.textScaler,
                    settings.textScale,
                  ),
                ),
                child: child!,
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
