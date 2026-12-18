import 'dart:convert';

import 'content_hash.dart';
import 'proofreading.dart' show proofBaselines, revertProofreading;

/// Phase 11 claim-by-claim audit: checks the audit records in
/// `content/audit/claims/NNN.json` against the current Surah files and
/// generates the audit documents from them, so the reports can never claim
/// more than the records show. Pure Dart (used by scripts/content_audit.dart
/// and its test).
///
/// An audit record is an AI-assisted source check of the cited Tafsir text.
/// It is not a human or scholarly review and never changes a verification
/// status.
const Set<String> kClaimResults = {
  'verified',
  'partially_verified',
  'unsupported',
  'incorrect_reference',
};

const Set<String> kReferenceResults = {
  'verified',
  'partially_verified',
  'unsupported',
  'source_unavailable',
  'incorrect_reference',
};

const Set<String> kCorrectionActions = {
  'edited',
  'reference_fixed',
  'reclassified',
  'flag_added',
  'removed',
  'recommend_removal',
  'none_insufficient_evidence',
};

/// Actions that changed the draft (the rest only recommend or record).
const Set<String> kAppliedActions = {
  'edited',
  'reference_fixed',
  'reclassified',
  'flag_added',
  'removed',
};

typedef Json = Map<String, Object?>;

final class AuditIssue {
  const AuditIssue(this.location, this.message);
  final String location;
  final String message;
  @override
  String toString() => '$location: $message';
}

/// Counts for one Surah (or the total).
final class AuditStats {
  int claims = 0;
  int overviews = 0;
  int commands = 0;
  int prohibitions = 0;
  final Map<String, int> results = {for (final r in kClaimResults) r: 0};
  final Map<String, int> references = {for (final r in kReferenceResults) r: 0};
  final Map<String, int> actions = {for (final a in kCorrectionActions) a: 0};
  int corrections = 0; // claims whose draft was changed
  int scholarQuestions = 0; // per-claim questions + Surah open questions
  int sourceDifferences = 0;
  int materialDifferences = 0;
  int classificationIssues = 0;
  int contextIssues = 0;
  int repetitionIssues = 0;

  void add(AuditStats o) {
    claims += o.claims;
    overviews += o.overviews;
    commands += o.commands;
    prohibitions += o.prohibitions;
    for (final e in o.results.entries) {
      results[e.key] = results[e.key]! + e.value;
    }
    for (final e in o.references.entries) {
      references[e.key] = references[e.key]! + e.value;
    }
    for (final e in o.actions.entries) {
      actions[e.key] = actions[e.key]! + e.value;
    }
    corrections += o.corrections;
    scholarQuestions += o.scholarQuestions;
    sourceDifferences += o.sourceDifferences;
    materialDifferences += o.materialDifferences;
    classificationIssues += o.classificationIssues;
    contextIssues += o.contextIssues;
    repetitionIssues += o.repetitionIssues;
  }

  /// Unresolved: open questions plus removals recommended or corrections
  /// that could not be made for lack of evidence.
  int get unresolved =>
      scholarQuestions +
      actions['recommend_removal']! +
      actions['none_insufficient_evidence']!;
}

final class AuditOutput {
  AuditOutput(this.issues, this.documents, this.total, this.perSurah);
  final List<AuditIssue> issues;

  /// Generated file path → content.
  final Map<String, String> documents;
  final AuditStats total;
  final Map<int, AuditStats> perSurah;
}

const String kAuditDisclaimer =
    '> **AI-assisted source audit, not religious approval.** Each record '
    'states what an AI found when it compared a draft claim with the cached '
    'digital Tafsir text it cites. "verified" in these records means '
    '"supporting text was found", nothing more. No person has checked these '
    'records, no qualified scholar has reviewed the content, and every Surah '
    'remains `draft` (blocker B-01). Technical validation, source checking '
    'and religious approval are separate (CONTENT_VERIFICATION_WORKFLOW.md).';

/// [surahFiles] maps a Surah number to its raw JSON; [auditFiles] maps a
/// Surah number to its raw audit record (missing → reported).
AuditOutput buildAudit({
  required Map<int, String> surahFiles,
  required Map<int, String> auditFiles,
  Map<int, String> proofFiles = const {},
}) {
  // Phase 13 proofreading may edit the Arabic after the audit; the audited
  // hash must then match the Arabic as it was before proofreading.
  final baselines = proofBaselines(proofFiles.values);
  final issues = <AuditIssue>[];
  final per = <int, AuditStats>{};
  final total = AuditStats();
  final details = <int, String>{};
  final rows = StringBuffer();
  final claimRows = StringBuffer();
  final corrections = StringBuffer();
  final questions = StringBuffer();
  final differences = StringBuffer();
  final removals = StringBuffer();

  for (var n = 1; n <= 114; n++) {
    final id = n.toString().padLeft(3, '0');
    final rawSurah = surahFiles[n];
    if (rawSurah == null) {
      issues.add(AuditIssue('surahs/$id.json', 'Surah file missing'));
      continue;
    }
    final surah = jsonDecode(rawSurah) as Json;
    final names = surah['names']! as Json;
    final name = '${names['en']} (${names['ar']})';
    final rawAudit = auditFiles[n];
    final stats = AuditStats();
    per[n] = stats;
    if (rawAudit == null) {
      issues.add(
        AuditIssue('content/audit/claims/$id.json', 'no audit record'),
      );
      rows.writeln(
        '| $n | $name | not audited | not audited | not audited | 0 | 0 | 0 '
        '| 0 | 0 | — | — | not reviewed |',
      );
      continue;
    }
    final Json audit;
    try {
      audit = jsonDecode(rawAudit) as Json;
    } on FormatException catch (e) {
      issues.add(AuditIssue('content/audit/claims/$id.json', e.message));
      continue;
    }
    final where = 'content/audit/claims/$id.json';
    if (audit['surah'] != n) {
      issues.add(AuditIssue(where, 'surah ≠ $n'));
    }
    final auditor = '${audit['auditor']}';
    if (!auditor.contains('AI') || !auditor.contains('not a human')) {
      issues.add(
        AuditIssue(where, 'auditor must say it is AI and not a human review'),
      );
    }
    // Later versions are fine if only translations changed (Phase 12): the
    // Arabic, verses, references and classification must still be exactly
    // what was audited.
    final after = audit['contentVersionAfter'];
    final now = surah['contentVersion'];
    if (after is! int || now is! int || after > now) {
      issues.add(
        AuditIssue(
          where,
          'contentVersionAfter $after ≠ file contentVersion $now',
        ),
      );
    } else if (after < now &&
        audit['canonicalHashAfter'] != canonicalHash(surah) &&
        audit['canonicalHashAfter'] !=
            canonicalHash(revertProofreading(surah, baselines, 'ar'))) {
      issues.add(
        AuditIssue(
          where,
          'the Arabic content changed after the audit (v$after → v$now): '
          'update the audit record',
        ),
      );
    }

    // Current claims of the Surah.
    final current = <String, (String, Json)>{
      '$id-overview': ('overview', surah['overview']! as Json),
    };
    for (final section in ['commands', 'prohibitions']) {
      for (final t in (surah[section]! as List).cast<Json>()) {
        current[t['id']! as String] = (section, t);
      }
    }

    final records = (audit['claims'] as List? ?? const []).cast<Json>();
    final seen = <String>{};
    final buf = StringBuffer()
      ..writeln('# Audit record — Surah $n $name')
      ..writeln()
      ..writeln(kAuditDisclaimer)
      ..writeln()
      ..writeln(
        'Audited ${audit['auditDate']} by: ${audit['auditor']}. '
        'contentVersion audited: ${audit['contentVersionAudited']}; '
        'now: ${surah['contentVersion']}. Status: '
        '`${(surah['verification']! as Json)['status']}`. '
        'Source data: `content/audit/claims/$id.json`.',
      )
      ..writeln();

    for (final (i, r) in records.indexed) {
      final claimId = '${r['claimId']}';
      final at = '$where.claims[$i]';
      if (!seen.add(claimId)) {
        issues.add(AuditIssue(at, 'duplicate record for $claimId'));
      }
      final correction = r['correction'] as Json?;
      final action = correction?['action'] as String?;
      final cur = current[claimId];
      if (cur == null && action != 'removed') {
        issues.add(
          AuditIssue(at, '$claimId is not in the Surah file and not removed'),
        );
      }
      if (cur != null && action == 'removed') {
        issues.add(AuditIssue(at, '$claimId marked removed but still present'));
      }
      final result = '${r['result']}';
      if (!kClaimResults.contains(result)) {
        issues.add(AuditIssue('$at.result', 'invalid result "$result"'));
      } else {
        stats.results[result] = stats.results[result]! + 1;
      }
      if (action != null && !kCorrectionActions.contains(action)) {
        issues.add(AuditIssue('$at.correction', 'invalid action "$action"'));
      } else if (action != null) {
        stats.actions[action] = stats.actions[action]! + 1;
        if (kAppliedActions.contains(action)) stats.corrections++;
      }
      final section = '${r['section']}';
      switch (section) {
        case 'overview':
          stats.overviews++;
        case 'commands':
          stats.commands++;
        case 'prohibitions':
          stats.prohibitions++;
        default:
          issues.add(AuditIssue('$at.section', 'invalid section "$section"'));
      }
      stats.claims++;
      final refs = (r['references'] as List? ?? const []).cast<Json>();
      if (refs.isEmpty) {
        issues.add(AuditIssue('$at.references', 'no reference judged'));
      }
      final refCounts = {for (final k in kReferenceResults) k: 0};
      for (final (j, ref) in refs.indexed) {
        final rr = '${ref['result']}';
        if (!kReferenceResults.contains(rr)) {
          issues.add(AuditIssue('$at.references[$j]', 'invalid result "$rr"'));
          continue;
        }
        stats.references[rr] = stats.references[rr]! + 1;
        refCounts[rr] = refCounts[rr]! + 1;
      }
      final cls = (r['classification'] as Json?)?['result'];
      final ctx = (r['context'] as Json?)?['result'];
      final rep = (r['repetition'] as Json?)?['result'];
      if (cls == 'incorrect' || cls == 'needs_scholar') {
        stats.classificationIssues++;
      }
      if (ctx != null && ctx != 'preserved') stats.contextIssues++;
      if (rep != null && rep != 'none') stats.repetitionIssues++;
      final question = r['scholarQuestion'];
      if (question != null && '$question'.trim().isNotEmpty) {
        stats.scholarQuestions++;
        questions.writeln('- **$claimId:** ${_one(question)}');
      }
      if (action == 'removed' || action == 'recommend_removal') {
        removals.writeln(
          '- **$claimId** (${action == 'removed' ? 'removed from the draft' : 'removal recommended'}): '
          '${_one(correction?['problem'])}',
        );
      }

      claimRows.writeln(
        '| [$claimId](reports/audit/$id.md) | $section | $result | '
        '${refCounts['verified']}/${refCounts['partially_verified']}/'
        '${refCounts['unsupported']}/${refCounts['incorrect_reference']}/'
        '${refCounts['source_unavailable']} | ${cls ?? '—'} | ${ctx ?? '—'} '
        '| ${rep ?? '—'} | ${action ?? '—'} |',
      );

      buf.writeln(_claimDetail(claimId, section, r, cur?.$2, refs, correction));
      if (correction != null) {
        corrections.writeln(_correctionEntry(claimId, r, correction));
      }
    }
    for (final missing in current.keys.where((k) => !seen.contains(k))) {
      issues.add(AuditIssue(where, 'no audit record for $missing'));
    }

    final findings = audit['surahFindings'] as Json? ?? const {};
    final diffs = (findings['sourceDifferences'] as List? ?? const [])
        .cast<Json>();
    final open = (findings['openQuestions'] as List? ?? const [])
        .cast<Object?>();
    stats
      ..sourceDifferences = diffs.length
      ..materialDifferences = diffs.where((d) => d['material'] == true).length
      ..scholarQuestions += open.length;
    for (final q in open) {
      questions.writeln('- **Surah $n:** ${_one(q)}');
    }
    for (final d in diffs) {
      differences.writeln(
        '| $n | ${_cell(d['verses'])} | ${_cell((d['sources'] as List?)?.join(', '))} '
        '| ${_cell(d['difference'])} | ${d['material'] == true ? 'yes' : 'no'} |',
      );
    }
    final omissions = '${findings['overviewOmissions'] ?? ''}'.trim();
    buf
      ..writeln('## Surah-level findings')
      ..writeln()
      ..writeln(
        '- **Overview omissions:** ${omissions.isEmpty ? 'none recorded' : _one(omissions)}',
      )
      ..writeln(
        '- **Source differences:** ${diffs.isEmpty ? 'none recorded' : ''}',
      );
    for (final d in diffs) {
      buf.writeln(
        '  - ${_one(d['verses'])} (${(d['sources'] as List?)?.join(', ')}): '
        '${_one(d['difference'])} — material: ${d['material'] == true ? 'yes' : 'no'}',
      );
    }
    buf.writeln('- **Open questions:** ${open.isEmpty ? 'none recorded' : ''}');
    for (final q in open) {
      buf.writeln('  - ${_one(q)}');
    }
    details[n] = buf.toString();

    String sectionStatus(String key) {
      final items = records.where((r) => r['section'] == key).toList();
      if (key != 'overview' &&
          (surah[key]! as List).isEmpty &&
          items.every(
            (r) => (r['correction'] as Json?)?['action'] == 'removed',
          )) {
        return items.isEmpty ? 'empty (undeclared)' : 'emptied by audit';
      }
      final c = {for (final k in kClaimResults) k: 0};
      for (final r in items) {
        final k = '${r['result']}';
        if (c.containsKey(k)) c[k] = c[k]! + 1;
      }
      final parts = [
        if (c['verified']! > 0) '${c['verified']} supported',
        if (c['partially_verified']! > 0) '${c['partially_verified']} partial',
        if (c['unsupported']! > 0) '${c['unsupported']} unsupported',
        if (c['incorrect_reference']! > 0)
          '${c['incorrect_reference']} wrong ref',
      ];
      return parts.isEmpty ? 'no record' : parts.join(', ');
    }

    final sourceIssues = stats.references['source_unavailable']!;
    rows.writeln(
      '| $n | $name | ${sectionStatus('overview')} | ${sectionStatus('commands')} '
      '| ${sectionStatus('prohibitions')} | ${stats.claims} '
      '| ${stats.results['verified']} | ${stats.results['partially_verified']} '
      '| ${stats.results['unsupported']} | ${stats.references['incorrect_reference']} '
      '| ${sourceIssues == 0 ? 'none' : '$sourceIssues unavailable'} '
      '| ${stats.corrections} applied, ${stats.unresolved} open '
      '| not reviewed (B-01) |',
    );
    total.add(stats);
  }

  String totals(AuditStats t) => [
    '| Measure | Count |',
    '|---------|------:|',
    '| Surahs with an audit record | ${per.values.where((s) => s.claims > 0).length} / 114 |',
    '| Claims audited | ${t.claims} |',
    '| — overviews | ${t.overviews} |',
    '| — commands and guidance | ${t.commands} |',
    '| — prohibitions and warnings | ${t.prohibitions} |',
    '| Claims: supporting text found (`verified`) | ${t.results['verified']} |',
    '| Claims: partially supported | ${t.results['partially_verified']} |',
    '| Claims: unsupported | ${t.results['unsupported']} |',
    '| Claims: incorrect reference | ${t.results['incorrect_reference']} |',
    '| References judged | ${t.references.values.fold(0, (a, b) => a + b)} |',
    '| — verified | ${t.references['verified']} |',
    '| — partially verified | ${t.references['partially_verified']} |',
    '| — unsupported | ${t.references['unsupported']} |',
    '| — incorrect reference | ${t.references['incorrect_reference']} |',
    '| — source unavailable | ${t.references['source_unavailable']} |',
    '| Classification problems found | ${t.classificationIssues} |',
    '| Context problems found | ${t.contextIssues} |',
    '| Repetition problems found | ${t.repetitionIssues} |',
    '| Claims corrected in the draft | ${t.corrections} |',
    for (final a in kCorrectionActions) '| — action `$a` | ${t.actions[a]} |',
    '| Source differences recorded | ${t.sourceDifferences} (material: ${t.materialDifferences}) |',
    '| Open scholar questions | ${t.scholarQuestions} |',
    '| Unresolved issues (questions + removals recommended + no-evidence) | ${t.unresolved} |',
  ].join('\n');

  const generated =
      '<!-- Generated by `dart run scripts/content_audit.dart` from '
      'content/audit/claims/*.json and assets/data. Do not edit by hand. -->';

  final docs = <String, String>{
    'CONTENT_VERIFICATION_MATRIX.md': [
      '# CONTENT_VERIFICATION_MATRIX — Phase 11 audit, all 114 Surahs',
      '',
      generated,
      '',
      kAuditDisclaimer,
      '',
      'Section columns count claim results **before** correction. "Incorrect refs" counts references. '
          '"Corrections" = claims changed in the draft, and open items (scholar questions, '
          'removals recommended, corrections not made for lack of evidence). Detail per Surah: '
          '`reports/audit/NNN.md`.',
      '',
      '## Totals',
      '',
      totals(total),
      '',
      '## Matrix',
      '',
      '| # | Surah | Overview | Commands | Prohibitions | Claims | Verified | Partial | Unsupported | Incorrect refs | Source access | Corrections | Qualified human review |',
      '|--:|-------|----------|----------|--------------|------:|------:|------:|------:|------:|-------|-------|-------|',
      rows.toString().trimRight(),
      '',
    ].join('\n'),
    'CONTENT_CLAIM_AUDIT.md': [
      '# CONTENT_CLAIM_AUDIT — claim-by-claim audit records',
      '',
      generated,
      '',
      kAuditDisclaimer,
      '',
      'One row per audited claim. "Refs" = references judged verified / partially verified / '
          'unsupported / incorrect reference / source unavailable. The full record of each claim '
          '(original claim, every reference with its location and evidence, classification, '
          'context, repetition, correction and notes) is in `reports/audit/NNN.md`; the source '
          'data is `content/audit/claims/NNN.json`.',
      '',
      '## Totals',
      '',
      totals(total),
      '',
      '## Claims',
      '',
      '| Claim | Section | Result | Refs V/P/U/I/S | Classification | Context | Repetition | Correction |',
      '|-------|---------|--------|----------------|----------------|---------|------------|------------|',
      claimRows.toString().trimRight(),
      '',
    ].join('\n'),
    'CONTENT_CORRECTIONS_LOG.md': [
      '# CONTENT_CORRECTIONS_LOG — Phase 11 corrections, removals and recommendations',
      '',
      generated,
      '',
      kAuditDisclaimer,
      '',
      'Every correction object in the audit records, with the original claim as it was before '
          'Phase 11 and the corrected wording. The pre-audit files are also preserved in git '
          '(commit `c8c277e`). Changed Surahs have `contentVersion` raised by 1. Corrections are '
          'AI proposals applied to drafts: they need the same scholarly review as the rest.',
      '',
      corrections.isEmpty
          ? '_No corrections recorded._'
          : corrections.toString().trimRight(),
      '',
    ].join('\n'),
    'reports/audit/OPEN_QUESTIONS.md': [
      '# Open questions, source differences and removals (Phase 11)',
      '',
      generated,
      '',
      kAuditDisclaimer,
      '',
      '## Questions for the scholar',
      '',
      questions.isEmpty ? '_None recorded._' : questions.toString().trimRight(),
      '',
      '## Differences between the approved sources',
      '',
      '| Surah | Verses | Sources | Difference | Material |',
      '|------:|--------|---------|------------|----------|',
      differences.toString().trimRight(),
      '',
      '## Removed or recommended for removal',
      '',
      removals.isEmpty ? '_None._' : removals.toString().trimRight(),
      '',
    ].join('\n'),
    for (final e in details.entries)
      'reports/audit/${e.key.toString().padLeft(3, '0')}.md':
          '$generated\n\n${e.value.trimRight()}\n',
  };
  return AuditOutput(issues, docs, total, per);
}

String _one(Object? text) =>
    '${text ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim();

String _cell(Object? text) => _one(text).replaceAll('|', '/');

String _lt(Object? m, String lang) => m is Map ? _one(m[lang]) : '';

String _claimDetail(
  String claimId,
  String section,
  Json r,
  Json? current,
  List<Json> refs,
  Json? correction,
) {
  final b = StringBuffer()
    ..writeln('## $claimId ($section) — ${r['result']}')
    ..writeln();
  final o = r['original'] as Json? ?? const {};
  if (o['type'] != null) {
    b.writeln(
      '- **Original classification:** `${o['type']}`'
      '${o['nature'] != null ? ', nature `${o['nature']}`' : ''}'
      '${(o['flags'] as List?)?.isNotEmpty ?? false ? ', flags ${(o['flags']! as List).join(', ')}' : ''}'
      '${o['verses'] != null ? '; verses ${o['verses']}' : ''}',
    );
  }
  if (o['title'] is Map) {
    b
      ..writeln('- **Original title (ar):** ${_lt(o['title'], 'ar')}')
      ..writeln('- **Original title (en):** ${_lt(o['title'], 'en')}');
  }
  b
    ..writeln('- **Original claim (ar):** ${_lt(o['text'], 'ar')}')
    ..writeln('- **Original claim (en):** ${_lt(o['text'], 'en')}')
    ..writeln()
    ..writeln('| # | Source | Cited | Location read | Result | Evidence |')
    ..writeln('|--:|--------|-------|---------------|--------|----------|');
  for (final ref in refs) {
    b.writeln(
      '| ${ref['index']} | ${ref['sourceId']} | ${_cell(ref['cited'])} | '
      '${_cell(ref['location'])} | ${ref['result']} | ${_cell(ref['evidence'])} |',
    );
  }
  final extra = (r['additionalSourcesChecked'] as List? ?? const [])
      .cast<Json>();
  b.writeln();
  if (extra.isNotEmpty) {
    b.writeln('- **Additional sources read:**');
    for (final x in extra) {
      b.writeln('  - ${x['sourceId']} ${x['entry']}: ${_one(x['finding'])}');
    }
  }
  for (final (label, key) in [
    ('Classification', 'classification'),
    ('Context', 'context'),
    ('Repetition', 'repetition'),
  ]) {
    final m = r[key] as Json?;
    if (m == null) continue;
    final with_ = (m['with'] as List?)?.join(', ') ?? '';
    final note = _one(m['note']);
    b.writeln(
      '- **$label:** ${m['result']}'
      '${with_.isNotEmpty ? ' (with $with_)' : ''}'
      '${note.isNotEmpty ? ' — $note' : ''}',
    );
  }
  if (correction != null) {
    b.writeln(
      '- **Correction (${correction['action']}):** ${_one(correction['problem'])}',
    );
    final ev = _one(correction['evidence']);
    if (ev.isNotEmpty) b.writeln('  - Evidence: $ev');
    final after = correction['after'] as Json?;
    if (after != null) {
      if (after['type'] != null) {
        b.writeln('  - Type after: `${after['type']}`');
      }
      if (after['verses'] != null) {
        b.writeln('  - Verses after: ${after['verses']}');
      }
      if (after['title'] is Map) {
        b.writeln(
          '  - Title after (ar / en): ${_lt(after['title'], 'ar')} / ${_lt(after['title'], 'en')}',
        );
      }
      if (after['text'] is Map) {
        b
          ..writeln('  - Text after (ar): ${_lt(after['text'], 'ar')}')
          ..writeln('  - Text after (en): ${_lt(after['text'], 'en')}');
      }
    }
  }
  final q = r['scholarQuestion'];
  if (q != null && '$q'.trim().isNotEmpty) {
    b.writeln('- **Question for the scholar:** ${_one(q)}');
  }
  final notes = _one(r['notes']);
  if (notes.isNotEmpty) b.writeln('- **Notes:** $notes');
  if (current == null) {
    b.writeln('- **Current draft:** removed from the Surah file.');
  } else if (current['type'] != null) {
    final refsNow = (current['references']! as List)
        .cast<Json>()
        .map((x) {
          final v = x['verses']! as Json;
          return '${x['sourceId']} ${x['surah']}:${v['from']}${v['to'] != v['from'] ? '-${v['to']}' : ''}';
        })
        .join('; ');
    b.writeln(
      '- **Current draft:** `${current['type']}`; references: $refsNow',
    );
  }
  return b.toString();
}

String _correctionEntry(String claimId, Json r, Json c) {
  final o = r['original'] as Json? ?? const {};
  final after = c['after'] as Json?;
  final b = StringBuffer()
    ..writeln('## $claimId — ${c['action']}')
    ..writeln()
    ..writeln('- **Problem:** ${_one(c['problem'])}')
    ..writeln('- **Evidence:** ${_one(c['evidence'])}');
  final fields = (c['changedFields'] as List?)?.join(', ') ?? '';
  if (fields.isNotEmpty) b.writeln('- **Changed fields:** $fields');
  b.writeln(
    '- **Before:** `${o['type'] ?? 'overview'}`'
    '${o['verses'] != null ? ', verses ${o['verses']}' : ''}',
  );
  if (o['title'] is Map) {
    b.writeln(
      '  - Title (ar / en): ${_lt(o['title'], 'ar')} / ${_lt(o['title'], 'en')}',
    );
  }
  b
    ..writeln('  - Text (ar): ${_lt(o['text'], 'ar')}')
    ..writeln('  - Text (en): ${_lt(o['text'], 'en')}');
  if (after == null) {
    b.writeln('- **After:** no change applied');
  } else {
    b.writeln(
      '- **After:** `${after['type'] ?? o['type'] ?? 'overview'}`'
      '${after['verses'] != null ? ', verses ${after['verses']}' : ''}',
    );
    if (after['title'] is Map) {
      b.writeln(
        '  - Title (ar / en): ${_lt(after['title'], 'ar')} / ${_lt(after['title'], 'en')}',
      );
    }
    if (after['text'] is Map) {
      b
        ..writeln('  - Text (ar): ${_lt(after['text'], 'ar')}')
        ..writeln('  - Text (en): ${_lt(after['text'], 'en')}');
    }
  }
  return b.toString();
}
