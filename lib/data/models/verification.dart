import '../../core/constants/app_language.dart';
import '../content_exception.dart';
import 'json_reader.dart';

/// Content verification lifecycle (CONTENT_VERIFICATION_WORKFLOW.md §3).
/// Only [verified] may be presented as approved teaching, and only after a
/// qualified human reviewer approved it. AI never grants [verified].
enum VerificationStatus {
  /// No religious content prepared (or clearly labelled sample text).
  placeholder('placeholder'),

  /// Initial content prepared (by a person, or AI-assisted), not yet checked.
  draft('draft'),

  /// Being checked against the cited Tafsir and by a qualified reviewer.
  underReview('under_review'),

  /// A reviewer found problems; the listed corrections must be made.
  revisionRequired('revision_required'),

  /// Independently checked against sources and approved by a qualified
  /// human reviewer, for the exact content version recorded.
  verified('verified');

  const VerificationStatus(this.json);

  final String json;

  static const Map<String, VerificationStatus> byJson = {
    'placeholder': placeholder,
    'draft': draft,
    'under_review': underReview,
    'revision_required': revisionRequired,
    'verified': verified,
  };

  bool get isVerified => this == verified;
}

/// Review state of one language version (Phase 12). Tracked per language,
/// separately from the Surah's religious [VerificationStatus]. Arabic is the
/// canonical text; its record tracks language and meaning review of the
/// master text. AI never sets anything beyond [translated].
enum TranslationStatus {
  /// Some text in this language is still missing.
  notTranslated('not_translated'),

  /// Text complete (by a translator or AI-assisted); not reviewed by a person.
  translated('translated'),

  /// A qualified language reviewer checked grammar, spelling, terminology.
  languageReviewed('language_reviewed'),

  /// A qualified reviewer confirmed the religious meaning matches the Arabic.
  meaningReviewed('meaning_reviewed'),

  /// Approved for release for the recorded content version.
  approved('approved');

  const TranslationStatus(this.json);

  final String json;

  static const Map<String, TranslationStatus> byJson = {
    'not_translated': notTranslated,
    'translated': translated,
    'language_reviewed': languageReviewed,
    'meaning_reviewed': meaningReviewed,
    'approved': approved,
  };

  bool get isApproved => this == approved;

  /// Set only by a person's review step (never by AI or a script).
  bool get isHumanReviewed => index >= languageReviewed.index;
}

/// One language's translation record, linked to the canonical (Arabic)
/// content it was translated from or reviewed against.
final class TranslationRecord {
  const TranslationRecord({
    required this.status,
    required this.aiAssisted,
    this.sourceContentVersion,
    this.sourceHash,
  });

  factory TranslationRecord.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    return TranslationRecord(
      status: r.enumValue('status', TranslationStatus.byJson),
      aiAssisted: r.boolean('aiAssisted', orElse: false),
      sourceContentVersion: r.optInt('sourceContentVersion'),
      sourceHash: r.optString('sourceHash'),
    );
  }

  final TranslationStatus status;

  /// Set when the text was produced or edited with AI help.
  final bool aiAssisted;

  /// The `contentVersion` of the Surah when this language was last
  /// translated or reviewed against the Arabic.
  final int? sourceContentVersion;

  /// `canonicalHash` (content_hash.dart) of the Arabic content at that time.
  /// When the Arabic changes, the hash no longer matches and the validator
  /// reports `TRANSLATION_SOURCE_CHANGED`.
  final String? sourceHash;
}

/// Who performed a review step (CONTENT_VERIFICATION_WORKFLOW.md §2).
enum ReviewerRole {
  author('author'),
  sourceChecker('source_checker'),
  scholar('scholar'),
  translator('translator'),
  languageReviewer('language_reviewer');

  const ReviewerRole(this.json);

  final String json;

  static const Map<String, ReviewerRole> byJson = {
    'author': author,
    'source_checker': sourceChecker,
    'scholar': scholar,
    'translator': translator,
    'language_reviewer': languageReviewer,
  };
}

/// One recorded step of the review history. Entries are appended, never
/// edited, and must describe reviews that actually took place.
final class ReviewEvent {
  const ReviewEvent({
    required this.date,
    this.status,
    this.translationStatus,
    required this.reviewerId,
    required this.role,
    required this.contentVersion,
    this.language,
    this.notes,
    this.corrections = const [],
  });

  factory ReviewEvent.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    final lang = r.optString('language');
    return ReviewEvent(
      date: r.string('date'),
      // Language steps record a translation status; Surah steps a
      // verification status.
      status: lang == null
          ? r.enumValue('status', VerificationStatus.byJson)
          : null,
      translationStatus: lang == null
          ? null
          : r.enumValue('status', TranslationStatus.byJson),
      reviewerId: r.string('reviewerId'),
      role: r.enumValue('role', ReviewerRole.byJson),
      contentVersion: r.integer('contentVersion'),
      language: lang == null ? null : AppLanguage.fromCode(lang),
      notes: r.optString('notes'),
      corrections: r.optList('corrections', (v, p) {
        if (v is String && v.trim().isNotEmpty) return v;
        throw ContentFormatException('expected a non-empty string', path: p);
      }),
    );
  }

  /// ISO date `YYYY-MM-DD` of the review.
  final String date;

  /// Status this Surah-level step resulted in (`null` for language steps).
  final VerificationStatus? status;

  /// Status a language step resulted in (`null` for Surah-level steps).
  final TranslationStatus? translationStatus;

  /// Pseudonymous ID (`R-01`). The ID-to-person mapping is kept outside the
  /// repository; never a personal name here.
  final String reviewerId;
  final ReviewerRole role;

  /// The `contentVersion` the reviewer looked at.
  final int contentVersion;

  /// Set for translation and language-review steps.
  final AppLanguage? language;
  final String? notes;

  /// Required corrections (mandatory when status is `revision_required`).
  final List<String> corrections;
}

/// Review record for a whole Surah file.
final class Verification {
  const Verification({
    required this.status,
    required this.aiAssisted,
    required this.translations,
    this.reviewedBy,
    this.reviewedAt,
    this.approvedContentVersion,
    this.approvedContentHash,
    this.history = const [],
  });

  factory Verification.fromJson(Object? json, String path) {
    final r = JsonReader(json, path);
    final t = r.object('translations');
    return Verification(
      status: r.enumValue('status', VerificationStatus.byJson),
      aiAssisted: r.boolean('aiAssisted', orElse: false),
      reviewedBy: r.optString('reviewedBy'),
      reviewedAt: r.optString('reviewedAt'),
      approvedContentVersion: r.optInt('approvedContentVersion'),
      approvedContentHash: r.optString('approvedContentHash'),
      history: r.optList('history', ReviewEvent.fromJson),
      translations: {
        for (final l in AppLanguage.values)
          l: TranslationRecord.fromJson(t.raw(l.code), '${t.path}.${l.code}'),
      },
    );
  }

  final VerificationStatus status;

  /// Set when any part was produced with AI help. Permanent, for audit; it
  /// never makes content verified by itself.
  final bool aiAssisted;

  /// Pseudonymous ID of the approving scholar (e.g. "R-01").
  final String? reviewedBy;

  /// ISO date `YYYY-MM-DD` of the final approval.
  final String? reviewedAt;

  /// The `contentVersion` that was approved. Must equal the current version.
  final int? approvedContentVersion;

  /// Fingerprint of the approved content (scripts/content_hash.dart). Any
  /// later edit changes the fingerprint and invalidates the approval.
  final String? approvedContentHash;

  /// Append-only record of review steps.
  final List<ReviewEvent> history;

  /// Translation record of each language, tracked separately.
  final Map<AppLanguage, TranslationRecord> translations;
}
