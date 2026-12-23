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
  String get loading => 'جارٍ التحميل…';

  @override
  String get contentLoadError =>
      'تعذّر تحميل محتوى التطبيق. يُرجى تحديث التطبيق. إعادة تثبيته تحذف ملاحظاتك وقوائمك.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get continueAction => 'متابعة';

  @override
  String get surahListTitle => 'السور';

  @override
  String get searchTitle => 'البحث';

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
  String get sectionOverview => 'المعنى العام';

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
  String get showSources => 'عرض المراجع';

  @override
  String get hideSources => 'إخفاء المراجع';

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
  String get splashTagline => 'أبرز تعاليم السور المئة والأربع عشرة';

  @override
  String get languageWelcome => 'مرحبًا بك';

  @override
  String get languageDescription =>
      'اختر لغة التطبيق ومحتواه. يمكنك تغييرها في أي وقت من الإعدادات.';

  @override
  String sampleDataNotice(int count) {
    return 'الملخصات قيد الإعداد. تحتوي $count سور على مسودات تنتظر مراجعة أهل العلم، ولم يُعتمد أي محتوى بعد.';
  }

  @override
  String get sampleContentBanner =>
      'محتوى تجريبي: نص مؤقت لاختبار التصميم، وليس تعليمًا دينيًا.';

  @override
  String get emptySection => 'لم تُحدَّد تعاليم من هذا النوع في هذه السورة.';

  @override
  String get previousSurah => 'السورة السابقة';

  @override
  String get nextSurah => 'السورة التالية';

  @override
  String get searchInitialTitle => 'ابحث عن سورة';

  @override
  String get searchInitialMessage =>
      'اكتب اسم السورة بالعربية أو الصومالية أو الإنجليزية، أو رقمها، أو كلمة من التعاليم.';

  @override
  String get searchNoResultsTitle => 'لا توجد نتائج';

  @override
  String searchNoResultsMessage(String query) {
    return 'لا توجد نتائج مطابقة لـ «$query». جرّب اسم السورة بالعربية أو الصومالية أو الإنجليزية، أو رقمها، أو كلمة أخرى.';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String get settingsReading => 'القراءة';

  @override
  String get settingsAppInfo => 'معلومات التطبيق';

  @override
  String get settingsSources => 'مصادر التفسير';

  @override
  String get settingsPrivacy => 'الخصوصية';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get aboutPurposeTitle => 'الهدف';

  @override
  String get aboutPurposeBody =>
      'يساعدك «هداية القرآن» على فهم أبرز تعاليم كل سورة من سور القرآن الكريم المئة والأربع عشرة بصورة موجزة وواضحة، بالصومالية والعربية والإنجليزية.';

  @override
  String get aboutSectionsTitle => 'ما تحتويه كل سورة';

  @override
  String get aboutOverviewDesc => 'ملخص قصير لموضوع السورة الرئيس وتعاليمها.';

  @override
  String get aboutCommandsDesc =>
      'حتى عشرة من أهم الأوامر والتوجيهات في السورة.';

  @override
  String get aboutProhibitionsDesc =>
      'حتى عشرة من أهم النواهي والتحذيرات في السورة.';

  @override
  String get aboutKindsBody =>
      'يوضّح كل عنصر هل هو منصوص عليه صراحة في الآيات أو مستنبط من كتب التفسير المعتمدة، مع أرقام الآيات مرجعًا. ولا يُعرض نص الآيات.';

  @override
  String get aboutMethodTitle => 'منهج التفسير';

  @override
  String get aboutMethodBody =>
      'سيُعدّ المحتوى اعتمادًا على كتب التفسير المعتمدة الآتية، مع ذكر المصدر لكل عنصر:';

  @override
  String get sourceSaadi => 'تفسير السعدي (تيسير الكريم الرحمن)';

  @override
  String get sourceIbnKathir => 'تفسير ابن كثير';

  @override
  String get sourceMuyassar => 'التفسير الميسر';

  @override
  String get sourceMukhtasar => 'المختصر في تفسير القرآن الكريم';

  @override
  String get aboutVerificationTitle => 'التحقق من المحتوى';

  @override
  String get aboutVerificationBody =>
      'لا يُنشر المحتوى الديني إلا بعد مطابقته بمصادره ومراجعته من قِبَل عالم مؤهل في التفسير. يحتوي هذا الإصدار على نصوص تجريبية مؤقتة فقط، ولم يُراجَع أي محتوى ديني بعد.';

  @override
  String get aboutOfflineTitle => 'يعمل دون إنترنت ويحفظ خصوصيتك';

  @override
  String get aboutOfflineBody =>
      'يعمل التطبيق بالكامل دون اتصال بالإنترنت. لا يتطلب حسابًا، ولا يحتوي على إعلانات أو تتبع أو تحليلات، ولا يجمع أي بيانات شخصية. تبقى إعداداتك وقوائمك وملاحظاتك على جهازك.';

  @override
  String get aboutDisclaimerTitle => 'تنبيه مهم';

  @override
  String get aboutDisclaimerBody =>
      'يقدّم هذا التطبيق تعاليم ملخّصة، وليس بديلًا عن القرآن الكريم ولا عن كتب التفسير الكاملة ولا عن العلماء المؤهلين.';

  @override
  String get aboutLicenses => 'تراخيص البرمجيات مفتوحة المصدر';

  @override
  String get errorSurahUnavailable => 'محتوى هذه السورة غير متاح بعد.';

  @override
  String get errorContentInvalid =>
      'تعذّرت قراءة هذا المحتوى. يُرجى تحديث التطبيق. وقبل إعادة تثبيته احفظ نسخة احتياطية من الإعدادات.';

  @override
  String get errorContentVersion =>
      'يحتاج هذا المحتوى إلى إصدار أحدث من التطبيق.';

  @override
  String get translationUnavailable => 'غير متوفر بهذه اللغة بعد.';

  @override
  String get unverifiedContentBanner =>
      'مسودة قيد الإعداد: لم يعتمدها عالم مؤهل اعتمادًا مستقلًا بعد، وليست جاهزة للنشر.';

  @override
  String get contentInPreparation => 'قيد الإعداد';

  @override
  String sourceLocationVolumePage(int volume, int page) {
    return 'ج $volume، ص $page';
  }

  @override
  String sourceLocationPage(int page) {
    return 'ص $page';
  }

  @override
  String get contentPendingNotice =>
      'ملخص هذه السورة قيد الإعداد، وسيظهر هنا بعد مطابقته بمصادره ومراجعته.';

  @override
  String get settingsReset => 'إعادة ضبط الإعدادات';

  @override
  String get resetSettingsTitle => 'إعادة ضبط الإعدادات؟';

  @override
  String get resetSettingsMessage =>
      'سيعود المظهر وحجم الخط وخيارات القراءة إلى الوضع الافتراضي، وتبقى اللغة كما هي.';

  @override
  String get resetAction => 'إعادة الضبط';

  @override
  String get continueReading => 'متابعة القراءة';

  @override
  String get searchSectionSurahs => 'السور';

  @override
  String get searchSectionTeachings => 'التعاليم';

  @override
  String get searchTeachingsLoading => 'جارٍ البحث في التعاليم…';

  @override
  String get libraryTitle => 'مكتبتي';

  @override
  String get favoritesTitle => 'المفضلة';

  @override
  String get bookmarksTitle => 'العلامات';

  @override
  String get recentsTitle => 'شوهدت مؤخرًا';

  @override
  String get notesTitle => 'ملاحظاتي';

  @override
  String get favoritesEmpty => 'اضغط على رمز القلب في السورة لإضافتها هنا.';

  @override
  String get bookmarksEmpty => 'اضغط على رمز العلامة في السورة لإضافتها هنا.';

  @override
  String get recentsEmpty => 'ستظهر هنا السور التي تفتحها.';

  @override
  String get notesEmpty => 'افتح سورة واكتب ملاحظة لتظهر هنا.';

  @override
  String get addFavorite => 'إضافة إلى المفضلة';

  @override
  String get removeFavorite => 'إزالة من المفضلة';

  @override
  String get addBookmark => 'إضافة علامة';

  @override
  String get removeBookmark => 'إزالة العلامة';

  @override
  String get removedMessage => 'تمت الإزالة';

  @override
  String get undoAction => 'تراجع';

  @override
  String get clearHistory => 'مسح السجل';

  @override
  String get clearHistoryMessage => 'سيُفرَّغ سجل السور التي شوهدت مؤخرًا.';

  @override
  String get moreActions => 'خيارات أخرى';

  @override
  String get noteTitle => 'ملاحظتي';

  @override
  String get addNote => 'إضافة ملاحظة';

  @override
  String get editNote => 'تعديل الملاحظة';

  @override
  String get noteHint => 'اكتب ملاحظتك عن هذه السورة…';

  @override
  String get noteStorageInfo =>
      'تُحفظ على هذا الجهاز فقط، وحذف التطبيق يحذف ملاحظاتك.';

  @override
  String get saveAction => 'حفظ';

  @override
  String get noteSaved => 'تم حفظ الملاحظة';

  @override
  String get noteDeleted => 'تم حذف الملاحظة';

  @override
  String get deleteAction => 'حذف';

  @override
  String get deleteNote => 'حذف الملاحظة';

  @override
  String get deleteNoteMessage => 'ستُحذف هذه الملاحظة ولا يمكن استعادتها.';

  @override
  String get discardNoteTitle => 'تجاهل التغييرات؟';

  @override
  String get discardNoteMessage => 'لم تُحفظ تغييراتك على هذه الملاحظة.';

  @override
  String get discardAction => 'تجاهل';

  @override
  String get userDataSaveFailed => 'تعذّر الحفظ على جهازك.';

  @override
  String get randomSurah => 'افتح سورة عشوائية';

  @override
  String get resetProgress => 'إعادة ضبط تقدّم القراءة';

  @override
  String get resetProgressMessage =>
      'سيُمحى «متابعة القراءة» وموضعك في كل سورة، وتبقى المفضلة والعلامات والملاحظات.';

  @override
  String get shareSurah => 'مشاركة السورة';

  @override
  String get shareAction => 'مشاركة';

  @override
  String get shareChoose => 'اختر ما تريد مشاركته:';

  @override
  String get shareNotApproved =>
      'لا يمكن مشاركة هذا الملخص بعد. لا يُشارك إلا المحتوى الذي اعتمده عالم مؤهل.';

  @override
  String get shareCopied => 'المشاركة غير متاحة هنا، لذلك نُسخ النص.';

  @override
  String get shareFailed => 'تعذّرت مشاركة النص.';

  @override
  String get closeAction => 'إغلاق';

  @override
  String get readingOptions => 'خيارات القراءة';

  @override
  String get lineHeight => 'تباعد الأسطر';

  @override
  String get lineHeightDecrease => 'تقليل تباعد الأسطر';

  @override
  String get lineHeightIncrease => 'زيادة تباعد الأسطر';

  @override
  String get readingWidth => 'عرض النص';

  @override
  String get readingWidthNarrow => 'ضيق';

  @override
  String get readingWidthStandard => 'عادي';

  @override
  String get readingWidthWide => 'واسع';

  @override
  String get arabicFont => 'الخط العربي';

  @override
  String get arabicFontInfo => 'يُستخدم لنص القراءة في السورة.';

  @override
  String get focusMode => 'وضع التركيز';

  @override
  String get focusModeInfo =>
      'يعرض السورة فقط. مرّر إلى أعلى أو اضغط على النص لإظهار الأزرار.';

  @override
  String get exitFocusMode => 'الخروج من وضع التركيز';

  @override
  String get keepAwake => 'إبقاء الشاشة مضاءة';

  @override
  String get keepAwakeInfo =>
      'أثناء فتح السورة فقط، ولمدة 10 دقائق بعد آخر لمسة. ويستهلك البطارية أكثر.';

  @override
  String get keepAwakeUnavailable =>
      'لا يمكن إبقاء الشاشة مضاءة على هذا الجهاز.';

  @override
  String get scrollToTop => 'العودة إلى البداية';

  @override
  String get sectionIntroduction => 'تعريف بالسورة';

  @override
  String get introductionSubject => 'الموضوع';

  @override
  String get introductionPurpose => 'المقصد';

  @override
  String get introductionMessage => 'الرسالة الرئيسة';

  @override
  String get sectionThemes => 'أبرز الموضوعات';

  @override
  String get sectionLessons => 'الدروس المستفادة';

  @override
  String get sectionRevelationContext => 'سبب النزول';

  @override
  String get noRevelationContext =>
      'لا يتوفر سبب نزول محدد موثّق في المصادر المعتمدة هنا.';

  @override
  String get gradeAuthentic => 'صحيح بحسب المصدر';

  @override
  String get gradeReported => 'مروي دون حكم';

  @override
  String get gradeDisputed => 'مختلف فيه';

  @override
  String get gradeWeak => 'ضعيف بحسب المصدر';

  @override
  String get sectionRelatedSurahs => 'سور ذات صلة';

  @override
  String get partFailed => 'تعذّر عرض هذا الجزء. ارجع وحاول مرة أخرى.';

  @override
  String listIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تعذّرت قراءة $count سورة فلم تظهر في القائمة. يُرجى تحديث التطبيق.',
      few: 'تعذّرت قراءة $count سور فلم تظهر في القائمة. يُرجى تحديث التطبيق.',
      two: 'تعذّرت قراءة سورتين فلم تظهرا في القائمة. يُرجى تحديث التطبيق.',
      one: 'تعذّرت قراءة سورة واحدة فلم تظهر في القائمة. يُرجى تحديث التطبيق.',
    );
    return '$_temp0';
  }

  @override
  String searchIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّرت قراءة نص $count سورة فلم يشملها البحث.',
      few: 'تعذّرت قراءة نص $count سور فلم يشملها البحث.',
      two: 'تعذّرت قراءة نص سورتين فلم يشملهما البحث.',
      one: 'تعذّرت قراءة نص سورة واحدة فلم يشمله البحث.',
    );
    return '$_temp0';
  }

  @override
  String get surahIncomplete =>
      'تعذّرت قراءة جزء من هذه الصفحة، فهو ناقص أو غير ظاهر. يُرجى تحديث التطبيق.';

  @override
  String get storageUnavailable =>
      'تعذّر فتح البيانات المحفوظة على هذا الجهاز، ولم تُحذف. لن تُحفظ التغييرات التي تجريها الآن. أغلق التطبيق وافتحه من جديد.';

  @override
  String get backupTitle => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backupIntro =>
      'تحتوي النسخة الاحتياطية على المفضلة والعلامات والسور التي شوهدت مؤخرًا ومواضع القراءة والملاحظات والإعدادات. وهي ملف واحد يُحفظ حيث تختار، ولا يرسله التطبيق إلى أي جهة.';

  @override
  String get backupPlainText => 'يمكن لأي شخص يفتح الملف أن يقرأ ملاحظاتك.';

  @override
  String get backupSaveTitle => 'الحفظ';

  @override
  String get backupSave => 'حفظ نسخة احتياطية';

  @override
  String get backupSaved => 'حُفظت النسخة الاحتياطية.';

  @override
  String get backupSaveFailed => 'تعذّر حفظ النسخة الاحتياطية.';

  @override
  String get backupUnavailable => 'لا توجد في هذا الجهاز شاشة لاختيار الملفات.';

  @override
  String get backupRestoreTitle => 'الاستعادة';

  @override
  String get backupRestoreInfo =>
      'سترى أولًا محتوى الملف، ولا يتغير شيء حتى تختار. ولا تغيّر النسخة الاحتياطية محتوى السور في التطبيق أبدًا.';

  @override
  String get backupOpen => 'اختيار ملف نسخة احتياطية';

  @override
  String get backupOpenFailed => 'تعذّر فتح الملف.';

  @override
  String get backupNotABackup =>
      'هذا الملف ليس نسخة احتياطية من هذا التطبيق. لم يتغير شيء.';

  @override
  String get backupNewerVersion =>
      'أُنشئت هذه النسخة بإصدار أحدث من التطبيق. يُرجى تحديث التطبيق. لم يتغير شيء.';

  @override
  String get backupDamaged =>
      'هذه النسخة الاحتياطية تالفة ولا يمكن استخدامها. لم يتغير شيء.';

  @override
  String backupFrom(String date) {
    return 'نسخة بتاريخ $date';
  }

  @override
  String get readingPlaces => 'مواضع القراءة';

  @override
  String backupDifferingNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ملاحظاتك هنا على $count سورة تختلف عما في الملف. «الإضافة» تُبقي ما هنا.',
      few:
          'ملاحظاتك هنا على $count سور تختلف عما في الملف. «الإضافة» تُبقي ما هنا.',
      two: 'ملاحظتاك هنا على سورتين تختلفان عما في الملف. «الإضافة» تُبقي ما هنا.',
      one: 'ملاحظتك هنا على سورة واحدة تختلف عن التي في الملف. «الإضافة» تُبقي التي هنا.',
    );
    return '$_temp0';
  }

  @override
  String get backupMergeInfo =>
      'الإضافة: تضيف إلى بياناتك ما ليس فيها، وتبقى ملاحظاتك ومواضع القراءة والإعدادات على هذا الجهاز كما هي.';

  @override
  String get backupMerge => 'إضافة إلى بياناتي';

  @override
  String get backupReplaceInfo =>
      'الاستبدال: يحذف بياناتك وإعداداتك على هذا الجهاز ويضع ما في الملف مكانها.';

  @override
  String get backupReplace => 'استبدال بياناتي';

  @override
  String get backupReplaceTitle => 'هل تريد استبدال بياناتك؟';

  @override
  String get backupReplaceMessage =>
      'ستُحذف المفضلة والعلامات والسجل ومواضع القراءة والملاحظات والإعدادات على هذا الجهاز ويحل محلها ما في الملف. لا يمكن التراجع عن ذلك.';

  @override
  String get backupRestored => 'استُعيدت النسخة الاحتياطية.';

  @override
  String get backupRestoreFailed =>
      'تعذّرت استعادة النسخة الاحتياطية. تأكد من أن بياناتك كما كانت.';

  @override
  String get unreadableTitle => 'تعذّرت قراءة بعض البيانات المحفوظة';

  @override
  String get unreadableInfo =>
      'احتفظ التطبيق بهذه البيانات كما هي ولم يحذفها. يمكنك نسخها كنص، مثلًا للعثور على كلمات ملاحظة.';

  @override
  String get unreadableCopy => 'نسخ كنص';

  @override
  String get unreadableDelete => 'حذف البيانات غير المقروءة';

  @override
  String get unreadableDeleteMessage =>
      'تُحذف البيانات غير المقروءة فقط، ويبقى كل ما تراه في التطبيق. لا يمكن التراجع عن ذلك.';

  @override
  String get copiedMessage => 'تم النسخ.';

  @override
  String get copyFailed => 'تعذّر نسخ النص.';
}
