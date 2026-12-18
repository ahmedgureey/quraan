import 'dart:convert';

import 'content_hash.dart';
import 'proofreading.dart'
    show kAiTracks, kHumanTracks, kProofStatuses, proofBaselines;

/// Phase 12 cross-language review: checks the review records in
/// `content/translation/review/NNN.json` against the current Surah files and
/// generates the translation documents from them (TRANSLATION_VERIFICATION_
/// MATRIX.md, TRANSLATION_ISSUES_LOG.md, reports/translation/NNN.md), so the
/// reports can never claim more than the records show. Pure Dart (used by
/// scripts/translation_review.dart and its test).
///
/// A review record is an AI-assisted comparison of the Somali and English
/// with the Arabic master text. It is not a human language or meaning review
/// and never changes a translation status.
const Set<String> kTranslationResults = {'equivalent', 'corrected', 'open'};
const Set<String> kArabicResults = {'ok', 'corrected', 'open'};

const Set<String> kIssueTypes = {
  'omitted_qualification',
  'added_interpretation',
  'intensity_change',
  'classification_mismatch',
  'mistranslation',
  'misleading',
  'terminology',
  'grammar',
  'spelling',
  'punctuation',
  'style',
  'untranslated',
  'verse_wording',
  'diacritics',
  'unresolved_religious',
};

/// Types that change or risk changing the religious meaning.
const Set<String> kMeaningTypes = {
  'omitted_qualification',
  'added_interpretation',
  'intensity_change',
  'classification_mismatch',
  'mistranslation',
  'misleading',
  'verse_wording',
  'unresolved_religious',
};

const String kTranslationDisclaimer =
    '> **AI-assisted review, not a human review.** These records compare the '
    'Somali and English with the Arabic master text and check the language of '
    'all three. An AI did this; no translator, language reviewer or scholar '
    'has reviewed any of it. No translation is `language_reviewed`, '
    '`meaning_reviewed` or `approved`, and the Arabic itself is an unapproved '
    'draft (CONTENT_RELEASE_READINESS.md).';

typedef Json = Map<String, Object?>;

final class TranslationIssue {
  const TranslationIssue(this.location, this.message);
  final String location;
  final String message;
  @override
  String toString() => '$location: $message';
}

/// Counts for one Surah (or the total).
final class TranslationStats {
  int items = 0;
  int unresolvedReligious = 0;
  int terminology = 0; // glossary "avoid" hits in the current text
  int staleLinks = 0; // translation records whose sourceHash is outdated
  final Map<String, Map<String, int>> results = {
    'so': {for (final r in kTranslationResults) r: 0},
    'en': {for (final r in kTranslationResults) r: 0},
    'ar': {for (final r in kArabicResults) r: 0},
  };
  final Map<String, int> fixed = {'so': 0, 'en': 0, 'ar': 0};
  final Map<String, int> open = {'so': 0, 'en': 0, 'ar': 0};
  int major = 0;
  int minor = 0;
  final Map<String, int> types = {for (final t in kIssueTypes) t: 0};

  int get issues => fixed.values.fold(0, (a, b) => a + b) + openTotal;
  int get openTotal => open.values.fold(0, (a, b) => a + b);

  void add(TranslationStats o) {
    items += o.items;
    unresolvedReligious += o.unresolvedReligious;
    terminology += o.terminology;
    staleLinks += o.staleLinks;
    for (final l in results.keys) {
      for (final e in o.results[l]!.entries) {
        results[l]![e.key] = results[l]![e.key]! + e.value;
      }
      fixed[l] = fixed[l]! + o.fixed[l]!;
      open[l] = open[l]! + o.open[l]!;
    }
    major += o.major;
    minor += o.minor;
    for (final e in o.types.entries) {
      types[e.key] = types[e.key]! + e.value;
    }
  }

  Json toJson() => {
    'items': items,
    'results': results,
    'issuesFixed': fixed,
    'issuesOpen': open,
    'major': major,
    'minor': minor,
    'types': types,
    'unresolvedReligious': unresolvedReligious,
    'terminologyFindings': terminology,
    'staleSourceLinks': staleLinks,
  };
}

final class TranslationOutput {
  TranslationOutput(this.issues, this.documents, this.total, this.perSurah);

  /// Problems with the records themselves (the `--check` failures).
  final List<TranslationIssue> issues;

  /// Generated documents: path → content.
  final Map<String, String> documents;
  final TranslationStats total;
  final Map<int, TranslationStats> perSurah;
}

/// Glossary "avoid" patterns per language (content/translation/glossary.json).
final class _Avoid {
  _Avoid(this.termId, this.language, this.preferred, String pattern)
    : regex = RegExp('(?<![\\w\'])(?:$pattern)(?![\\w])', caseSensitive: false);
  final String termId;
  final String language;
  final String preferred;
  final RegExp regex;
}

TranslationOutput buildTranslationReview({
  required Map<int, String> surahFiles,
  required Map<int, String> reviewFiles,
  String? glossary,
  Map<int, String> proofFiles = const {},
}) {
  final issues = <TranslationIssue>[];
  // Phase 13 proofreading may edit a field after this review; the review
  // must then match the text as it was before proofreading.
  final baselines = proofBaselines(proofFiles.values);
  final perSurah = <int, TranslationStats>{};
  final total = TranslationStats();
  final avoid = <_Avoid>[];
  if (glossary != null) {
    final g = jsonDecode(glossary) as Json;
    for (final t in (g['terms']! as List).cast<Json>()) {
      final a = t['avoid']! as Json;
      for (final l in ['so', 'en']) {
        for (final p in (a[l] as List? ?? const []).cast<String>()) {
          avoid.add(_Avoid(t['id']! as String, l, t[l]! as String, p));
        }
      }
    }
  }

  final matrixRows = <String>[];
  final logRows = <String>[];
  final openRows = <String>[];
  final termRows = <String>[];
  final documents = <String, String>{};

  for (var n = 1; n <= 114; n++) {
    final id = n.toString().padLeft(3, '0');
    final surahRaw = surahFiles[n];
    if (surahRaw == null) {
      issues.add(TranslationIssue('surahs/$id.json', 'Surah file missing'));
      continue;
    }
    final surah = jsonDecode(surahRaw) as Json;
    final name = (surah['names']! as Json)['en'];
    final stats = perSurah[n] = TranslationStats();
    final translations =
        (surah['verification']! as Json)['translations']! as Json;
    final canonical = canonicalHash(surah);
    for (final l in ['so', 'ar', 'en']) {
      final rec = translations[l]! as Json;
      if (rec['status'] != 'not_translated' && rec['sourceHash'] != canonical) {
        stats.staleLinks++;
      }
    }

    // Current texts per claim: claimId → (kind, field → language → text).
    final claims = <String, Map<String, Json>>{
      '$id-overview': {'text': (surah['overview']! as Json)['text']! as Json},
    };
    for (final section in ['commands', 'prohibitions']) {
      for (final t in (surah[section]! as List).cast<Json>()) {
        claims[t['id']! as String] = {
          'title': t['title']! as Json,
          'explanation': t['explanation']! as Json,
        };
      }
    }

    // Glossary findings in the current Somali and English.
    for (final e in claims.entries) {
      for (final f in e.value.entries) {
        for (final a in avoid) {
          final text = f.value[a.language];
          if (text is! String) continue;
          for (final m in a.regex.allMatches(text)) {
            stats.terminology++;
            termRows.add(
              '| ${e.key} | ${f.key} | ${a.language} | "${m[0]}" | '
              '${a.preferred} (${a.termId}) |',
            );
          }
        }
      }
    }

    final reviewRaw = reviewFiles[n];
    final where = 'content/translation/review/$id.json';
    if (reviewRaw == null) {
      issues.add(TranslationIssue(where, 'no review record'));
      matrixRows.add(_matrixRow(n, name, surah, translations, null, stats));
      continue;
    }
    final review = jsonDecode(reviewRaw) as Json;
    if (review['surah'] != n) issues.add(TranslationIssue(where, 'surah ≠ $n'));
    final reviewer = '${review['reviewer']}';
    if (!reviewer.contains('AI') || !reviewer.contains('not a human')) {
      issues.add(
        TranslationIssue(where, 'reviewer must say it is AI and not a human'),
      );
    }

    final report = StringBuffer()
      ..writeln('# Translation review — Surah $n $name')
      ..writeln()
      ..writeln(kTranslationDisclaimer)
      ..writeln()
      ..writeln(
        'Reviewed ${review['reviewDate']} by: $reviewer. Source language: '
        '`${review['sourceLanguage']}`. contentVersion now: '
        '${surah['contentVersion']}. Source data: `$where`.',
      )
      ..writeln();

    final seen = <String>{};
    for (final (i, item)
        in (review['items'] as List? ?? const []).cast<Json>().indexed) {
      final at = '$where items[$i]';
      final claimId = item['claimId'];
      final current = claims[claimId];
      if (current == null) {
        issues.add(TranslationIssue(at, 'unknown claim $claimId'));
        continue;
      }
      if (!seen.add(claimId! as String)) {
        issues.add(TranslationIssue(at, 'duplicate item for $claimId'));
      }
      stats.items++;
      final unresolved = item['unresolvedReligious'] == true;
      if (unresolved) stats.unresolvedReligious++;

      final result = item['result'] as Json? ?? const {};
      final itemIssues = (item['issues'] as List? ?? const []).cast<Json>();
      // Last fixed issue per language/field must match the current text.
      final lastAfter = <String, String>{};
      final hasFixed = <String>{};
      final hasOpen = <String>{};
      report
        ..writeln(
          '## $claimId${unresolved ? ' — unresolved religious issue' : ''}',
        )
        ..writeln();
      if (itemIssues.isEmpty) {
        report
          ..writeln('No issue found in so/en/ar.')
          ..writeln();
      }
      for (final (j, iss) in itemIssues.indexed) {
        final iw = '$at.issues[$j]';
        final lang = iss['language'];
        final field = iss['field'];
        final types = (iss['types'] as List? ?? const []).cast<Object?>();
        final status = iss['status'];
        final severity = iss['severity'];
        if (lang is! String || !stats.results.containsKey(lang)) {
          issues.add(TranslationIssue(iw, 'invalid language $lang'));
          continue;
        }
        if (field is! String || !current.containsKey(field)) {
          issues.add(TranslationIssue(iw, 'invalid field $field'));
          continue;
        }
        if (types.isEmpty || !types.every(kIssueTypes.contains)) {
          issues.add(TranslationIssue(iw, 'invalid types $types'));
        }
        if (severity != 'major' && severity != 'minor') {
          issues.add(TranslationIssue(iw, 'invalid severity $severity'));
        } else if (severity == 'major') {
          stats.major++;
        } else {
          stats.minor++;
        }
        if (severity == 'minor' && types.any(kMeaningTypes.contains)) {
          issues.add(
            TranslationIssue(iw, 'meaning-related types must be major'),
          );
        }
        for (final t in types.whereType<String>()) {
          if (stats.types.containsKey(t)) stats.types[t] = stats.types[t]! + 1;
        }
        final key = '$lang/$field';
        if (status == 'fixed') {
          final before = iss['before'], after = iss['after'];
          if (before is! String || after is! String || before == after) {
            issues.add(
              TranslationIssue(iw, 'a fixed issue needs before and after'),
            );
          } else {
            lastAfter[key] = after;
          }
          stats.fixed[lang] = stats.fixed[lang]! + 1;
          hasFixed.add(lang);
        } else if (status == 'open') {
          if (iss.containsKey('after')) {
            issues.add(TranslationIssue(iw, 'an open issue has no after'));
          }
          stats.open[lang] = stats.open[lang]! + 1;
          hasOpen.add(lang);
        } else {
          issues.add(TranslationIssue(iw, 'invalid status $status'));
          continue;
        }
        if (lang == 'ar' &&
            status == 'fixed' &&
            types.any(kMeaningTypes.contains)) {
          issues.add(
            TranslationIssue(
              iw,
              'the Arabic is canonical: meaning problems stay open for the '
              'scholar',
            ),
          );
        }
        final typeText = types.join(', ');
        final note = _cell('${iss['note'] ?? ''}');
        logRows.add(
          '| $claimId | $lang | $field | $typeText | $severity | $status | '
          '$note |',
        );
        if (status == 'open') {
          final rewritten = baselines.containsKey('$claimId|$lang|$field');
          openRows.add(
            '| $claimId | $lang | $field | $typeText | $note'
            '${rewritten ? ' (field edited in Phase 13 proofreading: see LANGUAGE_CORRECTIONS_LOG.md)' : ''} |',
          );
        }
        report.writeln(
          '- **$lang · $field** — $typeText ($severity, $status): '
          '${iss['note'] ?? ''}',
        );
        if (status == 'fixed') {
          report
            ..writeln('  - Before: ${_inline(iss['before'])}')
            ..writeln('  - After: ${_inline(iss['after'])}');
        }
      }
      if (itemIssues.isNotEmpty) report.writeln();
      for (final e in lastAfter.entries) {
        final parts = e.key.split('/');
        if (current[parts[1]]![parts[0]] != e.value &&
            baselines['$claimId|${parts[0]}|${parts[1]}'] != e.value) {
          issues.add(
            TranslationIssue(
              at,
              '${e.key}: text changed after the review (the record no longer '
              'matches the file)',
            ),
          );
        }
      }
      for (final l in ['so', 'en', 'ar']) {
        final allowed = l == 'ar' ? kArabicResults : kTranslationResults;
        final r = result[l];
        final expected = hasOpen.contains(l)
            ? 'open'
            : hasFixed.contains(l)
            ? 'corrected'
            : (l == 'ar' ? 'ok' : 'equivalent');
        if (r is! String || !allowed.contains(r)) {
          issues.add(TranslationIssue(at, 'invalid result.$l $r'));
          continue;
        }
        if (r != expected) {
          issues.add(
            TranslationIssue(
              at,
              'result.$l is $r but its issues say $expected',
            ),
          );
        }
        stats.results[l]![r] = stats.results[l]![r]! + 1;
      }
    }
    for (final c in claims.keys) {
      if (!seen.contains(c)) {
        issues.add(TranslationIssue(where, 'no review item for $c'));
      }
    }
    final notes = (review['surahNotes'] as List? ?? const []).cast<Object?>();
    if (notes.isNotEmpty) {
      report.writeln('## Surah notes\n');
      for (final x in notes) {
        report.writeln('- $x');
      }
      report.writeln();
    }
    documents['reports/translation/$id.md'] = report.toString();
    matrixRows.add(_matrixRow(n, name, surah, translations, review, stats));
    total.add(stats);
  }

  documents['TRANSLATION_VERIFICATION_MATRIX.md'] = _matrix(
    matrixRows,
    total,
    _proofSummary(proofFiles),
  );
  documents['TRANSLATION_ISSUES_LOG.md'] = _log(
    logRows,
    openRows,
    termRows,
    total,
  );
  return TranslationOutput(issues, documents, total, perSurah);
}

String _matrixRow(
  int n,
  Object? name,
  Json surah,
  Json translations,
  Json? review,
  TranslationStats s,
) {
  String status(String l) => '${(translations[l]! as Json)['status']}';
  String res(String l) {
    final r = s.results[l]!;
    return l == 'ar'
        ? '${r['ok']}/${r['corrected']}/${r['open']}'
        : '${r['equivalent']}/${r['corrected']}/${r['open']}';
  }

  return '| $n | $name | ${review == null ? '**missing**' : s.items} '
      '| ${status('so')} · ${res('so')} '
      '| ${status('ar')} · ${res('ar')} '
      '| ${status('en')} · ${res('en')} '
      '| ${s.fixed.values.fold(0, (a, b) => a + b)} (${s.major} major) '
      '| ${s.openTotal} | ${s.unresolvedReligious} | ${s.terminology} '
      '| ${s.staleLinks == 0 ? 'current' : '**${s.staleLinks} stale**'} '
      '| ${surah['contentVersion']} |';
}

String _matrix(List<String> rows, TranslationStats t, String proof) {
  final b = StringBuffer()
    ..writeln('# TRANSLATION_VERIFICATION_MATRIX — 114 Surahs × 3 languages')
    ..writeln()
    ..writeln(
      'Generated by `dart run scripts/translation_review.dart` from '
      '`content/translation/review/` and `assets/data/surahs/`. Do not edit '
      'by hand.',
    )
    ..writeln()
    ..writeln(kTranslationDisclaimer)
    ..writeln()
    ..write(proof)
    ..writeln('## Totals')
    ..writeln()
    ..writeln('| Measure | Somali | Arabic (master) | English |')
    ..writeln('|---------|-------:|----------------:|--------:|')
    ..writeln(
      '| Claims compared with the Arabic | ${t.items} | ${t.items} | ${t.items} |',
    )
    ..writeln(
      '| Equivalent / OK (no issue) | ${t.results['so']!['equivalent']} '
      '| ${t.results['ar']!['ok']} | ${t.results['en']!['equivalent']} |',
    )
    ..writeln(
      '| Corrected | ${t.results['so']!['corrected']} '
      '| ${t.results['ar']!['corrected']} | ${t.results['en']!['corrected']} |',
    )
    ..writeln(
      '| Open (needs a person) | ${t.results['so']!['open']} '
      '| ${t.results['ar']!['open']} | ${t.results['en']!['open']} |',
    )
    ..writeln(
      '| Issues fixed | ${t.fixed['so']} | ${t.fixed['ar']} | ${t.fixed['en']} |',
    )
    ..writeln(
      '| Issues open | ${t.open['so']} | ${t.open['ar']} | ${t.open['en']} |',
    )
    ..writeln()
    ..writeln(
      'Issues: ${t.issues} (${t.major} major, ${t.minor} minor). Claims with '
      'an unresolved religious issue: ${t.unresolvedReligious}. Glossary '
      '"avoid" forms still in the text: ${t.terminology}. Stale source links: '
      '${t.staleLinks}.',
    )
    ..writeln()
    ..writeln('Issue types:')
    ..writeln()
    ..writeln('| Type | Count |')
    ..writeln('|------|------:|');
  for (final e in t.types.entries.where((e) => e.value > 0)) {
    b.writeln('| ${e.key} | ${e.value} |');
  }
  b
    ..writeln()
    ..writeln('## Per Surah')
    ..writeln()
    ..writeln(
      'Language columns: translation status · claims equivalent (ar: ok) / '
      'corrected / open. "Source link" = the Somali, Arabic and English '
      'records point at the current Arabic (`sourceHash`).',
    )
    ..writeln()
    ..writeln(
      '| # | Surah | Claims | Somali | Arabic | English | Fixed | Open '
      '| Unresolved religious | Glossary | Source link | Version |',
    )
    ..writeln(
      '|--:|-------|-------:|--------|--------|---------|------:|-----:'
      '|------:|------:|--------|------:|',
    );
  rows.forEach(b.writeln);
  return b.toString();
}

String _log(
  List<String> rows,
  List<String> open,
  List<String> terms,
  TranslationStats t,
) {
  final b = StringBuffer()
    ..writeln('# TRANSLATION_ISSUES_LOG — Phase 12')
    ..writeln()
    ..writeln(
      'Generated by `dart run scripts/translation_review.dart`. Every issue '
      'found in the cross-language review. The exact text before and after '
      'each correction is in `reports/translation/NNN.md` (from '
      '`content/translation/review/NNN.json`).',
    )
    ..writeln()
    ..writeln(kTranslationDisclaimer)
    ..writeln()
    ..writeln(
      '${t.issues} issues: ${t.fixed.values.fold(0, (a, b) => a + b)} fixed, '
      '${t.openTotal} open; ${t.major} major, ${t.minor} minor.',
    )
    ..writeln()
    ..writeln(
      '## 1. Open issues (need a translator, language reviewer or scholar)',
    )
    ..writeln()
    ..writeln('| Claim | Lang | Field | Types | Note |')
    ..writeln('|-------|------|-------|-------|------|');
  open.forEach(b.writeln);
  if (open.isEmpty) b.writeln('| — | | | | none |');
  b
    ..writeln()
    ..writeln('## 2. Glossary forms to check')
    ..writeln()
    ..writeln(
      'Forms listed under "avoid" in `content/translation/glossary.json` '
      '(MULTILINGUAL_GLOSSARY.md) that are still in the text.',
    )
    ..writeln()
    ..writeln('| Claim | Field | Lang | Found | Preferred |')
    ..writeln('|-------|-------|------|-------|-----------|');
  terms.forEach(b.writeln);
  if (terms.isEmpty) b.writeln('| — | | | | none |');
  b
    ..writeln()
    ..writeln('## 3. All issues')
    ..writeln()
    ..writeln('| Claim | Lang | Field | Types | Severity | Status | Note |')
    ..writeln('|-------|------|-------|-------|----------|--------|------|');
  rows.forEach(b.writeln);
  return b.toString();
}

String _cell(String s) => s.replaceAll('|', '\\|').replaceAll('\n', ' ').trim();

String _inline(Object? s) => '${s ?? ''}'.replaceAll('\n', ' ');

/// Phase 13 proofreading status per track (Surah counts), from
/// content/proofreading/. Details: LANGUAGE_CORRECTIONS_LOG.md.
String _proofSummary(Map<int, String> proofFiles) {
  if (proofFiles.isEmpty) return '';
  final tracks = [...kAiTracks, ...kHumanTracks];
  final counts = {
    for (final t in tracks) t: {for (final s in kProofStatuses) s: 0},
  };
  for (final raw in proofFiles.values) {
    final Json r;
    try {
      r = jsonDecode(raw) as Json;
    } on FormatException {
      continue;
    }
    final st = r['status'] as Json? ?? const {};
    for (final t in tracks) {
      final v = st[t];
      if (v is String && counts[t]!.containsKey(v)) {
        counts[t]![v] = counts[t]![v]! + 1;
      }
    }
  }
  final b = StringBuffer()
    ..writeln('## Phase 13 proofreading status (Surahs per status)')
    ..writeln()
    ..writeln(
      'AI proofreading records: `content/proofreading/`; every correction: '
      'LANGUAGE_CORRECTIONS_LOG.md. Missing records: '
      '${114 - proofFiles.length}.',
    )
    ..writeln()
    ..writeln('| Track | ${kProofStatuses.join(' | ')} |')
    ..writeln('|-------|${kProofStatuses.map((_) => '---:').join('|')}|');
  for (final t in tracks) {
    b.writeln(
      '| $t | ${kProofStatuses.map((s) => counts[t]![s]).join(' | ')} |',
    );
  }
  return (b..writeln()).toString();
}
