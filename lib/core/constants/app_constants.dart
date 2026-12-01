import 'package:flutter/widgets.dart';

/// Languages supported by the app (interface and content). See REQUIREMENTS.md FR-L1.
enum AppLanguage {
  so('so'),
  ar('ar'),
  en('en');

  const AppLanguage(this.code);

  final String code;

  Locale get locale => Locale(code);

  bool get isRtl => this == AppLanguage.ar;

  /// The language's own name, always written in its own script.
  String get nativeName => switch (this) {
    AppLanguage.so => 'Af-Soomaali',
    AppLanguage.ar => 'العربية',
    AppLanguage.en => 'English',
  };

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}

/// Must match `version:` in pubspec.yaml (checked by test/unit/app_version_test.dart).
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
}

/// Bundled asset paths.
abstract final class AssetPaths {
  /// Setup-only asset proving that bundled JSON loads offline.
  /// Contains no religious content. Replaced by real content files in Phase 3.
  static const String setupCheck = 'assets/data/setup_check.json';
}
