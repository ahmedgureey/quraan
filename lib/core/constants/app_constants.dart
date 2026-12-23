import 'package:flutter/widgets.dart';

import 'app_language.dart';

export 'app_language.dart';
export 'reading_preferences.dart';

extension AppLanguageLocale on AppLanguage {
  Locale get locale => Locale(code);
}

/// Must match `version:` in pubspec.yaml (checked by a unit test).
const String kAppVersion = '0.1.0';
const String kAppBuildNumber = '1';

/// Total number of Surahs in the Quran.
const int kSurahCount = 114;

/// How many recently viewed Surahs are remembered.
const int kMaxRecentSurahs = 20;

/// Longest personal note, in characters.
const int kMaxNoteLength = 5000;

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

  // Reading experience (Phase 25).
  static const String arabicFont = 'pref.v1.arabicFont';
  static const String lineHeight = 'pref.v1.lineHeight';
  static const String focusMode = 'pref.v1.focusMode';

  /// Number (1–114) of the Surah last opened, for "Continue reading".
  static const String lastReadSurah = 'pref.v1.lastReadSurah';

  /// Time of the daily reminder in minutes after midnight; absent when off.
  static const String reminderTime = 'pref.v1.reminderTime';

  /// Teaching IDs of the reminders already shown in this round.
  static const String remindersShown = 'pref.v1.remindersShown';

  // The reader's own data (Phase 24, LOCAL_USER_DATA_REPORT.md). Lists hold
  // Surah IDs ("001"–"114").
  static const String favorites = 'user.v1.favorites';
  static const String bookmarks = 'user.v1.bookmarks';
  static const String recents = 'user.v1.recents';
  static const String positions = 'user.v1.positions';

  /// One key per note, so one damaged value never costs the others.
  static String note(String surahId) => 'user.v1.note.$surahId';

  /// Before the key of a `user.v1.` value that could not be read, in front of
  /// the copy that is kept of it (Phase 27).
  static const String recoveryPrefix = 'recovery.v1.';
}

/// How readers reach the owner. Shown in Settings; the app itself never sends
/// anything.
const String kContactWhatsApp = '0612341376';

/// The same number as WhatsApp needs it: Somalia (252), without the first 0.
const String kContactWhatsAppInternational = '252612341376';
const String kContactEmail = 'ahmedgureey2018@gmail.com';
