/// Languages supported by the app (interface and content). REQUIREMENTS.md
/// FR-L1. Pure Dart (no Flutter import) so the data layer and the content
/// validator script can use it; `locale` lives in app_constants.dart.
enum AppLanguage {
  so('so'),
  ar('ar'),
  en('en');

  const AppLanguage(this.code);

  final String code;

  bool get isRtl => this == AppLanguage.ar;

  /// The language's own name, always written in its own script.
  String get nativeName => switch (this) {
    AppLanguage.so => 'Af-Soomaali',
    AppLanguage.ar => 'العربية',
    AppLanguage.en => 'English',
  };

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}
