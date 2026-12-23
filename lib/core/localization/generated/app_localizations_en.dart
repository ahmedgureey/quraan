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
      'The app content could not be loaded. Please update the app. Reinstalling it deletes your notes and lists.';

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
      'The app works fully without an internet connection. It has no accounts, ads, tracking or analytics, and it collects no personal data. Your settings, lists and notes stay on your device.';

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
      'This content could not be read. Please update the app. Before reinstalling it, save a backup in Settings.';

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
      'Appearance, text size and reading options will return to their defaults. Your language stays the same.';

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

  @override
  String get libraryTitle => 'My library';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get bookmarksTitle => 'Bookmarks';

  @override
  String get recentsTitle => 'Recently viewed';

  @override
  String get notesTitle => 'Notes';

  @override
  String get favoritesEmpty => 'Tap the heart on a Surah to add it here.';

  @override
  String get bookmarksEmpty => 'Tap the bookmark on a Surah to add it here.';

  @override
  String get recentsEmpty => 'Surahs you open will appear here.';

  @override
  String get notesEmpty => 'Open a Surah and write a note to see it here.';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get addBookmark => 'Add bookmark';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get removedMessage => 'Removed';

  @override
  String get undoAction => 'Undo';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get clearHistoryMessage =>
      'The list of recently viewed Surahs will be emptied.';

  @override
  String get moreActions => 'More options';

  @override
  String get noteTitle => 'My note';

  @override
  String get addNote => 'Add a note';

  @override
  String get editNote => 'Edit note';

  @override
  String get noteHint => 'Write your own note about this Surah…';

  @override
  String get noteStorageInfo =>
      'Saved only on this device. Removing the app deletes your notes.';

  @override
  String get saveAction => 'Save';

  @override
  String get noteSaved => 'Note saved';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get deleteAction => 'Delete';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get deleteNoteMessage =>
      'This note will be deleted and cannot be recovered.';

  @override
  String get discardNoteTitle => 'Discard changes?';

  @override
  String get discardNoteMessage =>
      'Your changes to this note have not been saved.';

  @override
  String get discardAction => 'Discard';

  @override
  String get userDataSaveFailed => 'This could not be saved on your device.';

  @override
  String get randomSurah => 'Open a random Surah';

  @override
  String get resetProgress => 'Reset reading progress';

  @override
  String get resetProgressMessage =>
      '“Continue reading” and your place in every Surah will be forgotten. Favorites, bookmarks and notes are kept.';

  @override
  String get shareSurah => 'Share Surah';

  @override
  String get shareAction => 'Share';

  @override
  String get shareChoose => 'Choose what to share:';

  @override
  String get shareNotApproved =>
      'This summary cannot be shared yet. Only content approved by a qualified scholar can be shared.';

  @override
  String get shareCopied =>
      'Sharing is not available here, so the text was copied.';

  @override
  String get shareFailed => 'The text could not be shared.';

  @override
  String get closeAction => 'Close';

  @override
  String get readingOptions => 'Reading options';

  @override
  String get lineHeight => 'Line spacing';

  @override
  String get lineHeightDecrease => 'Decrease line spacing';

  @override
  String get lineHeightIncrease => 'Increase line spacing';

  @override
  String get readingWidth => 'Text width';

  @override
  String get readingWidthNarrow => 'Narrow';

  @override
  String get readingWidthStandard => 'Standard';

  @override
  String get readingWidthWide => 'Wide';

  @override
  String get arabicFont => 'Arabic font';

  @override
  String get arabicFontInfo =>
      'Used for Arabic reading text and for the Arabic name of a Surah.';

  @override
  String get focusMode => 'Focus mode';

  @override
  String get focusModeInfo =>
      'Shows only the Surah. Scroll up or tap the text to see the buttons.';

  @override
  String get exitFocusMode => 'Exit focus mode';

  @override
  String get keepAwake => 'Keep screen on';

  @override
  String get keepAwakeInfo =>
      'Only while a Surah is open, and for 10 minutes after your last touch. Uses more battery.';

  @override
  String get keepAwakeUnavailable =>
      'The screen cannot be kept on with this device.';

  @override
  String get scrollToTop => 'Back to top';

  @override
  String get sectionIntroduction => 'Introduction';

  @override
  String get introductionSubject => 'Subject';

  @override
  String get introductionPurpose => 'Purpose';

  @override
  String get introductionMessage => 'Central message';

  @override
  String get sectionThemes => 'Key themes';

  @override
  String get sectionLessons => 'Lessons learned';

  @override
  String get sectionRevelationContext => 'Revelation context';

  @override
  String get noRevelationContext =>
      'No verified specific context is available in the sources consulted.';

  @override
  String get gradeAuthentic => 'Sound, per the source';

  @override
  String get gradeReported => 'Reported, not graded';

  @override
  String get gradeDisputed => 'Accounts differ';

  @override
  String get gradeWeak => 'Weak, per the source';

  @override
  String get sectionRelatedSurahs => 'Related Surahs';

  @override
  String get partFailed =>
      'This part could not be shown. Go back and try again.';

  @override
  String listIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Surahs could not be read and are not in the list. Please update the app.',
      one: '1 Surah could not be read and is not in the list. Please update the app.',
    );
    return '$_temp0';
  }

  @override
  String searchIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The text of $count Surahs could not be read and was not searched.',
      one: 'The text of 1 Surah could not be read and was not searched.',
    );
    return '$_temp0';
  }

  @override
  String get surahIncomplete =>
      'Part of this page could not be read and is missing or incomplete. Please update the app.';

  @override
  String get storageUnavailable =>
      'The saved data on this device could not be opened. It has not been deleted. Changes you make now are not kept. Close the app and open it again.';

  @override
  String get backupTitle => 'Backup and restore';

  @override
  String get backupIntro =>
      'A backup holds your favorites, bookmarks, recently viewed Surahs, places in the Surahs, notes and settings. It is one file, kept where you choose. The app does not send it anywhere.';

  @override
  String get backupPlainText =>
      'Anyone who opens the file can read your notes.';

  @override
  String get backupSaveTitle => 'Save';

  @override
  String get backupSave => 'Save a backup';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupSaveFailed => 'The backup could not be saved.';

  @override
  String get backupUnavailable =>
      'This device has no screen for choosing files.';

  @override
  String get backupRestoreTitle => 'Restore';

  @override
  String get backupRestoreInfo =>
      'First you see what is in the file. Nothing changes until you choose. A backup never changes the Surah content of the app.';

  @override
  String get backupOpen => 'Choose a backup file';

  @override
  String get backupOpenFailed => 'The file could not be opened.';

  @override
  String get backupNotABackup =>
      'This file is not a backup of this app. Nothing was changed.';

  @override
  String get backupNewerVersion =>
      'This backup was made by a newer version of the app. Please update the app. Nothing was changed.';

  @override
  String get backupDamaged =>
      'This backup is damaged and cannot be used. Nothing was changed.';

  @override
  String backupFrom(String date) {
    return 'Backup of $date';
  }

  @override
  String get readingPlaces => 'Places in Surahs';

  @override
  String backupDifferingNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'For $count Surahs, your note here differs from the one in the file. \"Add\" keeps the ones here.',
      one: 'For 1 Surah, your note here differs from the one in the file. \"Add\" keeps the one here.',
    );
    return '$_temp0';
  }

  @override
  String get backupMergeInfo =>
      'Add: puts what is missing here into your data. Your notes, places and settings on this device stay as they are.';

  @override
  String get backupMerge => 'Add to my data';

  @override
  String get backupReplaceInfo =>
      'Replace: deletes your data and settings on this device and puts those of the file in their place.';

  @override
  String get backupReplace => 'Replace my data';

  @override
  String get backupReplaceTitle => 'Replace your data?';

  @override
  String get backupReplaceMessage =>
      'Your favorites, bookmarks, history, reading places, notes and settings on this device will be deleted and replaced by those in the file. This cannot be undone.';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupRestoreFailed =>
      'The backup could not be restored. Check that your data is as it was before.';

  @override
  String get unreadableTitle => 'Some saved data could not be read';

  @override
  String get unreadableInfo =>
      'The app kept this data as it is and did not delete it. You can copy it as text, for example to find the words of a note.';

  @override
  String get unreadableCopy => 'Copy as text';

  @override
  String get unreadableDelete => 'Delete unreadable data';

  @override
  String get unreadableDeleteMessage =>
      'Only the unreadable data is deleted. Everything you see in the app stays. This cannot be undone.';

  @override
  String get copiedMessage => 'Copied.';

  @override
  String get copyFailed => 'The text could not be copied.';
}
