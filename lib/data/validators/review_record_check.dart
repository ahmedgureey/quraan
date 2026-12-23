import '../models/verification.dart';
import 'content_hash.dart';

final RegExp _reviewerId = RegExp(r'^R-\d{2,}$');

/// Checks the review record [v] of one content file against its content
/// [json]: an approval needs a scholar's entry and the same content, and
/// unapproved content carries no approval fields. Shared by the validators
/// of the educational sections and the reminders.
void checkReviewRecord(
  Verification v,
  Map<String, Object?> json,
  String path, {
  required int contentVersion,
  required bool production,
  required void Function(String code, String at, String message) onError,
}) {
  final at = '$path.verification';
  if (contentVersion < 1) {
    onError('INCONSISTENT_VERSION', '$path.contentVersion', 'must be ≥ 1');
  }
  if (v.status.isVerified) {
    final scholarApproved = v.history.any(
      (h) =>
          h.status == VerificationStatus.verified &&
          h.role == ReviewerRole.scholar &&
          h.reviewerId == v.reviewedBy &&
          h.contentVersion == contentVersion,
    );
    if (!_reviewerId.hasMatch(v.reviewedBy ?? '') ||
        v.reviewedAt == null ||
        !scholarApproved) {
      onError('MISSING_APPROVAL', at, 'verified without a scholar\'s record');
    }
    if (v.approvedContentVersion != contentVersion ||
        v.approvedContentHash != contentHash(json)) {
      onError('APPROVAL_INVALIDATED', at, 'content differs from approval');
    }
  } else {
    if (production) {
      onError('UNVERIFIED_CONTENT', at, 'status is ${v.status.json}');
    }
    if (v.reviewedBy != null ||
        v.reviewedAt != null ||
        v.approvedContentVersion != null ||
        v.approvedContentHash != null) {
      onError('STALE_APPROVAL', at, 'approval fields on unapproved content');
    }
  }
  final canonical = canonicalHash(json);
  for (final MapEntry(:key, :value) in v.translations.entries) {
    final where = '$at.translations.${key.code}';
    if (value.sourceHash != canonical) {
      onError('TRANSLATION_SOURCE_CHANGED', where, 'expected $canonical');
    }
    if (value.status.isHumanReviewed &&
        !v.history.any(
          (h) => h.language == key && h.translationStatus == value.status,
        )) {
      onError('MISSING_APPROVAL', where, 'no review step recorded');
    }
    if (production && !value.status.isApproved) {
      onError('UNAPPROVED_TRANSLATION', where, value.status.json);
    }
  }
}
