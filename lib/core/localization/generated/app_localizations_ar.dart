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

  @override
  String get sectionOverview => 'نظرة عامة';

  @override
  String get sectionCommands => 'الأوامر والتوجيهات';

  @override
  String get sectionProhibitions => 'النواهي والتحذيرات';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا توجد عناصر',
    );
    return '$_temp0';
  }

  @override
  String get teachingExplicit => 'منصوص عليه صراحة';

  @override
  String get teachingDerived => 'مستنبط من التفسير';

  @override
  String ayahSingle(int number) {
    return 'الآية $number';
  }

  @override
  String ayahRange(int from, int to) {
    return 'الآيات $from–$to';
  }

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get revelationMakki => 'مكية';

  @override
  String get revelationMadani => 'مدنية';

  @override
  String surahNumberLabel(int number) {
    return 'السورة $number';
  }

  @override
  String get sourcesLabel => 'المصادر';

  @override
  String get showSources => 'عرض المصادر';

  @override
  String get hideSources => 'إخفاء المصادر';

  @override
  String get searchHint => 'ابحث باسم السورة أو رقمها أو موضوع';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get emptyTitle => 'لا يوجد شيء بعد';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get confirmAction => 'تأكيد';

  @override
  String get textSizeDecrease => 'تصغير الخط';

  @override
  String get textSizeIncrease => 'تكبير الخط';

  @override
  String get textSizePreview => 'هكذا سيظهر نص القراءة.';

  @override
  String get selectedLabel => 'محدد';
}
