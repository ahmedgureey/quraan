import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';

/// Central locale rules for the app (REQUIREMENTS.md FR-L1/L2).
///
/// The chosen language itself is owned by `SettingsController` (persisted
/// via `SettingsRepository`); this class only answers "which supported
/// language applies?" so MaterialApp, theming and the first-run screen agree.
abstract final class AppLocales {
  /// so, ar, en — all equally supported.
  static final List<Locale> supported = [
    for (final language in AppLanguage.values) language.locale,
  ];

  /// The first device language the app supports, in the user's order of
  /// preference; otherwise the default (Somali, decision D-05). Region and
  /// script are ignored (`ar-EG` → ar, `so-SO` → so).
  static AppLanguage resolve(Iterable<Locale>? deviceLocales) {
    for (final locale in deviceLocales ?? const <Locale>[]) {
      final language = AppLanguage.fromCode(locale.languageCode);
      if (language != null) return language;
    }
    return kFallbackLanguage;
  }

  /// Language for the current context (after MaterialApp resolved it).
  static AppLanguage of(BuildContext context) =>
      AppLanguage.fromCode(Localizations.localeOf(context).languageCode) ??
      kFallbackLanguage;
}
