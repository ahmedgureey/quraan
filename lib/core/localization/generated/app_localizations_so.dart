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
      'Waxyaabaha app-ka lama soo rari karin. Fadlan dib u rakib app-ka.';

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
      'App-ku si buuxda ayuu u shaqeeyaa internet la\'aan. Uma baahna isdiiwaangelin, ma laha xayeysiis, raadraac ama falanqayn, mana ururiyo xog shakhsi ah. Dejintaadu waxay ku jirtaa qalabkaaga.';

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
      'Waxyaabahan lama akhrin karo. Fadlan cusboonaysii ama dib u rakib app-ka.';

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
      'Muuqaalka iyo cabbirka qoraalka waxay ku noqonayaan qaabkooda caadiga ah. Luqaddaadu sidaa ayay ahaanaysaa.';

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
}
