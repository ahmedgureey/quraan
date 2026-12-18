import '../../core/constants/app_language.dart';
import '../content_exception.dart';
import 'json_reader.dart';

/// Text in Somali, Arabic and English, attached to one content item so
/// translations stay aligned.
///
/// JSON: `{"so": "...", "ar": "...", "en": "..."}`. All three keys are
/// required (structure stays aligned); a `null` or empty value means "not
/// translated yet". [of] never falls back to another language, so a missing
/// translation is shown as missing instead of silently showing other text.
final class LocalizedText {
  const LocalizedText({this.so, this.ar, this.en});

  factory LocalizedText.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    for (final k in r.keys) {
      if (k != 'so' && k != 'ar' && k != 'en') {
        throw ContentFormatException(
          'unknown language key "$k" (allowed: so, ar, en)',
          path: '$path.$k',
        );
      }
    }
    String? value(String code) {
      final v = r.optString(code);
      if (!r.has(code)) r.raw(code); // throws "missing required field"
      return v == null || v.trim().isEmpty ? null : v;
    }

    return LocalizedText(so: value('so'), ar: value('ar'), en: value('en'));
  }

  final String? so;
  final String? ar;
  final String? en;

  /// The text in [language], or `null` when not translated yet.
  String? of(AppLanguage language) => switch (language) {
    AppLanguage.so => so,
    AppLanguage.ar => ar,
    AppLanguage.en => en,
  };

  List<AppLanguage> get missing => [
    for (final l in AppLanguage.values)
      if (of(l) == null) l,
  ];

  bool get isComplete => missing.isEmpty;

  /// All present translations (used by search and validation).
  Iterable<String> get present => [so, ar, en].whereType<String>();
}
