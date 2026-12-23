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
  /// **'The app content could not be loaded. Please update the app. Reinstalling it deletes your notes and lists.'**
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
  /// **'The app works fully without an internet connection. It has no accounts, ads, tracking or analytics, and it collects no personal data. Your settings, lists and notes stay on your device.'**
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
  /// **'This content could not be read. Please update the app. Before reinstalling it, save a backup in Settings.'**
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
  /// **'Appearance, text size and reading options will return to their defaults. Your language stays the same.'**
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

  /// Title of the screen with favorites, bookmarks, recently viewed Surahs and notes, and tooltip of its button.
  ///
  /// In en, this message translates to:
  /// **'My library'**
  String get libraryTitle;

  /// Library tab: Surahs the reader marked as favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// Library tab: Surahs the reader bookmarked to return to.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarksTitle;

  /// Library tab: Surahs opened recently, newest first.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get recentsTitle;

  /// Library tab: Surahs with a personal note.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// Empty state of the Favorites tab.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a Surah to add it here.'**
  String get favoritesEmpty;

  /// Empty state of the Bookmarks tab.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on a Surah to add it here.'**
  String get bookmarksEmpty;

  /// Empty state of the Recently viewed tab.
  ///
  /// In en, this message translates to:
  /// **'Surahs you open will appear here.'**
  String get recentsEmpty;

  /// Empty state of the Notes tab.
  ///
  /// In en, this message translates to:
  /// **'Open a Surah and write a note to see it here.'**
  String get notesEmpty;

  /// Button on a Surah.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// Button on a favorite Surah.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// Button on a Surah.
  ///
  /// In en, this message translates to:
  /// **'Add bookmark'**
  String get addBookmark;

  /// Button on a bookmarked Surah.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmark;

  /// Short message after removing a Surah from favorites or bookmarks, next to Undo.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get removedMessage;

  /// Button that restores what was just removed.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// Button that empties the Recently viewed list.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// Body of the clear-history confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'The list of recently viewed Surahs will be emptied.'**
  String get clearHistoryMessage;

  /// Tooltip of the overflow menu on a Surah.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreActions;

  /// Title of the note editor and label of the note under a Surah.
  ///
  /// In en, this message translates to:
  /// **'My note'**
  String get noteTitle;

  /// Button that opens an empty note editor for a Surah.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get addNote;

  /// Button that opens the note editor when a note exists.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// Placeholder in the empty note field.
  ///
  /// In en, this message translates to:
  /// **'Write your own note about this Surah…'**
  String get noteHint;

  /// Under the note field: where the note is stored.
  ///
  /// In en, this message translates to:
  /// **'Saved only on this device. Removing the app deletes your notes.'**
  String get noteStorageInfo;

  /// Button that saves the note.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// Short message after saving a note.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get noteSaved;

  /// Short message after deleting a note.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// Confirm button when deleting a note.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// Tooltip of the delete button in the note editor and title of its confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNote;

  /// Body of the delete-note confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'This note will be deleted and cannot be recovered.'**
  String get deleteNoteMessage;

  /// Title of the dialog when leaving the note editor with unsaved text.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardNoteTitle;

  /// Body of the unsaved-note dialog.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this note have not been saved.'**
  String get discardNoteMessage;

  /// Confirm button of the unsaved-note dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// Message when a favorite, bookmark or note could not be stored.
  ///
  /// In en, this message translates to:
  /// **'This could not be saved on your device.'**
  String get userDataSaveFailed;

  /// Button on the Surah list that opens a Surah chosen at random.
  ///
  /// In en, this message translates to:
  /// **'Open a random Surah'**
  String get randomSurah;

  /// Settings row and title of its confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset reading progress'**
  String get resetProgress;

  /// Body of the reset-reading-progress dialog.
  ///
  /// In en, this message translates to:
  /// **'“Continue reading” and your place in every Surah will be forgotten. Favorites, bookmarks and notes are kept.'**
  String get resetProgressMessage;

  /// Menu item and title of the share dialog.
  ///
  /// In en, this message translates to:
  /// **'Share Surah'**
  String get shareSurah;

  /// Confirm button of the share dialog; opens the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// Share dialog: above the section checkboxes.
  ///
  /// In en, this message translates to:
  /// **'Choose what to share:'**
  String get shareChoose;

  /// Shown instead of the share options while the Surah, or its translation in this language, is not approved.
  ///
  /// In en, this message translates to:
  /// **'This summary cannot be shared yet. Only content approved by a qualified scholar can be shared.'**
  String get shareNotApproved;

  /// Message when the system share sheet is missing and the text went to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Sharing is not available here, so the text was copied.'**
  String get shareCopied;

  /// Message when sharing and copying both failed.
  ///
  /// In en, this message translates to:
  /// **'The text could not be shared.'**
  String get shareFailed;

  /// Button that closes an information dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// Menu item on a Surah and title of the sheet with the reading controls.
  ///
  /// In en, this message translates to:
  /// **'Reading options'**
  String get readingOptions;

  /// Reading control: height of the lines of reading text, shown as a percentage of the default.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get lineHeight;

  /// Tooltip of the minus button next to the line-spacing slider.
  ///
  /// In en, this message translates to:
  /// **'Decrease line spacing'**
  String get lineHeightDecrease;

  /// Tooltip of the plus button next to the line-spacing slider.
  ///
  /// In en, this message translates to:
  /// **'Increase line spacing'**
  String get lineHeightIncrease;

  /// Reading control: how wide the column of reading text may be.
  ///
  /// In en, this message translates to:
  /// **'Text width'**
  String get readingWidth;

  /// Text width option: shorter lines.
  ///
  /// In en, this message translates to:
  /// **'Narrow'**
  String get readingWidthNarrow;

  /// Text width option: the default.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get readingWidthStandard;

  /// Text width option: longer lines.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get readingWidthWide;

  /// Reading control: list of fonts for Arabic text.
  ///
  /// In en, this message translates to:
  /// **'Arabic font'**
  String get arabicFont;

  /// Under "Arabic font": where the chosen font appears.
  ///
  /// In en, this message translates to:
  /// **'Used for Arabic reading text and for the Arabic name of a Surah.'**
  String get arabicFontInfo;

  /// Switch in the reading controls and menu item on a Surah: hides everything not needed for reading.
  ///
  /// In en, this message translates to:
  /// **'Focus mode'**
  String get focusMode;

  /// Under the focus-mode switch: what it does and how to get the buttons (with the exit) back.
  ///
  /// In en, this message translates to:
  /// **'Shows only the Surah. Scroll up or tap the text to see the buttons.'**
  String get focusModeInfo;

  /// Button in the focus-mode bar.
  ///
  /// In en, this message translates to:
  /// **'Exit focus mode'**
  String get exitFocusMode;

  /// Switch in the reading controls: the screen does not turn off while a Surah is open.
  ///
  /// In en, this message translates to:
  /// **'Keep screen on'**
  String get keepAwake;

  /// Under the keep-screen-on switch.
  ///
  /// In en, this message translates to:
  /// **'Only while a Surah is open, and for 10 minutes after your last touch. Uses more battery.'**
  String get keepAwakeInfo;

  /// Message when keep-screen-on is chosen but the device does not support it.
  ///
  /// In en, this message translates to:
  /// **'The screen cannot be kept on with this device.'**
  String get keepAwakeUnavailable;

  /// Button that returns to the start of a long Surah page.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get scrollToTop;

  /// Surah details: heading of the short introduction (subject, purpose, central message).
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get sectionIntroduction;

  /// Introduction: label above the general subject of the Surah.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get introductionSubject;

  /// Introduction: label above the main purpose of the Surah.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get introductionPurpose;

  /// Introduction: label above the central message of the Surah.
  ///
  /// In en, this message translates to:
  /// **'Central message'**
  String get introductionMessage;

  /// Surah details: heading of the list of main themes.
  ///
  /// In en, this message translates to:
  /// **'Key themes'**
  String get sectionThemes;

  /// Surah details: heading of the lessons. Each one says whether it is stated explicitly or derived.
  ///
  /// In en, this message translates to:
  /// **'Lessons learned'**
  String get sectionLessons;

  /// Surah details: heading of the reports about the circumstances of revelation (asbab al-nuzul).
  ///
  /// In en, this message translates to:
  /// **'Revelation context'**
  String get sectionRevelationContext;

  /// Shown when the sources consulted establish no specific occasion of revelation.
  ///
  /// In en, this message translates to:
  /// **'No verified specific context is available in the sources consulted.'**
  String get noRevelationContext;

  /// Label of a revelation report that the cited source treats as sound. The app does not grade reports itself.
  ///
  /// In en, this message translates to:
  /// **'Sound, per the source'**
  String get gradeAuthentic;

  /// Label of a revelation report that the cited source gives without grading it.
  ///
  /// In en, this message translates to:
  /// **'Reported, not graded'**
  String get gradeReported;

  /// Label of a revelation report on which the cited source records different accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts differ'**
  String get gradeDisputed;

  /// Label of a revelation report that the cited source calls weak or doubtful.
  ///
  /// In en, this message translates to:
  /// **'Weak, per the source'**
  String get gradeWeak;

  /// Surah details: heading of related Surahs. Each one says why it is related and opens when tapped.
  ///
  /// In en, this message translates to:
  /// **'Related Surahs'**
  String get sectionRelatedSurahs;

  /// In place of a part of a screen that failed to build.
  ///
  /// In en, this message translates to:
  /// **'This part could not be shown. Go back and try again.'**
  String get partFailed;

  /// Above the Surah list when entries of the index are damaged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Surah could not be read and is not in the list. Please update the app.} other{{count} Surahs could not be read and are not in the list. Please update the app.}}'**
  String listIncomplete(int count);

  /// Above the search results when some Surah files are damaged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The text of 1 Surah could not be read and was not searched.} other{The text of {count} Surahs could not be read and was not searched.}}'**
  String searchIncomplete(int count);

  /// On a Surah whose educational sections or source names could not be read.
  ///
  /// In en, this message translates to:
  /// **'Part of this page could not be read and is missing or incomplete. Please update the app.'**
  String get surahIncomplete;

  /// Notice when the device storage cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'The saved data on this device could not be opened. It has not been deleted. Changes you make now are not kept. Close the app and open it again.'**
  String get storageUnavailable;

  /// Title of the backup screen and its row in Settings.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupTitle;

  /// Explains what a backup is.
  ///
  /// In en, this message translates to:
  /// **'A backup holds your favorites, bookmarks, recently viewed Surahs, places in the Surahs, notes and settings. It is one file, kept where you choose. The app does not send it anywhere.'**
  String get backupIntro;

  /// Warning: the backup file is not encrypted.
  ///
  /// In en, this message translates to:
  /// **'Anyone who opens the file can read your notes.'**
  String get backupPlainText;

  /// Heading above the save-backup button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get backupSaveTitle;

  /// Button: choose where to save a backup file.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get backupSave;

  /// Message after a backup was written.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// Message when writing the backup failed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved.'**
  String get backupSaveFailed;

  /// Message when no file picker exists.
  ///
  /// In en, this message translates to:
  /// **'This device has no screen for choosing files.'**
  String get backupUnavailable;

  /// Heading above the restore-backup button.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreTitle;

  /// Explains restoring before a file is chosen.
  ///
  /// In en, this message translates to:
  /// **'First you see what is in the file. Nothing changes until you choose. A backup never changes the Surah content of the app.'**
  String get backupRestoreInfo;

  /// Button: open a backup file.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get backupOpen;

  /// Message when the chosen file cannot be read.
  ///
  /// In en, this message translates to:
  /// **'The file could not be opened.'**
  String get backupOpenFailed;

  /// Message for a wrong file.
  ///
  /// In en, this message translates to:
  /// **'This file is not a backup of this app. Nothing was changed.'**
  String get backupNotABackup;

  /// Message for a backup with a newer format.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Please update the app. Nothing was changed.'**
  String get backupNewerVersion;

  /// Message for a backup that fails validation.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged and cannot be used. Nothing was changed.'**
  String get backupDamaged;

  /// Heading of the preview of an opened backup.
  ///
  /// In en, this message translates to:
  /// **'Backup of {date}'**
  String backupFrom(String date);

  /// Label of the number of saved reading positions in a backup.
  ///
  /// In en, this message translates to:
  /// **'Places in Surahs'**
  String get readingPlaces;

  /// Warning in the preview: notes that exist in both places.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{For 1 Surah, your note here differs from the one in the file. \"Add\" keeps the one here.} other{For {count} Surahs, your note here differs from the one in the file. \"Add\" keeps the ones here.}}'**
  String backupDifferingNotes(int count);

  /// Explains merging a backup.
  ///
  /// In en, this message translates to:
  /// **'Add: puts what is missing here into your data. Your notes, places and settings on this device stay as they are.'**
  String get backupMergeInfo;

  /// Button: merge the backup into the data on this device.
  ///
  /// In en, this message translates to:
  /// **'Add to my data'**
  String get backupMerge;

  /// Explains replacing the data with a backup.
  ///
  /// In en, this message translates to:
  /// **'Replace: deletes your data and settings on this device and puts those of the file in their place.'**
  String get backupReplaceInfo;

  /// Button: replace all data on this device with the backup.
  ///
  /// In en, this message translates to:
  /// **'Replace my data'**
  String get backupReplace;

  /// Title of the confirmation before replacing.
  ///
  /// In en, this message translates to:
  /// **'Replace your data?'**
  String get backupReplaceTitle;

  /// Text of the confirmation before replacing.
  ///
  /// In en, this message translates to:
  /// **'Your favorites, bookmarks, history, reading places, notes and settings on this device will be deleted and replaced by those in the file. This cannot be undone.'**
  String get backupReplaceMessage;

  /// Message after a restore.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// Message when a restore failed and the old data was put back.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be restored. Check that your data is as it was before.'**
  String get backupRestoreFailed;

  /// Heading and link: damaged saved data was found.
  ///
  /// In en, this message translates to:
  /// **'Some saved data could not be read'**
  String get unreadableTitle;

  /// Explains the kept unreadable data.
  ///
  /// In en, this message translates to:
  /// **'The app kept this data as it is and did not delete it. You can copy it as text, for example to find the words of a note.'**
  String get unreadableInfo;

  /// Button: copy the unreadable data to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy as text'**
  String get unreadableCopy;

  /// Button and dialog title: delete the unreadable data.
  ///
  /// In en, this message translates to:
  /// **'Delete unreadable data'**
  String get unreadableDelete;

  /// Confirmation before deleting unreadable data.
  ///
  /// In en, this message translates to:
  /// **'Only the unreadable data is deleted. Everything you see in the app stays. This cannot be undone.'**
  String get unreadableDeleteMessage;

  /// Message after copying text.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copiedMessage;

  /// Message when copying failed.
  ///
  /// In en, this message translates to:
  /// **'The text could not be copied.'**
  String get copyFailed;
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
