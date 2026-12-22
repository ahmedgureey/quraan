import 'package:flutter/widgets.dart';

import 'app_language.dart';

export 'app_language.dart';

extension AppLanguageLocale on AppLanguage {
  Locale get locale => Locale(code);
}

/// Must match `version:` in pubspec.yaml (checked by a unit test).
const String kAppVersion = '0.1.0';
const String kAppBuildNumber = '1';

/// Total number of Surahs in the Quran.
const int kSurahCount = 114;

/// Default language when the device locale is unsupported (decision D-05).
const AppLanguage kFallbackLanguage = AppLanguage.so;

/// Discrete in-app text-size steps (FR-T3), multiplied with the OS text scale.
const List<double> kTextScaleSteps = [0.85, 1.0, 1.15, 1.3, 1.45, 1.6];

/// Overall clamp for (system scale × in-app scale). See SCREEN_FLOW.md §4.
const double kMinEffectiveTextScale = 0.85;
const double kMaxEffectiveTextScale = 2.0;

/// Versioned shared_preferences keys. See DATA_MODEL.md §10.
abstract final class PrefKeys {
  static const String languageCode = 'pref.v1.languageCode';
  static const String themeMode = 'pref.v1.themeMode';
  static const String textScale = 'pref.v1.textScale';

  /// Number (1–114) of the Surah last opened, for "Continue reading".
  static const String lastReadSurah = 'pref.v1.lastReadSurah';
}
