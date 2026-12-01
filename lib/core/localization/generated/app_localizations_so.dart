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
  String get placeholderNotice =>
      'KU-MEEL-GAAR: shaashad diyaarin. Naqshadda kama dambaysta ah waa Wajiga 4aad.';

  @override
  String get loading => 'Waa la soo rarayaa…';

  @override
  String get contentLoadError =>
      'Waxyaabaha app-ka lama soo rari karin. Fadlan dib u rakib app-ka.';

  @override
  String get retry => 'Isku day mar kale';

  @override
  String get languageTitle => 'Dooro luqadda';

  @override
  String get continueAction => 'Sii wad';

  @override
  String get saveAction => 'Kaydi';

  @override
  String get surahListTitle => 'Suuradaha';

  @override
  String surahDetailsTitle(int number) {
    return 'Suuradda $number';
  }

  @override
  String get openSampleSurah => 'Fur suurad tusaale ah (ku-meel-gaar)';

  @override
  String get searchTitle => 'Raadi';

  @override
  String get settingsTitle => 'Dejinta';

  @override
  String get aboutTitle => 'Ku saabsan';

  @override
  String get settingsLanguage => 'Luqadda';

  @override
  String get settingsTheme => 'Muuqaalka';

  @override
  String get themeSystem => 'Nidaamka';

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
  String get assetCheckPassed => 'Hubinta faylasha gudaha: way shaqaysaa';

  @override
  String get sectionOverview => 'Guudmar';

  @override
  String get sectionCommands => 'Amarrada iyo hanuunka';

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
  String get sourcesLabel => 'Tixraacyada';

  @override
  String get showSources => 'Muuji tixraacyada';

  @override
  String get hideSources => 'Qari tixraacyada';

  @override
  String get searchHint => 'Ku raadi magaca suuradda, lambarka ama mawduuc';

  @override
  String get clearSearch => 'Tirtir raadinta';

  @override
  String get emptyTitle => 'Weli waxba ma jiraan';

  @override
  String get errorTitle => 'Khalad ayaa dhacay';

  @override
  String get cancelAction => 'Jooji';

  @override
  String get confirmAction => 'Xaqiiji';

  @override
  String get textSizeDecrease => 'Qoraal yar';

  @override
  String get textSizeIncrease => 'Qoraal weyn';

  @override
  String get textSizePreview => 'Sidan ayuu u muuqan doonaa qoraalka akhriska.';

  @override
  String get selectedLabel => 'La doortay';
}
