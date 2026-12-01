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
}
