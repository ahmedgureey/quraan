// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hanuunka Quraanka';

  @override
  String get placeholderNotice =>
      'PLACEHOLDER: setup screen. Final design comes in Phase 4.';

  @override
  String get loading => 'Loading…';

  @override
  String get contentLoadError =>
      'The app content could not be loaded. Please reinstall the app.';

  @override
  String get retry => 'Retry';

  @override
  String get languageTitle => 'Choose language';

  @override
  String get continueAction => 'Continue';

  @override
  String get saveAction => 'Save';

  @override
  String get surahListTitle => 'Surahs';

  @override
  String surahDetailsTitle(int number) {
    return 'Surah $number';
  }

  @override
  String get openSampleSurah => 'Open sample Surah (placeholder)';

  @override
  String get searchTitle => 'Search';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get aboutTitle => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get saveFailed =>
      'Your setting could not be saved and may not be remembered.';

  @override
  String get assetCheckPassed => 'Offline asset check: OK';
}
