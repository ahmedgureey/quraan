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
  String get loading => 'Loading…';

  @override
  String get contentLoadError =>
      'The app content could not be loaded. Please reinstall the app.';

  @override
  String get retry => 'Retry';

  @override
  String get continueAction => 'Continue';

  @override
  String get surahListTitle => 'Surahs';

  @override
  String get searchTitle => 'Search';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get aboutTitle => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeSystem => 'System default';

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
  String get showSources => 'Show references';

  @override
  String get hideSources => 'Hide references';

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
  String get textSizeDecrease => 'Decrease text size';

  @override
  String get textSizeIncrease => 'Increase text size';

  @override
  String get textSizePreview => 'This is how reading text will look.';

  @override
  String get splashTagline => 'Key teachings of the 114 Surahs';

  @override
  String get languageWelcome => 'Welcome';

  @override
  String get languageDescription =>
      'Choose the language for the app and its content. You can change it any time in Settings.';

  @override
  String sampleDataNotice(int count) {
    return 'Summaries are being prepared. $count Surahs have draft content awaiting scholarly review; no content has been approved yet.';
  }

  @override
  String get sampleContentBanner =>
      'SAMPLE CONTENT: placeholder text for design testing, not religious teaching.';

  @override
  String get emptySection =>
      'No teachings of this type were identified for this Surah.';

  @override
  String get previousSurah => 'Previous Surah';

  @override
  String get nextSurah => 'Next Surah';

  @override
  String get searchInitialTitle => 'Find a Surah';

  @override
  String get searchInitialMessage =>
      'Type a Surah name in Somali, Arabic or English, its number, or a word from the teachings.';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String searchNoResultsMessage(String query) {
    return 'Nothing matched “$query”. Try a Surah name in Somali, Arabic or English, its number, or another word.';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get settingsReading => 'Reading';

  @override
  String get settingsAppInfo => 'App information';

  @override
  String get settingsSources => 'Tafsir sources';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsVersion => 'Version';

  @override
  String get aboutPurposeTitle => 'Purpose';

  @override
  String get aboutPurposeBody =>
      'Hanuunka Quraanka helps you understand the key teachings of each of the 114 Surahs of the Holy Quran in a short, clear form, in Somali, Arabic and English.';

  @override
  String get aboutSectionsTitle => 'What each Surah contains';

  @override
  String get aboutOverviewDesc =>
      'A short summary of the Surah\'s main subject and teachings.';

  @override
  String get aboutCommandsDesc =>
      'Up to 10 of the most important commands and guidance in the Surah.';

  @override
  String get aboutProhibitionsDesc =>
      'Up to 10 of the most important prohibitions and warnings in the Surah.';

  @override
  String get aboutKindsBody =>
      'Each item shows whether it is stated explicitly in the verses or derived from trusted Tafsir, with verse numbers as references. Verse text is not displayed.';

  @override
  String get aboutMethodTitle => 'Tafsir methodology';

  @override
  String get aboutMethodBody =>
      'Content is to be prepared from these trusted works of Tafsir, and every point will cite its sources:';

  @override
  String get sourceSaadi => 'Tafsir al-Sa\'di';

  @override
  String get sourceIbnKathir => 'Tafsir Ibn Kathir';

  @override
  String get sourceMuyassar => 'Al-Tafsir al-Muyassar';

  @override
  String get sourceMukhtasar => 'Al-Mukhtasar fi Tafsir al-Quran';

  @override
  String get aboutVerificationTitle => 'Content verification';

  @override
  String get aboutVerificationBody =>
      'Religious content is published only after it has been checked against its sources and reviewed by a qualified scholar of Tafsir. This version contains sample placeholder text only; no religious content has been reviewed yet.';

  @override
  String get aboutOfflineTitle => 'Offline and private';

  @override
  String get aboutOfflineBody =>
      'The app works fully without an internet connection. It has no accounts, ads, tracking or analytics, and it collects no personal data. Your settings stay on your device.';

  @override
  String get aboutDisclaimerTitle => 'Important';

  @override
  String get aboutDisclaimerBody =>
      'This app provides summarized teachings. It is not a replacement for the Quran, complete books of Tafsir, or qualified scholars.';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get errorSurahUnavailable =>
      'This Surah\'s content is not available yet.';

  @override
  String get errorContentInvalid =>
      'This content could not be read. Please update or reinstall the app.';

  @override
  String get errorContentVersion =>
      'This content needs a newer version of the app.';

  @override
  String get translationUnavailable => 'Not yet available in this language.';

  @override
  String get unverifiedContentBanner =>
      'DRAFT, IN PREPARATION: not yet independently approved by a qualified scholar and not ready for distribution.';

  @override
  String get contentInPreparation => 'In preparation';

  @override
  String sourceLocationVolumePage(int volume, int page) {
    return 'vol. $volume, p. $page';
  }

  @override
  String sourceLocationPage(int page) {
    return 'p. $page';
  }

  @override
  String get contentPendingNotice =>
      'The summary of this Surah is being prepared. It will appear here after it has been checked against its sources and reviewed.';

  @override
  String get settingsReset => 'Reset settings';

  @override
  String get resetSettingsTitle => 'Reset settings?';

  @override
  String get resetSettingsMessage =>
      'Appearance and text size will return to their defaults. Your language stays the same.';

  @override
  String get resetAction => 'Reset';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get searchSectionSurahs => 'Surahs';

  @override
  String get searchSectionTeachings => 'Teachings';

  @override
  String get searchTeachingsLoading => 'Searching the teachings…';
}
