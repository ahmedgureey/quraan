import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_so.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('so'),
  ];

  /// Temporary app name (decision D-01 pending).
  ///
  /// In en, this message translates to:
  /// **'Hanuunka Quraanka'**
  String get appTitle;

  /// Generic loading label.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// Splash error when bundled assets fail to load.
  ///
  /// In en, this message translates to:
  /// **'The app content could not be loaded. Please reinstall the app.'**
  String get contentLoadError;

  /// Retry button.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Confirm button on first-run language selection.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// Surah list screen title.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahListTitle;

  /// Search screen title and action tooltip.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// Settings screen title and action tooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// About screen title.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// Settings row label for language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Settings group: theme mode.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// Theme option following the device.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// Light theme option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Settings label for text size.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// Warning when local preferences fail to persist.
  ///
  /// In en, this message translates to:
  /// **'Your setting could not be saved and may not be remembered.'**
  String get saveFailed;

  /// Surah details section heading: summary of the Surah.
  ///
  /// In en, this message translates to:
  /// **'General overview'**
  String get sectionOverview;

  /// Surah details section heading: commands.
  ///
  /// In en, this message translates to:
  /// **'Commands and guidance'**
  String get sectionCommands;

  /// Surah details section heading: prohibitions.
  ///
  /// In en, this message translates to:
  /// **'Prohibitions and warnings'**
  String get sectionProhibitions;

  /// Number of teachings in a section (screen-reader label and visible count).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// Badge: the teaching is stated directly in the cited verses.
  ///
  /// In en, this message translates to:
  /// **'Stated explicitly'**
  String get teachingExplicit;

  /// Badge: the teaching is a lesson drawn by the cited Tafsir.
  ///
  /// In en, this message translates to:
  /// **'Derived from Tafsir'**
  String get teachingDerived;

  /// Single verse-number reference (numbers only, never verse text).
  ///
  /// In en, this message translates to:
  /// **'Āyah {number}'**
  String ayahSingle(int number);

  /// Verse-number range reference.
  ///
  /// In en, this message translates to:
  /// **'Āyāt {from}–{to}'**
  String ayahRange(int from, int to);

  /// Number of verses in a Surah (metadata line).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 āyah} other{{count} āyāt}}'**
  String ayahCount(int count);

  /// Revealed in Makkah.
  ///
  /// In en, this message translates to:
  /// **'Makki'**
  String get revelationMakki;

  /// Revealed in Madinah.
  ///
  /// In en, this message translates to:
  /// **'Madani'**
  String get revelationMadani;

  /// Screen-reader label for the Surah number badge.
  ///
  /// In en, this message translates to:
  /// **'Surah {number}'**
  String surahNumberLabel(int number);

  /// Expand control for source references.
  ///
  /// In en, this message translates to:
  /// **'Show references'**
  String get showSources;

  /// Collapse control for source references.
  ///
  /// In en, this message translates to:
  /// **'Hide references'**
  String get hideSources;

  /// Search field placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search by Surah name, number or topic'**
  String get searchHint;

  /// Tooltip for the clear button in the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Generic empty-state title.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// Generic error-state title.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// Dialog cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// Dialog confirm button.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// Tooltip: decrease text size.
  ///
  /// In en, this message translates to:
  /// **'Decrease text size'**
  String get textSizeDecrease;

  /// Tooltip: increase text size.
  ///
  /// In en, this message translates to:
  /// **'Increase text size'**
  String get textSizeIncrease;

  /// Preview sentence under the text-size control.
  ///
  /// In en, this message translates to:
  /// **'This is how reading text will look.'**
  String get textSizePreview;

  /// Splash subtitle under the app name.
  ///
  /// In en, this message translates to:
  /// **'Key teachings of the 114 Surahs'**
  String get splashTagline;

  /// First-run language screen heading.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get languageWelcome;

  /// First-run language screen description.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for the app and its content. You can change it any time in Settings.'**
  String get languageDescription;

  /// Notice above the Surah list until all content is verified. {count} = Surahs that have unverified (draft or sample) content.
  ///
  /// In en, this message translates to:
  /// **'Summaries are being prepared. {count} Surahs have draft content awaiting scholarly review; no content has been approved yet.'**
  String sampleDataNotice(int count);

  /// Notice on Surah details while content is placeholder.
  ///
  /// In en, this message translates to:
  /// **'SAMPLE CONTENT: placeholder text for design testing, not religious teaching.'**
  String get sampleContentBanner;

  /// Shown only when a reviewer confirmed that a section has no applicable teachings for this Surah (not for unfinished sections).
  ///
  /// In en, this message translates to:
  /// **'No teachings of this type were identified for this Surah.'**
  String get emptySection;

  /// Button to the previous Surah.
  ///
  /// In en, this message translates to:
  /// **'Previous Surah'**
  String get previousSurah;

  /// Button to the next Surah.
  ///
  /// In en, this message translates to:
  /// **'Next Surah'**
  String get nextSurah;

  /// Search screen before typing.
  ///
  /// In en, this message translates to:
  /// **'Find a Surah'**
  String get searchInitialTitle;

  /// Search screen hint before typing.
  ///
  /// In en, this message translates to:
  /// **'Type a Surah name in Somali, Arabic or English, its number, or a word from the teachings.'**
  String get searchInitialMessage;

  /// Search: no results title.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get searchNoResultsTitle;

  /// Search: no results message.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched “{query}”. Try a Surah name in Somali, Arabic or English, its number, or another word.'**
  String searchNoResultsMessage(String query);

  /// Number of search results.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchResultsCount(int count);

  /// Settings group: reading preferences.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get settingsReading;

  /// Settings group: app information.
  ///
  /// In en, this message translates to:
  /// **'App information'**
  String get settingsAppInfo;

  /// Settings row: Tafsir sources.
  ///
  /// In en, this message translates to:
  /// **'Tafsir sources'**
  String get settingsSources;

  /// Settings row: privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// Settings row / About: app version label.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// About: heading.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get aboutPurposeTitle;

  /// About: purpose text.
  ///
  /// In en, this message translates to:
  /// **'Hanuunka Quraanka helps you understand the key teachings of each of the 114 Surahs of the Holy Quran in a short, clear form, in Somali, Arabic and English.'**
  String get aboutPurposeBody;

  /// About: heading for the three sections.
  ///
  /// In en, this message translates to:
  /// **'What each Surah contains'**
  String get aboutSectionsTitle;

  /// About: overview section description.
  ///
  /// In en, this message translates to:
  /// **'A short summary of the Surah\'s main subject and teachings.'**
  String get aboutOverviewDesc;

  /// About: commands section description.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 of the most important commands and guidance in the Surah.'**
  String get aboutCommandsDesc;

  /// About: prohibitions section description.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 of the most important prohibitions and warnings in the Surah.'**
  String get aboutProhibitionsDesc;

  /// About: explicit vs derived explanation.
  ///
  /// In en, this message translates to:
  /// **'Each item shows whether it is stated explicitly in the verses or derived from trusted Tafsir, with verse numbers as references. Verse text is not displayed.'**
  String get aboutKindsBody;

  /// About: heading.
  ///
  /// In en, this message translates to:
  /// **'Tafsir methodology'**
  String get aboutMethodTitle;

  /// About: methodology text (intended sources).
  ///
  /// In en, this message translates to:
  /// **'Content is to be prepared from these trusted works of Tafsir, and every point will cite its sources:'**
  String get aboutMethodBody;

  /// Tafsir source name.
  ///
  /// In en, this message translates to:
  /// **'Tafsir al-Sa\'di'**
  String get sourceSaadi;

  /// Tafsir source name.
  ///
  /// In en, this message translates to:
  /// **'Tafsir Ibn Kathir'**
  String get sourceIbnKathir;

  /// Tafsir source name.
  ///
  /// In en, this message translates to:
  /// **'Al-Tafsir al-Muyassar'**
  String get sourceMuyassar;

  /// Tafsir source name.
  ///
  /// In en, this message translates to:
  /// **'Al-Mukhtasar fi Tafsir al-Quran'**
  String get sourceMukhtasar;

  /// About: heading.
  ///
  /// In en, this message translates to:
  /// **'Content verification'**
  String get aboutVerificationTitle;

  /// About: verification policy and honest current status.
  ///
  /// In en, this message translates to:
  /// **'Religious content is published only after it has been checked against its sources and reviewed by a qualified scholar of Tafsir. This version contains sample placeholder text only; no religious content has been reviewed yet.'**
  String get aboutVerificationBody;

  /// About: heading.
  ///
  /// In en, this message translates to:
  /// **'Offline and private'**
  String get aboutOfflineTitle;

  /// About: offline and privacy text.
  ///
  /// In en, this message translates to:
  /// **'The app works fully without an internet connection. It has no accounts, ads, tracking or analytics, and it collects no personal data. Your settings stay on your device.'**
  String get aboutOfflineBody;

  /// About: heading.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get aboutDisclaimerTitle;

  /// About: disclaimer.
  ///
  /// In en, this message translates to:
  /// **'This app provides summarized teachings. It is not a replacement for the Quran, complete books of Tafsir, or qualified scholars.'**
  String get aboutDisclaimerBody;

  /// About: button opening open-source licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicenses;

  /// A Surah is not bundled or not yet approved for this build.
  ///
  /// In en, this message translates to:
  /// **'This Surah\'s content is not available yet.'**
  String get errorSurahUnavailable;

  /// A content file could not be read (malformed or invalid).
  ///
  /// In en, this message translates to:
  /// **'This content could not be read. Please update or reinstall the app.'**
  String get errorContentInvalid;

  /// A content file uses a newer schema than this app supports.
  ///
  /// In en, this message translates to:
  /// **'This content needs a newer version of the app.'**
  String get errorContentVersion;

  /// Shown instead of text that has no translation in the current language (no fallback to another language).
  ///
  /// In en, this message translates to:
  /// **'Not yet available in this language.'**
  String get translationUnavailable;

  /// Notice on religious content that is not verified (draft, under review or revision required). Must say it is in preparation, not independently approved and not ready for distribution.
  ///
  /// In en, this message translates to:
  /// **'DRAFT, IN PREPARATION: not yet independently approved by a qualified scholar and not ready for distribution.'**
  String get unverifiedContentBanner;

  /// Note on a Surah row whose content cannot be opened in this build.
  ///
  /// In en, this message translates to:
  /// **'In preparation'**
  String get contentInPreparation;

  /// Location in a Tafsir book.
  ///
  /// In en, this message translates to:
  /// **'vol. {volume}, p. {page}'**
  String sourceLocationVolumePage(int volume, int page);

  /// Page in a Tafsir book (single volume).
  ///
  /// In en, this message translates to:
  /// **'p. {page}'**
  String sourceLocationPage(int page);

  /// Notice on a Surah whose teachings have not been written yet.
  ///
  /// In en, this message translates to:
  /// **'The summary of this Surah is being prepared. It will appear here after it has been checked against its sources and reviewed.'**
  String get contentPendingNotice;

  /// Settings row that resets appearance and text size to their defaults (D-09).
  ///
  /// In en, this message translates to:
  /// **'Reset settings'**
  String get settingsReset;

  /// Title of the reset-settings confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset settings?'**
  String get resetSettingsTitle;

  /// Body of the reset-settings confirmation dialog: what is reset and that the language is kept.
  ///
  /// In en, this message translates to:
  /// **'Appearance and text size will return to their defaults. Your language stays the same.'**
  String get resetSettingsMessage;

  /// Confirm button of the reset-settings dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAction;

  /// Surah list: label above the Surah the reader opened last; tapping it opens that Surah.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// Search results: heading above the Surahs whose name or number matched.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get searchSectionSurahs;

  /// Search results: heading above the overviews and teachings whose text matched.
  ///
  /// In en, this message translates to:
  /// **'Teachings'**
  String get searchSectionTeachings;

  /// Search: shown (and read by screen readers) while the teachings are being prepared for text search.
  ///
  /// In en, this message translates to:
  /// **'Searching the teachings…'**
  String get searchTeachingsLoading;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'so'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'so':
      return AppLocalizationsSo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
