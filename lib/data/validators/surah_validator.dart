import 'dart:convert';

import '../../core/constants/app_language.dart';
import '../content_exception.dart';
import '../models/content_metadata.dart';
import '../models/localized_text.dart';
import '../models/reference.dart';
import '../models/surah.dart';
import '../models/surah_summary.dart';
import '../models/teaching.dart';
import '../models/verification.dart';
import 'content_hash.dart';

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}

/// Development allows labelled placeholder data and a partial collection.
/// Production requires the complete, verified, placeholder-free dataset.
enum ValidationMode { development, production }

enum IssueSeverity { error, warning }

final class ValidationIssue {
  const ValidationIssue(this.severity, this.code, this.location, this.message);

  final IssueSeverity severity;

  /// Stable code, e.g. `DUPLICATE_SURAH_ID` (documented in DATA_MODEL.md §7).
  final String code;
  final String location;
  final String message;

  bool get isError => severity == IssueSeverity.error;

  @override
  String toString() =>
      '${isError ? 'ERROR  ' : 'WARNING'} $code  $location: $message';
}

final class ValidationReport {
  const ValidationReport(this.issues, this.surahCount);

  final List<ValidationIssue> issues;
  final int surahCount;

  List<ValidationIssue> get errors => [...issues.where((i) => i.isError)];
  List<ValidationIssue> get warnings => [...issues.where((i) => !i.isError)];
  bool get passed => errors.isEmpty;

  bool has(String code) => issues.any((i) => i.code == code);
}

/// Raw file contents (null = file missing), keyed by path relative to
/// assets/data. Kept I/O-free so tests can validate in-memory fixtures.
final class ContentFiles {
  const ContentFiles({
    required this.metadata,
    required this.index,
    required this.surahFiles,
  });

  final String? metadata;
  final String? index;

  /// e.g. `{'surahs/001.json': '{...}'}`.
  final Map<String, String> surahFiles;
}

/// Checks structural integrity of bundled content. It cannot judge whether a
/// teaching is correct: human Tafsir review remains mandatory.
final class ContentValidator {
  ContentValidator(this.mode);

  final ValidationMode mode;

  static const int maxItemsPerSection = 10;
  static const int surahCount = 114;
  static const int totalAyat = 6236;
  static const Set<String> tafsirSourceIds = {
    'saadi',
    'ibn-kathir',
    'muyassar',
    'mukhtasar',
  };
  static const String sampleSourceId = 'sample';

  /// Markers that label placeholder text (allowed only in development).
  /// Matched case-insensitively.
  static const List<String> placeholderMarkers = [
    'placeholder',
    'ku-meel-gaar',
    'مؤقت',
    'todo',
    'tbd',
    'lorem',
  ];

  static bool isLabelledPlaceholder(String text) {
    final lower = text.toLowerCase();
    return placeholderMarkers.any(lower.contains);
  }

  static final RegExp _teachingId = RegExp(r'^(\d{3})-([cp])(\d{2})$');

  bool get _production => mode == ValidationMode.production;

  late List<ValidationIssue> _issues;

  /// Normalised explanation text (per language) → first location, for the
  /// DUPLICATE_CONTENT heuristic.
  late Map<String, String> _explanations;

  void _error(String code, String location, String message) => _issues.add(
    ValidationIssue(IssueSeverity.error, code, location, message),
  );

  void _warn(String code, String location, String message) => _issues.add(
    ValidationIssue(IssueSeverity.warning, code, location, message),
  );

  /// Error in production, warning in development.
  void _prodError(String code, String location, String message) => _production
      ? _error(code, location, message)
      : _warn(code, location, message);

  ValidationReport validate(ContentFiles files) {
    _issues = [];
    _explanations = {};
    final metadata = _parse(
      'metadata.json',
      files.metadata,
      ContentMetadata.fromJson,
    );
    if (metadata != null) _checkMetadata(metadata);

    final index = _parse('surah_index.json', files.index, SurahIndex.fromJson);
    if (index == null) return ValidationReport(_issues, 0);
    _checkIndex(index, files);

    final teachingIds = <String, String>{};
    for (final entry in index.surahs) {
      final raw = files.surahFiles[entry.path];
      if (raw == null) continue; // reported by _checkIndex
      final surah = _parse(entry.path, raw, Surah.fromJson);
      if (surah != null) {
        _checkSurah(surah, entry, index, metadata, teachingIds);
        if (!surah.isPending) {
          _checkReviewRecord(
            surah,
            entry.path,
            jsonDecode(raw) as Map<String, Object?>,
          );
        }
      }
    }
    return ValidationReport(_issues, index.surahs.length);
  }

  /// Decodes and parses a file, turning any failure into an issue.
  T? _parse<T>(String path, String? raw, T Function(Object?, String) parse) {
    if (raw == null) {
      _error('MISSING_FILE', path, 'file not found');
      return null;
    }
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException catch (e) {
      _error('INVALID_JSON', path, e.message);
      return null;
    }
    try {
      return parse(json, path);
    } on UnsupportedSchemaException catch (e) {
      _error(
        'UNSUPPORTED_SCHEMA',
        e.path ?? path,
        'schemaVersion ${e.found} (supported: $kContentSchemaVersion)',
      );
    } on ContentException catch (e) {
      final where = e.path ?? path;
      final code = where.endsWith('.type')
          ? 'INVALID_CLASSIFICATION'
          : where.endsWith('.status') || where.contains('.translations.')
          ? 'INVALID_VERIFICATION_STATE'
          : e.message.startsWith('unknown language key')
          ? 'INVALID_LOCALIZATION_KEY'
          : e.message == 'missing required field'
          ? 'MISSING_FIELD'
          : 'INVALID_FIELD';
      _error(code, where, e.message);
    }
    return null;
  }

  void _checkMetadata(ContentMetadata m) {
    const where = 'metadata.json';
    final codes = AppLanguage.values.map((l) => l.code).toSet();
    if (m.languages.toSet().length != m.languages.length ||
        !m.languages.toSet().containsAll(codes) ||
        m.languages.length != codes.length) {
      _error('LANGUAGES', '$where.languages', 'must be exactly so, ar, en');
    }
    if (m.expectedSurahCount != surahCount) {
      _error('INVALID_FIELD', '$where.expectedSurahCount', 'must be 114');
    }
    final seen = <String>{};
    for (final s in m.sources) {
      final at = '$where.sources[${s.id}]';
      if (!seen.add(s.id)) _error('DUPLICATE_SOURCE_ID', at, 'duplicate ID');
      final known = tafsirSourceIds.contains(s.id) || s.id == sampleSourceId;
      if (!known) _error('UNKNOWN_SOURCE', at, 'not an approved source ID');
      if (s.isPlaceholder != (s.id == sampleSourceId)) {
        _error('INVALID_FIELD', at, 'only "sample" may be a placeholder');
      }
      _checkTranslations(s.title, '$at.title', strict: true);
      if (s.isPlaceholder) {
        _prodError('PLACEHOLDER_SOURCE', at, 'placeholder source present');
      } else if (s.edition == null) {
        _prodError('SOURCE_EDITION', at, 'edition not recorded yet');
      }
    }
    for (final id in tafsirSourceIds) {
      if (!seen.contains(id)) {
        _error('MISSING_SOURCE', '$where.sources', '"$id" is missing');
      }
    }
  }

  void _checkIndex(SurahIndex index, ContentFiles files) {
    const where = 'surah_index.json';
    final ids = <String>{};
    final numbers = <int>{};
    var previous = 0;
    var ayat = 0;
    for (final (i, s) in index.surahs.indexed) {
      final at = '$where.surahs[$i]';
      if (s.number < 1 || s.number > surahCount) {
        _error('INVALID_SURAH_NUMBER', at, '${s.number} is not 1–114');
      }
      if (!numbers.add(s.number)) {
        _error('DUPLICATE_SURAH_NUMBER', at, 'number ${s.number} repeated');
      }
      if (!ids.add(s.id)) {
        _error('DUPLICATE_SURAH_ID', at, 'ID ${s.id} repeated');
      }
      if (s.id != SurahSummary.idFor(s.number)) {
        _error(
          'ID_MISMATCH',
          at,
          'ID ${s.id} does not match number ${s.number}',
        );
      }
      if (s.number <= previous) {
        _error(
          'SURAH_ORDER',
          at,
          'Surah ${s.number} is out of canonical order',
        );
      }
      previous = s.number;
      final expectedPath = 'surahs/${SurahSummary.idFor(s.number)}.json';
      if (s.path != expectedPath) {
        _error(
          'INVALID_PATH',
          at,
          'path "${s.path}" should be "$expectedPath"',
        );
      } else if (!files.surahFiles.containsKey(s.path)) {
        _error('MISSING_FILE', at, '${s.path} does not exist');
      }
      if (s.ayahCount < 3 || s.ayahCount > 286) {
        _error(
          'INVALID_FIELD',
          '$at.ayahCount',
          '${s.ayahCount} is impossible',
        );
      }
      ayat += s.ayahCount;
      _checkTranslations(s.names, '$at.names', strict: true);
    }

    final referenced = index.surahs.map((s) => s.path).toSet();
    for (final path in files.surahFiles.keys) {
      if (!referenced.contains(path)) {
        _prodError('ORPHAN_FILE', path, 'file is not listed in the index');
      }
    }

    if (_production) {
      final complete =
          index.surahs.length == surahCount &&
          numbers.length == surahCount &&
          numbers.every((n) => n >= 1 && n <= surahCount);
      if (!complete) {
        _error(
          'INCOMPLETE_COLLECTION',
          where,
          '${index.surahs.length} of $surahCount Surahs',
        );
      } else if (ayat != totalAyat) {
        _error('AYAH_TOTAL', where, 'ayah counts sum to $ayat, not $totalAyat');
      }
    }
  }

  void _checkSurah(
    Surah surah,
    SurahSummary entry,
    SurahIndex index,
    ContentMetadata? metadata,
    Map<String, String> teachingIds,
  ) {
    final file = entry.path;
    final verified = surah.status.isVerified;

    // Consistency with the index.
    if (surah.id != entry.id || surah.number != entry.number) {
      _error('INDEX_MISMATCH', file, 'ID/number differ from the index entry');
    }
    for (final l in AppLanguage.values) {
      if (surah.names.of(l) != entry.names.of(l)) {
        _error('INDEX_MISMATCH', '$file.names.${l.code}', 'differs from index');
      }
    }
    if (surah.ayahCount != entry.ayahCount ||
        surah.revelation != entry.revelation) {
      _error('INDEX_MISMATCH', file, 'ayahCount/revelation differ from index');
    }
    if (surah.status != entry.status) {
      _error(
        'STATUS_MISMATCH',
        file,
        'file is ${surah.status.json}, index says ${entry.status.json}',
      );
    }
    if (surah.contentStatus != entry.contentStatus) {
      _error(
        'CONTENT_STATUS_MISMATCH',
        file,
        'file is ${surah.contentStatus.json}, '
            'index says ${entry.contentStatus.json}',
      );
    }

    // Pending Surahs hold no religious text at all; nothing else to check.
    if (surah.isPending) {
      _checkPending(surah, file);
      return;
    }

    // Verification record.
    final v = surah.verification;
    if (_production && !verified) {
      _error(
        'NOT_VERIFIED',
        '$file.verification',
        'status is ${surah.status.json}',
      );
    }
    if (verified) {
      if (v.reviewedBy == null || v.reviewedAt == null) {
        _error(
          'REVIEW_RECORD',
          '$file.verification',
          'reviewedBy/reviewedAt required',
        );
      }
      if (surah.overview.references.isEmpty) {
        _error(
          'MISSING_REFERENCES',
          '$file.overview',
          'verified overview needs a reference',
        );
      }
    }

    // Overview.
    if (!verified &&
        surah.status != VerificationStatus.placeholder &&
        surah.overview.text.present.isNotEmpty &&
        surah.overview.references.isEmpty) {
      _warn(
        'MISSING_REFERENCES',
        '$file.overview',
        'overview has no reference',
      );
    }
    _checkText(surah.overview.text, '$file.overview.text', surah.status);
    _checkReferences(
      surah.overview.references,
      '$file.overview',
      surah,
      index,
      metadata,
      verified,
    );

    // Teachings. The same title twice in one section (any language) means a
    // repeated teaching (Phase 10: no duplicated teachings within a Surah).
    for (final (key, items) in [
      ('commands', surah.commands),
      ('prohibitions', surah.prohibitions),
    ]) {
      final titles = <String, String>{};
      for (final (i, t) in items.indexed) {
        for (final l in AppLanguage.values) {
          final title = t.title.of(l)?.trim().toLowerCase();
          if (title == null || title.isEmpty) continue;
          final first = titles['${l.code}:$title'];
          if (first != null) {
            _error(
              'DUPLICATE_TEACHING',
              '$file.$key[$i].title.${l.code}',
              'same title as $first',
            );
          } else {
            titles['${l.code}:$title'] = '$key[$i]';
          }
        }
      }
    }
    for (final (key, items, commands) in [
      ('commands', surah.commands, true),
      ('prohibitions', surah.prohibitions, false),
    ]) {
      // An empty section is "unfinished" unless a reviewer declared that no
      // teachings of this kind apply (short Surahs have no minimum).
      final declaredEmpty = surah.reviewedEmptySections.contains(key);
      if (items.isEmpty && !declaredEmpty) {
        const msg =
            'section is empty but not declared in "emptySections": '
            'unfinished, or reviewed with nothing applicable?';
        if (verified || _production) {
          _error('EMPTY_SECTION_UNDECLARED', '$file.$key', msg);
        } else {
          _warn('EMPTY_SECTION_UNDECLARED', '$file.$key', msg);
        }
      } else if (items.isNotEmpty && declaredEmpty) {
        _error(
          'EMPTY_SECTION_CONFLICT',
          '$file.emptySections',
          '"$key" is declared empty but has ${items.length} item(s)',
        );
      }
      if (items.length > maxItemsPerSection) {
        _error(
          'TOO_MANY_ITEMS',
          '$file.$key',
          '${items.length} items (max 10)',
        );
      }
      for (final (i, t) in items.indexed) {
        final at = '$file.$key[$i]';
        if (t.order != i + 1) {
          _error(
            'TEACHING_ORDER',
            '$at.order',
            'expected ${i + 1}, found ${t.order}',
          );
        }
        _checkTeaching(t, at, surah, commands, index, metadata, teachingIds);
      }
    }
  }

  static final RegExp _reviewerId = RegExp(r'^R-\d{2,}$');

  static bool _isIsoDate(String s) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return false;
    final d = DateTime.tryParse(s);
    // Rejects dates DateTime would roll over, e.g. 2026-02-30.
    return d != null &&
        '${d.year.toString().padLeft(4, '0')}-'
                '${d.month.toString().padLeft(2, '0')}-'
                '${d.day.toString().padLeft(2, '0')}' ==
            s;
  }

  /// Review history, versions and approval (CONTENT_VERIFICATION_WORKFLOW.md
  /// §5–§7). Detects approvals that a later edit invalidated.
  void _checkReviewRecord(Surah surah, String file, Map<String, Object?> raw) {
    final v = surah.verification;
    final at = '$file.verification';
    final version = surah.contentVersion;
    if (version < 1) {
      _error('INCONSISTENT_VERSION', '$file.contentVersion', 'must be ≥ 1');
    }

    void checkId(String id, String where) {
      if (!_reviewerId.hasMatch(id)) {
        _error(
          'INVALID_REVIEWER_ID',
          where,
          '"$id" must be a pseudonymous ID like R-01, never a name',
        );
      }
    }

    void checkDate(String date, String where) {
      if (!_isIsoDate(date)) {
        _error('INVALID_DATE', where, '"$date" is not a valid YYYY-MM-DD');
      }
    }

    if (v.reviewedBy != null) checkId(v.reviewedBy!, '$at.reviewedBy');
    if (v.reviewedAt != null) checkDate(v.reviewedAt!, '$at.reviewedAt');

    // History entries: append-only, in order, never ahead of the content.
    var lastVersion = 0;
    var lastDate = '';
    for (final (i, e) in v.history.indexed) {
      final where = '$at.history[$i]';
      checkId(e.reviewerId, '$where.reviewerId');
      checkDate(e.date, '$where.date');
      if (e.contentVersion < 1 || e.contentVersion > version) {
        _error(
          'INCONSISTENT_VERSION',
          '$where.contentVersion',
          'v${e.contentVersion} does not exist (current is v$version)',
        );
      }
      if (e.contentVersion < lastVersion) {
        _error(
          'INCONSISTENT_VERSION',
          '$where.contentVersion',
          'history goes back from v$lastVersion to v${e.contentVersion}',
        );
      }
      if (e.date.compareTo(lastDate) < 0) {
        _error('HISTORY_ORDER', '$where.date', 'earlier than the entry before');
      }
      lastVersion = e.contentVersion;
      lastDate = e.date;
      if (e.status == VerificationStatus.placeholder) {
        _error(
          'INVALID_VERIFICATION_STATE',
          '$where.status',
          'a review cannot result in placeholder',
        );
      }
      if (e.status == VerificationStatus.revisionRequired &&
          e.corrections.isEmpty) {
        _error(
          'MISSING_CORRECTIONS',
          '$where.corrections',
          'revision_required must list the required corrections',
        );
      }
      final languageRole =
          e.role == ReviewerRole.translator ||
          e.role == ReviewerRole.languageReviewer;
      if (languageRole && e.language == null) {
        _error(
          'INVALID_FIELD',
          '$where.language',
          'translation and language-review steps must name a language',
        );
      }
      if (e.language != null) _checkLanguageStep(e, where);
    }

    // The latest Surah-level step must match the current status.
    final surahSteps = [...v.history.where((e) => e.language == null)];
    if (surahSteps.isNotEmpty && surahSteps.last.status != v.status) {
      _error(
        'STATUS_HISTORY_MISMATCH',
        '$at.status',
        'status is ${v.status.json}, last review step says '
            '${surahSteps.last.status!.json}',
      );
    }
    if (v.status == VerificationStatus.revisionRequired && surahSteps.isEmpty) {
      _error(
        'MISSING_CORRECTIONS',
        '$at.history',
        'revision_required needs a history entry listing the corrections',
      );
    }

    // Per-language translation records (DATA_MODEL.md §5.1).
    final canonical = canonicalHash(raw);
    for (final l in AppLanguage.values) {
      final steps = [...v.history.where((e) => e.language == l)];
      final t = v.translations[l]!;
      final status = t.status;
      final where = '$at.translations.${l.code}';
      if (steps.isNotEmpty && steps.last.translationStatus != status) {
        _error(
          'STATUS_HISTORY_MISMATCH',
          where,
          'is ${status.json}, last review step says '
              '${steps.last.translationStatus?.json}',
        );
      }
      if (status.isHumanReviewed && steps.isEmpty) {
        _error(
          'MISSING_APPROVAL_RECORD',
          where,
          '${status.json} needs a review entry for this language',
        );
      }
      final missing = _missingTexts(surah, l);
      final hasText = surah.contentStatus != ContentStatus.pending;
      if (status != TranslationStatus.notTranslated && missing > 0) {
        _error(
          'TRANSLATION_STATUS',
          where,
          'is ${status.json} but $missing text(s) are missing in ${l.code}',
        );
      } else if (status == TranslationStatus.notTranslated &&
          missing == 0 &&
          hasText) {
        _warn(
          'TRANSLATION_STATUS',
          where,
          'every text is present; status should be translated',
        );
      }
      if (status != TranslationStatus.notTranslated) {
        if (t.sourceHash == null || t.sourceContentVersion == null) {
          _error(
            'MISSING_FIELD',
            where,
            'sourceContentVersion and sourceHash link the translation to '
                'the Arabic it was made from',
          );
        } else {
          if (t.sourceContentVersion! < 1 ||
              t.sourceContentVersion! > version) {
            _error(
              'INCONSISTENT_VERSION',
              '$where.sourceContentVersion',
              'v${t.sourceContentVersion} does not exist (current is v$version)',
            );
          }
          if (t.sourceHash != canonical) {
            final message =
                'the Arabic content changed after this text was '
                '${status.isHumanReviewed ? 'reviewed' : 'translated'} '
                '(v${t.sourceContentVersion}); retranslate or re-review';
            if (status.isHumanReviewed || _production) {
              _error('TRANSLATION_SOURCE_CHANGED', where, message);
            } else {
              _warn('TRANSLATION_SOURCE_CHANGED', where, message);
            }
          }
        }
      }
      if (status.isApproved) {
        final approval = steps.lastWhereOrNull(
          (e) => e.translationStatus == TranslationStatus.approved,
        );
        bool reviewedAt(TranslationStatus s) => steps.any(
          (e) => e.translationStatus == s && e.contentVersion == version,
        );
        if (approval == null) {
          _error(
            'MISSING_APPROVAL_RECORD',
            where,
            'approved translation has no approval entry for this language',
          );
        } else if (approval.contentVersion != version) {
          _error(
            'APPROVAL_OUTDATED',
            where,
            'translation was approved for v${approval.contentVersion}, '
                'content is now v$version',
          );
        } else if (!reviewedAt(TranslationStatus.languageReviewed) ||
            !reviewedAt(TranslationStatus.meaningReviewed)) {
          _error(
            'MISSING_APPROVAL_RECORD',
            where,
            'approval needs a language review and a meaning review of '
                'v$version',
          );
        }
      }
      if ((_production || v.status.isVerified) && !status.isApproved) {
        _error('TRANSLATION_NOT_APPROVED', where, 'is ${status.json}');
      }
    }

    if (!v.status.isVerified) {
      if (v.reviewedBy != null ||
          v.reviewedAt != null ||
          v.approvedContentVersion != null ||
          v.approvedContentHash != null) {
        _error(
          'STALE_APPROVAL',
          at,
          'approval fields set while status is ${v.status.json}; clear them '
              '(the history keeps the earlier approval)',
        );
      }
      return;
    }

    // Verified: the approval must name this exact version and content.
    if (v.approvedContentVersion == null || v.approvedContentHash == null) {
      _error(
        'MISSING_APPROVAL_RECORD',
        at,
        'approvedContentVersion and approvedContentHash are required',
      );
    } else {
      if (v.approvedContentVersion != version) {
        _error(
          'APPROVAL_OUTDATED',
          '$at.approvedContentVersion',
          'approved v${v.approvedContentVersion}, content is now v$version',
        );
      }
      final actual = contentHash(raw);
      if (v.approvedContentHash != actual) {
        _error(
          'APPROVAL_INVALIDATED',
          '$at.approvedContentHash',
          'content changed after approval (now $actual); it must be '
              're-reviewed and contentVersion incremented',
        );
      }
    }
    final approval = surahSteps.lastWhereOrNull(
      (e) =>
          (e.status?.isVerified ?? false) &&
          e.role == ReviewerRole.scholar &&
          e.reviewerId == v.reviewedBy &&
          e.date == v.reviewedAt &&
          e.contentVersion == version,
    );
    if (approval == null) {
      _error(
        'MISSING_APPROVAL_RECORD',
        '$at.history',
        'no scholar "verified" entry matching reviewedBy, reviewedAt and '
            'contentVersion v$version',
      );
    }
    final sourceChecked = surahSteps.any(
      (e) =>
          e.role == ReviewerRole.sourceChecker &&
          e.contentVersion == version &&
          e.status != VerificationStatus.revisionRequired,
    );
    if (!sourceChecked) {
      _error(
        'MISSING_SOURCE_CHECK',
        '$at.history',
        'no source-check entry for v$version',
      );
    }
    final authors = {
      for (final e in v.history)
        if (e.role == ReviewerRole.author && e.contentVersion == version)
          e.reviewerId,
    };
    if (v.reviewedBy != null && authors.contains(v.reviewedBy)) {
      _error(
        'SELF_APPROVAL',
        '$at.reviewedBy',
        'the approving scholar wrote this version',
      );
    }
  }

  /// A `pending` Surah must be empty (no overview text, references or
  /// teachings) and can never be verified. Production rejects it.
  void _checkPending(Surah surah, String file) {
    final o = surah.overview;
    final hasContent =
        o.text.present.isNotEmpty ||
        o.references.isNotEmpty ||
        surah.commands.isNotEmpty ||
        surah.prohibitions.isNotEmpty ||
        surah.reviewedEmptySections.isNotEmpty;
    if (hasContent) {
      _error(
        'PENDING_HAS_CONTENT',
        file,
        'a pending Surah must have no overview text, references, teachings '
            'or reviewed-empty sections',
      );
    }
    final v = surah.verification;
    if (v.history.isNotEmpty ||
        v.reviewedBy != null ||
        v.approvedContentHash != null) {
      _error(
        'INVALID_VERIFICATION_STATE',
        '$file.verification',
        'pending content has nothing to review or approve',
      );
    }
    if (surah.status.isVerified ||
        surah.verification.translations.values.any(
          (t) => t.status.isHumanReviewed,
        )) {
      _error(
        'INVALID_VERIFICATION_STATE',
        '$file.verification',
        'pending content cannot be verified',
      );
    }
    if (_production) {
      _error('CONTENT_PENDING', file, 'teachings not written yet');
    }
  }

  static String _normalise(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[\s\p{P}]+', unicode: true), ' ')
      .trim();

  /// Detectable repetition only: the same title twice in one Surah, or the
  /// same explanation anywhere. Whether two differently worded items repeat
  /// one teaching is a reviewer's judgement (Phase 11).
  void _checkDuplicateContent(Teaching t, String at, Surah surah) {
    for (final language in AppLanguage.values) {
      final title = t.title.of(language);
      if (title != null && title.trim().isNotEmpty) {
        final key = _normalise(title);
        for (final other in [...surah.commands, ...surah.prohibitions]) {
          if (identical(other, t)) break;
          final o = other.title.of(language);
          if (o != null && _normalise(o) == key) {
            _warn(
              'DUPLICATE_CONTENT',
              '$at.title.${language.name}',
              'same title as ${other.id}',
            );
          }
        }
      }
      final text = t.explanation.of(language);
      if (text == null || text.trim().isEmpty) continue;
      final key = '${language.name}|${_normalise(text)}';
      final first = _explanations[key];
      if (first != null) {
        _warn(
          'DUPLICATE_CONTENT',
          '$at.explanation.${language.name}',
          'same explanation as $first',
        );
      } else {
        _explanations[key] = '$at (${t.id})';
      }
    }
  }

  void _checkTeaching(
    Teaching t,
    String at,
    Surah surah,
    bool commands,
    SurahIndex index,
    ContentMetadata? metadata,
    Map<String, String> teachingIds,
  ) {
    final match = _teachingId.firstMatch(t.id);
    if (match == null ||
        match.group(1) != surah.id ||
        match.group(2) != (commands ? 'c' : 'p')) {
      _error(
        'INVALID_TEACHING_ID',
        '$at.id',
        '"${t.id}" should look like ${surah.id}-${commands ? 'c' : 'p'}01',
      );
    }
    final firstUse = teachingIds[t.id];
    if (firstUse != null) {
      _error(
        'DUPLICATE_TEACHING_ID',
        '$at.id',
        '"${t.id}" also used at $firstUse',
      );
    } else {
      teachingIds[t.id] = at;
    }

    _checkDuplicateContent(t, at, surah);

    if (t.verses.isEmpty) {
      _error(
        'MISSING_VERSES',
        '$at.verses',
        'at least one verse reference is required',
      );
    }
    for (final (i, r) in t.verses.indexed) {
      if (!r.fitsWithin(surah.ayahCount)) {
        _error(
          'INVALID_VERSE_REF',
          '$at.verses[$i]',
          '${r.from}–${r.to} is outside 1–${surah.ayahCount}',
        );
      }
    }

    final itemVerified = t.status.isVerified || surah.status.isVerified;
    if (surah.status.isVerified && !t.status.isVerified) {
      _error(
        'UNVERIFIED_ITEM',
        '$at.verification',
        'item is ${t.status.json} in a verified Surah',
      );
    }
    if (_production && !t.status.isVerified) {
      _error('NOT_VERIFIED', '$at.verification', 'status is ${t.status.json}');
    }
    if (t.references.isEmpty) {
      if (itemVerified || _production) {
        _error(
          'MISSING_REFERENCES',
          '$at.references',
          'verified content needs a Tafsir reference',
        );
      } else if (!t.type.isExplicit ||
          surah.status != VerificationStatus.placeholder) {
        _warn(
          'MISSING_REFERENCES',
          '$at.references',
          'item has no Tafsir reference yet',
        );
      }
    }
    final nature = t.nature;
    if (nature != null &&
        nature.commands != null &&
        nature.commands != commands) {
      _error(
        'INVALID_NATURE',
        '$at.nature',
        '"${nature.json}" does not belong in '
            '${commands ? 'commands' : 'prohibitions'}',
      );
    }
    // Disputed points and legal rulings need two independent sources.
    final needsCrossCheck =
        t.reviewFlags.contains(ReviewFlag.disputed) ||
        t.reviewFlags.contains(ReviewFlag.legalRuling);
    final distinctSources = t.references.map((r) => r.sourceId).toSet();
    if (needsCrossCheck && distinctSources.length < 2) {
      const msg = 'flagged item needs references from 2+ different sources';
      if (itemVerified || _production) {
        _error('CROSS_CHECK_REQUIRED', '$at.references', msg);
      } else {
        _warn('CROSS_CHECK_REQUIRED', '$at.references', msg);
      }
    }

    final status = t.status.isVerified ? t.status : surah.status;
    _checkText(t.title, '$at.title', status);
    _checkText(t.explanation, '$at.explanation', status);
    _checkReferences(t.references, at, surah, index, metadata, itemVerified);
  }

  void _checkReferences(
    List<TafsirReference> refs,
    String at,
    Surah surah,
    SurahIndex index,
    ContentMetadata? metadata,
    bool verified,
  ) {
    for (final (i, r) in refs.indexed) {
      final where = '$at.references[$i]';
      final source = metadata?.source(r.sourceId);
      if (metadata != null && source == null) {
        _error(
          'UNKNOWN_SOURCE',
          '$where.sourceId',
          '"${r.sourceId}" is not in metadata.json',
        );
      }
      // The sample pseudo-source is for unverified development data only.
      if (source != null && source.isPlaceholder && (_production || verified)) {
        _error(
          'PLACEHOLDER_SOURCE',
          where,
          'sample source used in ${_production ? 'production' : 'verified'} content',
        );
      }
      if (r.surah < 1 || r.surah > surahCount) {
        _error(
          'INVALID_SURAH_NUMBER',
          '$where.surah',
          '${r.surah} is not 1–114',
        );
      } else if (r.verses != null) {
        final ayat = r.surah == surah.number
            ? surah.ayahCount
            : index.byNumber(r.surah)?.ayahCount;
        if (ayat == null) {
          _warn(
            'UNCHECKED_VERSE_REF',
            '$where.verses',
            'Surah ${r.surah} not in index',
          );
        } else if (!r.verses!.fitsWithin(ayat)) {
          _error(
            'INVALID_VERSE_REF',
            '$where.verses',
            '${r.verses!.from}–${r.verses!.to} is outside 1–$ayat',
          );
        }
      }
      // Real (non-sample) references must say where they can be checked:
      // a printed location or an authentic digital copy.
      final untraceable =
          (source == null || !source.isPlaceholder) &&
          r.status != VerificationStatus.placeholder &&
          (r.location == null || r.location!.isEmpty) &&
          r.digitalReference == null;
      if (untraceable) {
        const msg = 'no location and no digitalReference: cannot be checked';
        if (verified || _production) {
          _error('UNTRACEABLE_REFERENCE', where, msg);
        } else {
          _warn('UNTRACEABLE_REFERENCE', where, msg);
        }
      }
      if (verified && !r.status.isVerified) {
        _error('UNVERIFIED_REFERENCE', where, 'reference is ${r.status.json}');
      }
      if (_production && !r.status.isVerified) {
        _error('NOT_VERIFIED', where, 'reference is ${r.status.json}');
      }
    }
  }

  /// Translation completeness, placeholder labelling and a verse-text guard
  /// for one localized text, judged against the content's [status].
  void _checkText(LocalizedText text, String at, VerificationStatus status) {
    final strictTranslations = _production || status.isVerified;
    _checkTranslations(text, at, strict: strictTranslations);
    _checkScript(text, at);

    for (final l in AppLanguage.values) {
      final value = text.of(l);
      if (value == null) continue;
      final where = '$at.${l.code}';
      final labelled = isLabelledPlaceholder(value);
      if (labelled && (_production || status.isVerified)) {
        _error(
          'PLACEHOLDER_TEXT',
          where,
          'placeholder text in ${_production ? 'production' : 'verified'} content',
        );
      } else if (!labelled && status == VerificationStatus.placeholder) {
        _warn(
          'UNLABELLED_PLACEHOLDER',
          where,
          'placeholder content should be labelled',
        );
      }
      if (_looksLikeVerseText(value)) {
        _warn(
          'POSSIBLE_VERSE_TEXT',
          where,
          'heavily vocalised Arabic: check that no Quranic verse text is included',
        );
      }
    }
  }

  /// Who may record each language step (CONTENT_VERIFICATION_WORKFLOW.md
  /// §14): only people; AI and scripts never write history.
  void _checkLanguageStep(ReviewEvent e, String where) {
    final allowed = switch (e.translationStatus!) {
      TranslationStatus.notTranslated => const <ReviewerRole>{},
      TranslationStatus.translated => const {ReviewerRole.translator},
      TranslationStatus.languageReviewed => const {
        ReviewerRole.languageReviewer,
      },
      TranslationStatus.meaningReviewed || TranslationStatus.approved => const {
        ReviewerRole.languageReviewer,
        ReviewerRole.scholar,
      },
    };
    if (!allowed.contains(e.role)) {
      _error(
        'TRANSLATION_ROLE',
        '$where.role',
        '${e.role.json} cannot record ${e.translationStatus!.json}',
      );
    }
  }

  int _missingTexts(Surah surah, AppLanguage l) {
    final texts = [
      surah.overview.text,
      for (final t in [...surah.commands, ...surah.prohibitions]) ...[
        t.title,
        t.explanation,
      ],
    ];
    return texts.where((x) => x.of(l) == null).length;
  }

  /// Script and character integrity of one language value (Phase 12).
  void _checkScript(LocalizedText text, String at) {
    for (final l in AppLanguage.values) {
      final value = text.of(l);
      if (value == null) continue;
      final where = '$at.${l.code}';
      if (_brokenChars.hasMatch(value)) {
        _error(
          'TEXT_INTEGRITY',
          where,
          'replacement, control, zero-width or bidi control characters '
              '(never reverse text by hand; layout direction comes from the '
              'locale)',
        );
      }
      _checkTypography(value, l, where);
      final arabicLetters = _arabicLetter.allMatches(value).length;
      if (l == AppLanguage.ar) {
        if (arabicLetters == 0 || _latinWord.hasMatch(value)) {
          _error(
            'TEXT_INTEGRITY',
            where,
            'Arabic text must be in Arabic script without Latin words',
          );
        }
      } else if (_arabicWord.hasMatch(value)) {
        _error(
          'TEXT_INTEGRITY',
          where,
          '${l.code} text contains Arabic-script words (only ﷺ is allowed)',
        );
      }
    }
    final so = text.so, en = text.en, ar = text.ar;
    if (so != null && en != null && so.length > 20 && so == en) {
      _warn('UNTRANSLATED_TEXT', '$at.so', 'identical to the English text');
    }
    for (final (code, value) in [('so', so), ('en', en)]) {
      if (value != null && value == ar) {
        _error('UNTRANSLATED_TEXT', '$at.$code', 'identical to the Arabic');
      }
    }
  }

  static final _brokenChars = RegExp(
    '[\uFFFD\u202A-\u202E\u2066-\u2069\u0000-\u0008\u000B\u000C'
    '\u000E-\u001F\u007F-\u009F\u200B-\u200F\u2060\uFEFF]',
  );

  /// Phase 13 typography warnings: things a proofreader would fix that do
  /// not change meaning.
  void _checkTypography(String value, AppLanguage l, String where) {
    final problems = <String>[
      if (value != value.trim()) 'leading or trailing space',
      if (value.contains('  ')) 'double space',
      if (_spaceBeforePunct.hasMatch(value)) 'space before punctuation',
      if ('('.allMatches(value).length != ')'.allMatches(value).length)
        'unbalanced parentheses',
      if (l == AppLanguage.ar && _latinPunct.hasMatch(value))
        'Latin comma, semicolon or question mark in Arabic (use ، ؛ ؟)',
      if (l == AppLanguage.ar && _easternDigits.hasMatch(value))
        'Arabic-Indic digits (verse references in the app use 0–9)',
      if (l != AppLanguage.ar && _lowercaseStart.hasMatch(value))
        'starts with a lower-case letter',
    ];
    if (problems.isNotEmpty) {
      _warn('TEXT_TYPOGRAPHY', where, problems.join('; '));
    }
  }

  static final _spaceBeforePunct = RegExp(r'\s[,.;:!?،؛؟]');
  static final _latinPunct = RegExp('[,;?]');
  static final _easternDigits = RegExp('[\u0660-\u0669\u06F0-\u06F9]');
  static final _lowercaseStart = RegExp('^[a-z]');
  static final _arabicLetter = RegExp('[\u0621-\u064A]');
  static final _arabicWord = RegExp('[\u0621-\u064A]{2,}');
  static final _latinWord = RegExp('[A-Za-z]{2,}');

  void _checkTranslations(
    LocalizedText text,
    String at, {
    required bool strict,
  }) {
    for (final l in text.missing) {
      final where = '$at.${l.code}';
      if (strict) {
        _error('MISSING_TRANSLATION', where, 'translation missing');
      } else {
        _warn('MISSING_TRANSLATION', where, 'translation missing');
      }
    }
  }

  /// Heuristic: many Arabic letters with dense tashkeel suggests quoted verse
  /// text. A human decides; this only warns.
  static bool _looksLikeVerseText(String s) {
    var letters = 0;
    var marks = 0;
    for (final r in s.runes) {
      if (r >= 0x0621 && r <= 0x064A) letters++;
      if (r >= 0x064B && r <= 0x0652) marks++;
    }
    return letters >= 30 && marks / letters > 0.5;
  }
}
