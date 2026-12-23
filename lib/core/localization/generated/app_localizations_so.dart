// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appTitle => 'Hanuunka Quraanka';

  @override
  String get loading => 'Waa la soo rarayaa…';

  @override
  String get contentLoadError =>
      'Waxyaabaha app-ka lama soo rari karin. Fadlan cusboonaysii app-ka. Haddii dib loo rakibo, qoraalladaada iyo liisaskaagu way tirtirmayaan.';

  @override
  String get retry => 'Isku day mar kale';

  @override
  String get continueAction => 'Sii wad';

  @override
  String get surahListTitle => 'Suuradaha';

  @override
  String get searchTitle => 'Raadi';

  @override
  String get settingsTitle => 'Dejinta';

  @override
  String get aboutTitle => 'Ku saabsan app-ka';

  @override
  String get settingsLanguage => 'Luqadda';

  @override
  String get settingsTheme => 'Muuqaalka';

  @override
  String get themeSystem => 'Sida nidaamka';

  @override
  String get themeLight => 'Iftiin';

  @override
  String get themeDark => 'Mugdi';

  @override
  String get settingsTextSize => 'Cabbirka qoraalka';

  @override
  String get saveFailed =>
      'Dejintaada lama kaydin karin, waxaa laga yaabaa in aan la xasuusan.';

  @override
  String get sectionOverview => 'Macnaha guud';

  @override
  String get sectionCommands => 'Amarrada iyo tilmaamaha';

  @override
  String get sectionProhibitions => 'Reebitaannada iyo digniinaha';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count qodob',
      one: '1 qodob',
      zero: 'Waxba ma jiraan',
    );
    return '$_temp0';
  }

  @override
  String get teachingExplicit => 'Si cad ayaa loo sheegay';

  @override
  String get teachingDerived => 'Laga soo dheegtay tafsiirka';

  @override
  String ayahSingle(int number) {
    return 'Aayadda $number';
  }

  @override
  String ayahRange(int from, int to) {
    return 'Aayadaha $from–$to';
  }

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aayadood',
      one: '1 aayad',
    );
    return '$_temp0';
  }

  @override
  String get revelationMakki => 'Makki';

  @override
  String get revelationMadani => 'Madani';

  @override
  String surahNumberLabel(int number) {
    return 'Suuradda $number';
  }

  @override
  String get showSources => 'Muuji tixraacyada';

  @override
  String get hideSources => 'Qari tixraacyada';

  @override
  String get searchHint => 'Magaca, lambarka ama mawduuca';

  @override
  String get clearSearch => 'Tirtir raadinta';

  @override
  String get emptyTitle => 'Weli waxba ma jiraan';

  @override
  String get errorTitle => 'Khalad ayaa dhacay';

  @override
  String get cancelAction => 'Ka noqo';

  @override
  String get confirmAction => 'Xaqiiji';

  @override
  String get textSizeDecrease => 'Yaree qoraalka';

  @override
  String get textSizeIncrease => 'Weynee qoraalka';

  @override
  String get textSizePreview => 'Sidan ayuu u muuqan doonaa qoraalka akhriska.';

  @override
  String get splashTagline => 'Casharrada muhiimka ah ee 114-ka suuradood';

  @override
  String get languageWelcome => 'Soo dhawoow';

  @override
  String get languageDescription =>
      'Dooro luqadda app-ka iyo waxa ku jira. Wakhti kasta waad ka beddeli kartaa Dejinta.';

  @override
  String sampleDataNotice(int count) {
    return 'Soo koobidyada waa la diyaarinayaa. $count suuradood waxay leeyihiin qoraal qabyo ah oo sugaya dib-u-eegis culimo; weli wax nuxur ah lama ansixin.';
  }

  @override
  String get sampleContentBanner =>
      'WAXYAABO TUSAALE AH: qoraal ku-meel-gaar ah oo naqshadda lagu tijaabinayo, ma aha cashar diini ah.';

  @override
  String get emptySection => 'Suuraddan laguma helin casharro noocan ah.';

  @override
  String get previousSurah => 'Suuradda hore';

  @override
  String get nextSurah => 'Suuradda xigta';

  @override
  String get searchInitialTitle => 'Raadi suurad';

  @override
  String get searchInitialMessage =>
      'Qor magaca suuradda (Af-Soomaali, Carabi ama Ingiriis), lambarkeeda, ama eray ka mid ah casharrada.';

  @override
  String get searchNoResultsTitle => 'Natiijo lama helin';

  @override
  String searchNoResultsMessage(String query) {
    return 'Waxba kuma habboonayn “$query”. Isku day magaca suuradda (Af-Soomaali, Carabi ama Ingiriis), lambarkeeda, ama eray kale.';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count natiijo',
      one: '1 natiijo',
    );
    return '$_temp0';
  }

  @override
  String get settingsReading => 'Akhriska';

  @override
  String get settingsAppInfo => 'Macluumaadka app-ka';

  @override
  String get settingsSources => 'Tixraacyada tafsiirka';

  @override
  String get settingsPrivacy => 'Sir-ilaalinta';

  @override
  String get settingsVersion => 'Nuqulka';

  @override
  String get aboutPurposeTitle => 'Ujeeddada';

  @override
  String get aboutPurposeBody =>
      'Hanuunka Quraanka wuxuu kaa caawinayaa inaad fahanto casharrada ugu muhiimsan ee mid kasta oo ka mid ah 114-ka suuradood ee Qur\'aanka Kariimka ah, si kooban oo cad, Af-Soomaali, Carabi iyo Ingiriis.';

  @override
  String get aboutSectionsTitle => 'Waxa suurad kastaa ka kooban tahay';

  @override
  String get aboutOverviewDesc =>
      'Soo koobid gaaban oo ku saabsan mawduuca guud iyo casharrada suuradda.';

  @override
  String get aboutCommandsDesc =>
      'Ilaa 10 ka mid ah amarrada iyo tilmaamaha ugu muhiimsan ee suuradda.';

  @override
  String get aboutProhibitionsDesc =>
      'Ilaa 10 ka mid ah reebitaannada iyo digniinaha ugu muhiimsan ee suuradda.';

  @override
  String get aboutKindsBody =>
      'Qodob kastaa wuxuu muujinayaa haddii si cad loogu sheegay aayadaha iyo haddii laga soo dheegtay tafsiir la isku halleyn karo, iyadoo lambarrada aayadaha loo adeegsanayo tixraac. Qoraalka aayadaha lama soo bandhigo.';

  @override
  String get aboutMethodTitle => 'Habka tafsiirka';

  @override
  String get aboutMethodBody =>
      'Waxyaabaha waxaa laga diyaarin doonaa kutubta tafsiirka ee la isku halleyn karo ee soo socda, qodob kastana wuxuu sheegi doonaa tixraaciisa:';

  @override
  String get sourceSaadi => 'Tafsiirka As-Sacdi';

  @override
  String get sourceIbnKathir => 'Tafsiirka Ibnu Kathiir';

  @override
  String get sourceMuyassar => 'At-Tafsiir Al-Muyassar';

  @override
  String get sourceMukhtasar => 'Al-Mukhtasar fii Tafsiir Al-Qur\'aan';

  @override
  String get aboutVerificationTitle => 'Hubinta waxyaabaha';

  @override
  String get aboutVerificationBody =>
      'Waxyaabaha diiniga ah waxaa la daabacaa oo keliya marka la barbardhigo tixraacyadooda oo uu dib u eego aqoonyahan u qalma tafsiirka. Nuqulkan wuxuu ka kooban yahay qoraal tusaale ah oo ku-meel-gaar ah oo keliya; weli waxyaabo diini ah dib looma eegin.';

  @override
  String get aboutOfflineTitle => 'Internet la\'aan iyo sir-ilaalin';

  @override
  String get aboutOfflineBody =>
      'App-ku si buuxda ayuu u shaqeeyaa internet la\'aan. Uma baahna isdiiwaangelin, ma laha xayeysiis, raadraac ama falanqayn, mana ururiyo xog shakhsi ah. Dejintaada, liisaskaaga iyo qoraalladaadu waxay ku jiraan qalabkaaga.';

  @override
  String get aboutDisclaimerTitle => 'Muhiim';

  @override
  String get aboutDisclaimerBody =>
      'App-kan wuxuu bixiyaa casharro la soo koobay. Ma aha beddelka Qur\'aanka Kariimka ah, kutubta tafsiirka oo dhammaystiran, ama culimada u qalma.';

  @override
  String get aboutLicenses => 'Ruqsadaha barnaamijyada furan';

  @override
  String get errorSurahUnavailable =>
      'Waxa suuraddan ku jira weli lama heli karo.';

  @override
  String get errorContentInvalid =>
      'Waxyaabahan lama akhrin karo. Fadlan cusboonaysii app-ka. Ka hor intaadan dib u rakibin, kayd ka samee Dejinta.';

  @override
  String get errorContentVersion =>
      'Waxyaabahan waxay u baahan yihiin nooc ka cusub oo app-ka ah.';

  @override
  String get translationUnavailable => 'Weli laguma heli karo luqaddan.';

  @override
  String get unverifiedContentBanner =>
      'QABYO, WAA LA DIYAARINAYAA: weli si madax-bannaan uma ansixin caalim u qalma, diyaarna uma aha in la faafiyo.';

  @override
  String get contentInPreparation => 'Waa la diyaarinayaa';

  @override
  String sourceLocationVolumePage(int volume, int page) {
    return 'mug $volume, bog $page';
  }

  @override
  String sourceLocationPage(int page) {
    return 'bog $page';
  }

  @override
  String get contentPendingNotice =>
      'Soo koobidda suuraddan waa la diyaarinayaa. Halkan ayay ka soo muuqan doontaa marka la barbardhigo tixraacyadeeda oo dib loo eego.';

  @override
  String get settingsReset => 'Dib u celi dejinta';

  @override
  String get resetSettingsTitle => 'Dib ma u celinaysaa dejinta?';

  @override
  String get resetSettingsMessage =>
      'Muuqaalka, cabbirka qoraalka iyo dookhyada akhriska waxay ku noqonayaan qaabkooda caadiga ah. Luqaddaadu sidaa ayay ahaanaysaa.';

  @override
  String get resetAction => 'Dib u celi';

  @override
  String get continueReading => 'Sii wad akhriska';

  @override
  String get searchSectionSurahs => 'Suuradaha';

  @override
  String get searchSectionTeachings => 'Casharrada';

  @override
  String get searchTeachingsLoading => 'Casharrada ayaa la raadinayaa…';

  @override
  String get libraryTitle => 'Kaydkayga';

  @override
  String get favoritesTitle => 'La jecel yahay';

  @override
  String get bookmarksTitle => 'Calaamadaysan';

  @override
  String get recentsTitle => 'Dhawaan la furay';

  @override
  String get notesTitle => 'Qoraalladayda';

  @override
  String get favoritesEmpty =>
      'Taabo wadnaha suuradda si aad halkan ugu darto.';

  @override
  String get bookmarksEmpty =>
      'Taabo calaamadda suuradda si aad halkan ugu darto.';

  @override
  String get recentsEmpty =>
      'Suuradaha aad furto halkan ayay ka soo muuqan doonaan.';

  @override
  String get notesEmpty =>
      'Fur suurad oo qoraal ku samee si aad halkan ugu aragto.';

  @override
  String get addFavorite => 'Ku dar kuwa la jecel yahay';

  @override
  String get removeFavorite => 'Ka saar kuwa la jecel yahay';

  @override
  String get addBookmark => 'Calaamadee';

  @override
  String get removeBookmark => 'Ka saar calaamadda';

  @override
  String get removedMessage => 'Waa laga saaray';

  @override
  String get undoAction => 'Soo celi';

  @override
  String get clearHistory => 'Tirtir taariikhda';

  @override
  String get clearHistoryMessage =>
      'Liiska suuradaha dhawaan la furay waa la tirtiri doonaa.';

  @override
  String get moreActions => 'Dookhyo dheeraad ah';

  @override
  String get noteTitle => 'Qoraalkayga';

  @override
  String get addNote => 'Ku dar qoraal';

  @override
  String get editNote => 'Wax ka beddel qoraalka';

  @override
  String get noteHint => 'Ku qor halkan qoraalkaaga ku saabsan suuraddan…';

  @override
  String get noteStorageInfo =>
      'Waxaa lagu kaydiyaa qalabkan oo keliya. Haddii app-ka la tirtiro, qoraalladuna way tirtirmayaan.';

  @override
  String get saveAction => 'Kaydi';

  @override
  String get noteSaved => 'Qoraalka waa la kaydiyay';

  @override
  String get noteDeleted => 'Qoraalka waa la tirtiray';

  @override
  String get deleteAction => 'Tirtir';

  @override
  String get deleteNote => 'Tirtir qoraalka';

  @override
  String get deleteNoteMessage =>
      'Qoraalkan waa la tirtiri doonaa, dibna looma soo celin karo.';

  @override
  String get discardNoteTitle => 'Ma ka tagaysaa isbeddelka?';

  @override
  String get discardNoteMessage =>
      'Isbeddelka aad ku samaysay qoraalkan lama kaydin.';

  @override
  String get discardAction => 'Ka tag';

  @override
  String get userDataSaveFailed => 'Tan laguma kaydin karin qalabkaaga.';

  @override
  String get randomSurah => 'Fur suurad kedis ah';

  @override
  String get resetProgress => 'Dib u bilow horumarka akhriska';

  @override
  String get resetProgressMessage =>
      '“Sii wad akhriska” iyo meesha aad ka joogtay suurad kasta waa la tirtiri doonaa. Kuwa la jecel yahay, calaamadaha iyo qoraallada way iska jirayaan.';

  @override
  String get shareSurah => 'La wadaag suuradda';

  @override
  String get shareAction => 'La wadaag';

  @override
  String get shareChoose => 'Dooro waxa aad la wadaagayso:';

  @override
  String get shareNotApproved =>
      'Soo koobiddan weli lama wadaagi karo. Waxaa la wadaagi karaa oo keliya waxyaabaha uu ansixiyay caalim u qalma.';

  @override
  String get shareCopied =>
      'Wadaagistu halkan kama shaqayso, sidaa darteed qoraalka waa la koobiyeeyay.';

  @override
  String get shareFailed => 'Qoraalka lama wadaagi karin.';

  @override
  String get closeAction => 'Xir';

  @override
  String get readingOptions => 'Dookhyada akhriska';

  @override
  String get lineHeight => 'Kala fogaanta sadarrada';

  @override
  String get lineHeightDecrease => 'Yaree kala fogaanta sadarrada';

  @override
  String get lineHeightIncrease => 'Kordhi kala fogaanta sadarrada';

  @override
  String get readingWidth => 'Ballaca qoraalka';

  @override
  String get readingWidthNarrow => 'Cidhiidhi';

  @override
  String get readingWidthStandard => 'Caadi';

  @override
  String get readingWidthWide => 'Ballaaran';

  @override
  String get arabicFont => 'Farta Carabiga';

  @override
  String get arabicFontInfo =>
      'Waxaa loo isticmaalaa qoraalka Carabiga ee la akhriyo iyo magaca Carabiga ee suuradda.';

  @override
  String get focusMode => 'Habka diiradda';

  @override
  String get focusModeInfo =>
      'Waxay muujisaa suuradda oo keliya. Kor u rog ama taabo qoraalka si badhannadu u soo baxaan.';

  @override
  String get exitFocusMode => 'Ka bax habka diiradda';

  @override
  String get keepAwake => 'Shaashaddu ha shidnaato';

  @override
  String get keepAwakeInfo =>
      'Marka suurad furan tahay oo keliya, iyo 10 daqiiqo kadib taabashadii ugu dambaysay. Batari badan ayay isticmaashaa.';

  @override
  String get keepAwakeUnavailable =>
      'Qalabkan shaashaddiisa lama sii shidi karo.';

  @override
  String get scrollToTop => 'Ku noqo bilowga';

  @override
  String get sectionIntroduction => 'Hordhac';

  @override
  String get introductionSubject => 'Mawduuca';

  @override
  String get introductionPurpose => 'Ujeeddada';

  @override
  String get introductionMessage => 'Farriinta dhexe';

  @override
  String get sectionThemes => 'Mawduucyada ugu muhiimsan';

  @override
  String get sectionLessons => 'Casharrada laga baranayo';

  @override
  String get sectionRevelationContext => 'Sababta soo degista';

  @override
  String get noRevelationContext =>
      'Ilihii la eegay lagama helin sabab gaar ah oo la xaqiijiyay.';

  @override
  String get gradeAuthentic => 'Waa sax, sida isha';

  @override
  String get gradeReported => 'Waa la wariyay, lama qiimayn';

  @override
  String get gradeDisputed => 'Waa la isku khilaafay';

  @override
  String get gradeWeak => 'Waa daciif, sida isha';

  @override
  String get sectionRelatedSurahs => 'Suuradaha la xiriira';

  @override
  String get partFailed =>
      'Qaybtan lama soo bandhigi karin. Dib u noqo oo isku day mar kale.';

  @override
  String listIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count suuradood lama akhrin karin, liiskana kuma jiraan. Fadlan cusboonaysii app-ka.',
      one: '1 suurad lama akhrin karin, liiskana kuma jirto. Fadlan cusboonaysii app-ka.',
    );
    return '$_temp0';
  }

  @override
  String searchIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Qoraalka $count suuradood lama akhrin karin, lagamana raadin.',
      one: 'Qoraalka 1 suurad lama akhrin karin, lagamana raadin.',
    );
    return '$_temp0';
  }

  @override
  String get surahIncomplete =>
      'Qayb ka mid ah boggan lama akhrin karin, way maqan tahay ama way dhiman tahay. Fadlan cusboonaysii app-ka.';

  @override
  String get storageUnavailable =>
      'Xogta ku kaydsan qalabkan lama furi karin. Lama tirtirin. Isbeddellada aad hadda samayso lama kaydinayo. Xir app-ka oo mar kale fur.';

  @override
  String get backupTitle => 'Kaydinta iyo soo celinta';

  @override
  String get backupIntro =>
      'Kaydku wuxuu ka kooban yahay suuradaha aad jeceshahay, kuwa calaamadaysan, kuwa dhawaan la furay, meelaha aad ka joogsatay, qoraalladaada iyo dejinta. Waa hal fayl oo lagu kaydiyo meesha aad doorato. App-ku meelna uma diro.';

  @override
  String get backupPlainText =>
      'Qof kasta oo faylka furaa wuu akhrin karaa qoraalladaada.';

  @override
  String get backupSaveTitle => 'Kaydi';

  @override
  String get backupSave => 'Samee kayd';

  @override
  String get backupSaved => 'Kaydka waa la sameeyay.';

  @override
  String get backupSaveFailed => 'Kaydka lama samayn karin.';

  @override
  String get backupUnavailable =>
      'Qalabkani ma laha shaashad faylasha laga doorto.';

  @override
  String get backupRestoreTitle => 'Soo celi';

  @override
  String get backupRestoreInfo =>
      'Marka hore waxaad arkaysaa waxa faylka ku jira. Waxba isma beddelaan ilaa aad doorato. Kaydku marnaba ma beddelo waxa suuradaha app-ka ku jira.';

  @override
  String get backupOpen => 'Dooro faylka kaydka';

  @override
  String get backupOpenFailed => 'Faylka lama furi karin.';

  @override
  String get backupNotABackup =>
      'Faylkani ma aha kaydka app-kan. Waxba lama beddelin.';

  @override
  String get backupNewerVersion =>
      'Kaydkan waxaa sameeyay nuqul ka cusub app-kan. Fadlan cusboonaysii app-ka. Waxba lama beddelin.';

  @override
  String get backupDamaged =>
      'Kaydkani wuu dhaawacan yahay lamana isticmaali karo. Waxba lama beddelin.';

  @override
  String backupFrom(String date) {
    return 'Kaydka $date';
  }

  @override
  String get readingPlaces => 'Meelaha akhriska';

  @override
  String backupDifferingNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count suuradood qoraalladaada halkan ku jira way ka duwan yihiin kuwa faylka. \"Ku dar\" wuxuu haynayaa kuwa halkan.',
      one: '1 suurad qoraalkaaga halkan ku jira wuu ka duwan yahay kan faylka. \"Ku dar\" wuxuu haynayaa kan halkan.',
    );
    return '$_temp0';
  }

  @override
  String get backupMergeInfo =>
      'Ku dar: waxa halkan ka maqan ayaa xogtaada lagu daraa. Qoraalladaada, meelaha akhriska iyo dejinta qalabkan sidooda ayay ahaanayaan.';

  @override
  String get backupMerge => 'Ku dar xogtayda';

  @override
  String get backupReplaceInfo =>
      'Beddel: wuxuu tirtiraa xogtaada iyo dejintaada qalabkan, wuxuuna geliyaa kuwa faylka.';

  @override
  String get backupReplace => 'Beddel xogtayda';

  @override
  String get backupReplaceTitle => 'Ma beddeshaa xogtaada?';

  @override
  String get backupReplaceMessage =>
      'Suuradaha aad jeceshahay, kuwa calaamadaysan, taariikhda, meelaha akhriska, qoraallada iyo dejinta qalabkan waa la tirtirayaa, waxaana lagu beddelayaa kuwa faylka. Dib looma soo celin karo.';

  @override
  String get backupRestored => 'Kaydka waa la soo celiyay.';

  @override
  String get backupRestoreFailed =>
      'Kaydka lama soo celin karin. Hubi in xogtaadu sidii hore tahay.';

  @override
  String get unreadableTitle => 'Xogta kaydsan qaarkeed lama akhrin karin';

  @override
  String get unreadableInfo =>
      'App-ku xogtan sideedii ayuu u hayaa, mana tirtirin. Waxaad u koobi garayn kartaa qoraal ahaan, tusaale si aad u hesho erayadii qoraal aad qortay.';

  @override
  String get unreadableCopy => 'Koobi garee qoraal ahaan';

  @override
  String get unreadableDelete => 'Tirtir xogta aan la akhrin karin';

  @override
  String get unreadableDeleteMessage =>
      'Xogta aan la akhrin karin oo keliya ayaa la tirtirayaa. Wax kasta oo aad app-ka ku aragto way sii jirayaan. Dib looma soo celin karo.';

  @override
  String get copiedMessage => 'Waa la koobi gareeyay.';

  @override
  String get copyFailed => 'Qoraalka lama koobi garayn karin.';
}
