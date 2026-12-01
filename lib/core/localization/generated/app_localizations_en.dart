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

  @override
  String get sectionOverview => 'General overview';

  @override
  String get sectionCommands => 'Commands and guidance';

  @override
  String get sectionProhibitions => 'Prohibitions and warnings';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get teachingExplicit => 'Stated explicitly';

  @override
  String get teachingDerived => 'Derived from Tafsir';

  @override
  String ayahSingle(int number) {
    return 'Āyah $number';
  }

  @override
  String ayahRange(int from, int to) {
    return 'Āyāt $from–$to';
  }

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count āyāt',
      one: '1 āyah',
    );
    return '$_temp0';
  }

  @override
  String get revelationMakki => 'Makki';

  @override
  String get revelationMadani => 'Madani';

  @override
  String surahNumberLabel(int number) {
    return 'Surah $number';
  }

  @override
  String get sourcesLabel => 'Sources';

  @override
  String get showSources => 'Show sources';

  @override
  String get hideSources => 'Hide sources';

  @override
  String get searchHint => 'Search by Surah name, number or topic';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get textSizeDecrease => 'Smaller text';

  @override
  String get textSizeIncrease => 'Larger text';

  @override
  String get textSizePreview => 'This is how reading text will look.';

  @override
  String get selectedLabel => 'Selected';
}
