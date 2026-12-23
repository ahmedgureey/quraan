import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

/// Immutable snapshot of the user's local preferences.
@immutable
final class AppSettings {
  const AppSettings({
    this.language,
    this.themeMode = ThemeMode.system,
    this.textScale = 1.0,
    this.reading = const ReadingPreferences(),
  });

  /// `null` until the user picks a language on first launch.
  final AppLanguage? language;
  final ThemeMode themeMode;
  final double textScale;
  final ReadingPreferences reading;

  bool get hasChosenLanguage => language != null;

  AppSettings copyWith({
    AppLanguage? language,
    ThemeMode? themeMode,
    double? textScale,
    ReadingPreferences? reading,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      reading: reading ?? this.reading,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.textScale == textScale &&
      other.reading == reading;

  @override
  int get hashCode => Object.hash(language, themeMode, textScale, reading);
}
