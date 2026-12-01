// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'هداية القرآن';

  @override
  String get placeholderNotice =>
      'مؤقت: شاشة إعداد. التصميم النهائي في المرحلة الرابعة.';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get contentLoadError =>
      'تعذّر تحميل محتوى التطبيق. يُرجى إعادة تثبيت التطبيق.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get languageTitle => 'اختر اللغة';

  @override
  String get continueAction => 'متابعة';

  @override
  String get saveAction => 'حفظ';

  @override
  String get surahListTitle => 'السور';

  @override
  String surahDetailsTitle(int number) {
    return 'السورة $number';
  }

  @override
  String get openSampleSurah => 'فتح سورة تجريبية (مؤقت)';

  @override
  String get searchTitle => 'بحث';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsTextSize => 'حجم الخط';

  @override
  String get saveFailed => 'تعذّر حفظ الإعداد وقد لا يُحفظ.';

  @override
  String get assetCheckPassed => 'فحص الملفات المحلية: ناجح';
}
