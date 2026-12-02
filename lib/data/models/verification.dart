import '../../core/constants/app_language.dart';
import 'json_reader.dart';

/// Content verification lifecycle (DATA_MODEL.md §6). Only [verified] may be
/// presented as approved teaching, and only after human review.
enum VerificationStatus {
  /// Clearly labelled sample text for development. Never religious content.
  placeholder('placeholder'),

  /// Written (by a person, or AI-assisted) but not yet checked.
  draft('draft'),

  /// Being checked against the cited Tafsir and by a qualified reviewer.
  underReview('under_review'),

  /// Checked against sources and approved by a qualified reviewer.
  verified('verified');

  const VerificationStatus(this.json);

  final String json;

  static const Map<String, VerificationStatus> byJson = {
    'placeholder': placeholder,
    'draft': draft,
    'under_review': underReview,
    'verified': verified,
  };

  bool get isVerified => this == verified;
}

/// Review record for a whole Surah file.
final class Verification {
  const Verification({
    required this.status,
    required this.aiAssisted,
    required this.translations,
    this.reviewedBy,
    this.reviewedAt,
  });

  factory Verification.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    final t = r.object('translations');
    return Verification(
      status: r.enumValue('status', VerificationStatus.byJson),
      aiAssisted: r.boolean('aiAssisted', orElse: false),
      reviewedBy: r.optString('reviewedBy'),
      reviewedAt: r.optString('reviewedAt'),
      translations: {
        for (final l in AppLanguage.values)
          l: t.enumValue(l.code, VerificationStatus.byJson),
      },
    );
  }

  final VerificationStatus status;

  /// Set when any part was produced with AI help. Permanent, for audit; it
  /// never makes content verified by itself.
  final bool aiAssisted;

  /// Pseudonymous reviewer ID (e.g. "R-01"), never a personal name in the repo.
  final String? reviewedBy;

  /// ISO date `YYYY-MM-DD`.
  final String? reviewedAt;

  /// Review status of each translation.
  final Map<AppLanguage, VerificationStatus> translations;
}
