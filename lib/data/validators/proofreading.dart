import 'dart:convert';

/// Phase 13 proofreading: checks the proofreading records in
/// `content/proofreading/NNN.json` against the current Surah files and
/// generates LANGUAGE_CORRECTIONS_LOG.md and reports/proofreading/NNN.md from
/// them, so the reports can never claim more than the records show. Pure Dart
/// (used by scripts/proofreading.dart and its test).
///
/// A proofreading record is an AI-assisted linguistic edit of the Somali,
/// Arabic and English text. It is not a human language review and not a
/// religious meaning review, and it never changes a verification or
/// translation status.
typedef Json = Map<String, Object?>;

/// Status values for each proofreading track (owner's Phase 13 list).
const List<String> kProofStatuses = [
  'pending',
  'in_progress',
  'corrected',
  'language_reviewed',
  'meaning_reviewed',
  'approved',
];

/// Tracks AI may complete, and the human tracks it may not.
const List<String> kAiTracks = ['so', 'ar', 'en', 'crossLanguage'];
const List<String> kHumanTracks = ['languageReview', 'meaningReview'];

/// Highest status an AI pass may record. Anything above needs a real
/// reviewer entry (`humanReview`), which Phase 13 never writes.
const String kAiMaxStatus = 'corrected';

const Set<String> kEditTypes = {
  'grammar',
  'spelling',
  'punctuation',
  'capitalization',
  'word_choice',
  'sentence_structure',
  'readability',
  'repetition',
  'terminology',
  'consistency',
  'diacritics',
  'hamza',
  'digits',
  'verse_wording',
};

const Set<String> kFindingKinds = {'linguistic', 'semantic', 'religious'};
const Set<String> kLanguageResults = {'ok', 'corrected'};
const Set<String> kCrossResults = {'consistent', 'open'};

const String kProofDisclaimer =
    '> **AI-assisted proofreading, not a human review.** Every edit here was '
    'made by AI (Claude) and has not been checked by a qualified Somali, '
    'Arabic or English editor or by a scholar. Statuses stay at '
    '`$kAiMaxStatus` at most; no language or meaning review and no approval '
    'is recorded.';

final class ProofIssue {
  const ProofIssue(this.where, this.message);
  final String where;
  final String message;
  @override
  String toString() => '$where: $message';
}

final class ProofStats {
  int items = 0;
  final Map<String, int> edits = {'so': 0, 'ar': 0, 'en': 0};
  final Map<String, int> corrected = {'so': 0, 'ar': 0, 'en': 0};
  final Map<String, int> major = {'so': 0, 'ar': 0, 'en': 0};
  final Map<String, Map<String, int>> types = {
    for (final l in ['so', 'ar', 'en']) l: {for (final t in kEditTypes) t: 0},
  };
  final Map<String, int> findings = {for (final k in kFindingKinds) k: 0};
  int crossOpen = 0;
  final Map<String, Map<String, int>> status = {
    for (final t in [...kAiTracks, ...kHumanTracks])
      t: {for (final s in kProofStatuses) s: 0},
  };

  void add(ProofStats o) {
    items += o.items;
    crossOpen += o.crossOpen;
    for (final l in ['so', 'ar', 'en']) {
      edits[l] = edits[l]! + o.edits[l]!;
      corrected[l] = corrected[l]! + o.corrected[l]!;
      major[l] = major[l]! + o.major[l]!;
      for (final t in kEditTypes) {
        types[l]![t] = types[l]![t]! + o.types[l]![t]!;
      }
    }
    for (final k in kFindingKinds) {
      findings[k] = findings[k]! + o.findings[k]!;
    }
    for (final e in o.status.entries) {
      for (final s in e.value.entries) {
        status[e.key]![s.key] = status[e.key]![s.key]! + s.value;
      }
    }
  }

  int get totalEdits => edits.values.fold(0, (a, b) => a + b);

  Json toJson() => {
    'items': items,
    'edits': edits,
    'claimsCorrected': corrected,
    'majorEdits': major,
    'types': {
      for (final l in types.keys)
        l: {
          for (final e in types[l]!.entries)
            if (e.value > 0) e.key: e.value,
        },
    },
    'findings': findings,
    'crossLanguageOpen': crossOpen,
    'status': status,
  };
}

final class ProofOutput {
  const ProofOutput(this.issues, this.documents, this.total, this.perSurah);
  final List<ProofIssue> issues;
  final Map<String, String> documents;
  final ProofStats total;
  final Map<int, ProofStats> perSurah;
}

/// Text of each edited field before Phase 13, from the first edit's
/// `before`: key `claimId|language|field`. Lets the Phase 11 audit and the
/// Phase 12 translation check compare against the text they actually saw.
Map<String, String> proofBaselines(Iterable<String> proofFiles) {
  final out = <String, String>{};
  for (final raw in proofFiles) {
    final Json r;
    try {
      r = jsonDecode(raw) as Json;
    } on FormatException {
      continue;
    }
    for (final item in (r['items'] as List? ?? const []).whereType<Json>()) {
      for (final e in (item['edits'] as List? ?? const []).whereType<Json>()) {
        final key = '${item['claimId']}|${e['language']}|${e['field']}';
        final before = e['before'];
        if (before is String) out.putIfAbsent(key, () => before);
      }
    }
  }
  return out;
}

/// The Surah JSON with every proofread [language] field put back to its text
/// before Phase 13 (a deep copy; [surah] is unchanged).
Json revertProofreading(
  Json surah,
  Map<String, String> baselines,
  String language,
) {
  final copy = jsonDecode(jsonEncode(surah)) as Json;
  final id = (copy['number']! as int).toString().padLeft(3, '0');
  void put(String claim, String field, Json text) {
    final b = baselines['$claim|$language|$field'];
    if (b != null) text[language] = b;
  }

  put('$id-overview', 'text', (copy['overview']! as Json)['text']! as Json);
  for (final section in ['commands', 'prohibitions']) {
    for (final t in (copy[section]! as List).cast<Json>()) {
      put(t['id']! as String, 'title', t['title']! as Json);
      put(t['id']! as String, 'explanation', t['explanation']! as Json);
    }
  }
  return copy;
}

ProofOutput buildProofreading({
  required Map<int, String> surahFiles,
  required Map<int, String> proofFiles,
}) {
  final issues = <ProofIssue>[];
  final perSurah = <int, ProofStats>{};
  final total = ProofStats();
  final documents = <String, String>{};
  final logRows = <String>[];
  final findingRows = <String>[];
  final matrixRows = <String>[];

  for (var n = 1; n <= 114; n++) {
    final id = n.toString().padLeft(3, '0');
    final surahRaw = surahFiles[n];
    if (surahRaw == null) {
      issues.add(ProofIssue('surahs/$id.json', 'Surah file missing'));
      continue;
    }
    final surah = jsonDecode(surahRaw) as Json;
    final name = (surah['names']! as Json)['en'];
    final stats = perSurah[n] = ProofStats();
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

    final where = 'content/proofreading/$id.json';
    final raw = proofFiles[n];
    if (raw == null) {
      issues.add(ProofIssue(where, 'no proofreading record'));
      matrixRows.add('| $n | $name | ${claims.length} | no record |');
      continue;
    }
    final Json record;
    try {
      record = jsonDecode(raw) as Json;
    } on FormatException catch (e) {
      issues.add(ProofIssue(where, 'invalid JSON: ${e.message}'));
      continue;
    }
    if (record['surah'] != n) issues.add(ProofIssue(where, 'surah ≠ $n'));
    final reviewer = '${record['reviewer']}';
    if (!reviewer.contains('AI') || !reviewer.contains('not a human')) {
      issues.add(
        ProofIssue(where, 'reviewer must say it is AI and not a human'),
      );
    }

    // Track statuses.
    final status = record['status'] as Json? ?? const {};
    final human = record['humanReview'];
    for (final track in [...kAiTracks, ...kHumanTracks]) {
      final s = status[track];
      if (s is! String || !kProofStatuses.contains(s)) {
        issues.add(ProofIssue('$where status.$track', 'invalid status "$s"'));
        continue;
      }
      stats.status[track]![s] = stats.status[track]![s]! + 1;
      final rank = kProofStatuses.indexOf(s);
      final aiMax = kHumanTracks.contains(track)
          ? kProofStatuses.indexOf('pending')
          : kProofStatuses.indexOf(kAiMaxStatus);
      if (rank > aiMax && !_validHuman(human, track)) {
        issues.add(
          ProofIssue(
            '$where status.$track',
            '"$s" needs a human reviewer entry (humanReview with a real '
                'R-NN reviewer and date); AI proofreading may set at most '
                '"${kProofStatuses[aiMax]}"',
          ),
        );
      }
    }
    for (final k in status.keys) {
      if (![...kAiTracks, ...kHumanTracks].contains(k)) {
        issues.add(ProofIssue('$where status', 'unknown track "$k"'));
      }
    }

    final report = StringBuffer()
      ..writeln('# Proofreading — Surah $n $name')
      ..writeln()
      ..writeln(kProofDisclaimer)
      ..writeln()
      ..writeln(
        'Proofread ${record['reviewDate']} by: $reviewer. contentVersion '
        'now: ${surah['contentVersion']}. Source data: `$where`.',
      )
      ..writeln()
      ..writeln(
        'Status: ${[
          for (final t in [...kAiTracks, ...kHumanTracks]) '$t `${status[t]}`',
        ].join(' · ')}',
      )
      ..writeln();

    final seen = <String>{};
    for (final (i, item)
        in (record['items'] as List? ?? const []).cast<Json>().indexed) {
      final at = '$where items[$i]';
      final claimId = '${item['claimId']}';
      final fields = claims[claimId];
      if (fields == null) {
        issues.add(ProofIssue(at, 'unknown claim $claimId'));
        continue;
      }
      if (!seen.add(claimId)) {
        issues.add(ProofIssue(at, 'duplicate item for $claimId'));
      }
      stats.items++;
      final result = item['result'] as Json? ?? const {};
      final edits = (item['edits'] as List? ?? const []).cast<Json>();
      final findings = (item['findings'] as List? ?? const []).cast<Json>();
      final lastAfter = <String, String>{};
      final edited = <String>{};
      final itemLines = <String>[];

      for (final (j, e) in edits.indexed) {
        final ew = '$at.edits[$j]';
        final lang = '${e['language']}';
        final field = '${e['field']}';
        if (!['so', 'ar', 'en'].contains(lang)) {
          issues.add(ProofIssue(ew, 'invalid language "$lang"'));
          continue;
        }
        if (!fields.containsKey(field)) {
          issues.add(ProofIssue(ew, 'invalid field "$field" for $claimId'));
          continue;
        }
        final types = (e['types'] as List? ?? const []).cast<String>();
        if (types.isEmpty || types.any((t) => !kEditTypes.contains(t))) {
          issues.add(ProofIssue(ew, 'invalid or empty types $types'));
        }
        final severity = e['severity'];
        if (severity != 'major' && severity != 'minor') {
          issues.add(ProofIssue(ew, 'invalid severity "$severity"'));
        }
        final before = e['before'], after = e['after'];
        if (before is! String ||
            after is! String ||
            before.trim().isEmpty ||
            after.trim().isEmpty) {
          issues.add(ProofIssue(ew, 'before and after must be non-empty'));
          continue;
        }
        if (before == after) {
          issues.add(ProofIssue(ew, 'before and after are identical'));
        }
        final key = '$lang/$field';
        final previous = lastAfter[key];
        if (previous != null && previous != before) {
          issues.add(
            ProofIssue(ew, '$key: before does not continue the previous edit'),
          );
        }
        lastAfter[key] = after;
        edited.add(lang);
        stats.edits[lang] = stats.edits[lang]! + 1;
        if (severity == 'major') stats.major[lang] = stats.major[lang]! + 1;
        for (final t in types.where(kEditTypes.contains)) {
          stats.types[lang]![t] = stats.types[lang]![t]! + 1;
        }
        final note = _inline(e['note'] ?? '');
        itemLines
          ..add('- **$lang · $field** — ${types.join(', ')} ($severity): $note')
          ..add('  - Before: ${_inline(before)}')
          ..add('  - After: ${_inline(after)}');
        if (severity == 'major') {
          logRows.add(
            '| $claimId | $lang | $field | ${types.join(', ')} | $note |',
          );
        }
      }
      for (final e in lastAfter.entries) {
        final p = e.key.split('/');
        if (fields[p[1]]![p[0]] != e.value) {
          issues.add(
            ProofIssue(
              at,
              '${e.key}: last edit does not match the current text '
              '(the record no longer matches the file)',
            ),
          );
        }
      }

      var semanticOpen = false;
      for (final (j, f) in findings.indexed) {
        final fw = '$at.findings[$j]';
        final kind = '${f['kind']}';
        if (!kFindingKinds.contains(kind)) {
          issues.add(ProofIssue(fw, 'invalid kind "$kind"'));
          continue;
        }
        final lang = '${f['language']}';
        if (!['so', 'ar', 'en', 'all'].contains(lang)) {
          issues.add(ProofIssue(fw, 'invalid language "$lang"'));
        }
        final note = '${f['note'] ?? ''}'.trim();
        if (note.isEmpty) issues.add(ProofIssue(fw, 'finding needs a note'));
        if (kind == 'semantic') semanticOpen = true;
        stats.findings[kind] = stats.findings[kind]! + 1;
        findingRows.add(
          '| $claimId | $kind | $lang | ${f['field'] ?? ''} | ${_inline(note)} |',
        );
        itemLines.add('- **Open $kind finding ($lang):** ${_inline(note)}');
      }

      for (final l in ['so', 'ar', 'en']) {
        final r = result[l];
        final expected = edited.contains(l) ? 'corrected' : 'ok';
        if (r is! String || !kLanguageResults.contains(r)) {
          issues.add(ProofIssue('$at.result.$l', 'invalid result "$r"'));
        } else if (r != expected) {
          issues.add(
            ProofIssue('$at.result.$l', '"$r" but the edits say "$expected"'),
          );
        }
        if (edited.contains(l)) stats.corrected[l] = stats.corrected[l]! + 1;
      }
      final cross = result['crossLanguage'];
      final expectedCross = semanticOpen ? 'open' : 'consistent';
      if (cross is! String || !kCrossResults.contains(cross)) {
        issues.add(
          ProofIssue('$at.result.crossLanguage', 'invalid result "$cross"'),
        );
      } else if (cross != expectedCross) {
        issues.add(
          ProofIssue(
            '$at.result.crossLanguage',
            '"$cross" but the findings say "$expectedCross"',
          ),
        );
      }
      if (semanticOpen) stats.crossOpen++;
      if (itemLines.isNotEmpty) {
        report
          ..writeln('## $claimId')
          ..writeln();
        itemLines.forEach(report.writeln);
        report.writeln();
      }
    }
    for (final claimId in claims.keys) {
      if (!seen.contains(claimId)) {
        issues.add(ProofIssue(where, 'no item for $claimId'));
      }
    }
    if (stats.totalEdits == 0 && stats.findings.values.every((v) => v == 0)) {
      report.writeln('No edits and no open findings.');
    }
    documents['reports/proofreading/$id.md'] = report.toString();
    total.add(stats);
    matrixRows.add(
      '| $n | $name | ${claims.length} | ${status['so']} | ${status['ar']} '
      '| ${status['en']} | ${status['crossLanguage']} '
      '| ${status['languageReview']} | ${status['meaningReview']} '
      '| ${stats.edits['so']} / ${stats.edits['ar']} / ${stats.edits['en']} '
      '| ${stats.findings.values.fold(0, (a, b) => a + b)} |',
    );
  }

  documents['LANGUAGE_CORRECTIONS_LOG.md'] = _log(
    total,
    matrixRows,
    logRows,
    findingRows,
  );
  return ProofOutput(issues, documents, total, perSurah);
}

bool _validHuman(Object? human, String track) {
  if (human is! Json) return false;
  final entry = human[track];
  if (entry is! Json) return false;
  final id = entry['reviewerId'];
  final date = entry['date'];
  return id is String &&
      RegExp(r'^R-\d{2,}$').hasMatch(id) &&
      date is String &&
      DateTime.tryParse(date) != null;
}

String _inline(Object? text) =>
    '$text'.replaceAll('\n', ' ').replaceAll('|', '\\|');

String _log(
  ProofStats t,
  List<String> matrix,
  List<String> rows,
  List<String> findings,
) {
  String perLang(Map<String, int> m) => '${m['so']} | ${m['ar']} | ${m['en']}';
  final b = StringBuffer()
    ..writeln('# LANGUAGE_CORRECTIONS_LOG — Phase 13')
    ..writeln()
    ..writeln(
      'Generated by `dart run scripts/proofreading.dart` from '
      '`content/proofreading/NNN.json`. Never edit by hand. The exact text '
      'before and after every edit (major and minor) is in '
      '`reports/proofreading/NNN.md`.',
    )
    ..writeln()
    ..writeln(kProofDisclaimer)
    ..writeln()
    ..writeln('## 1. Totals')
    ..writeln()
    ..writeln('| | Somali | Arabic | English |')
    ..writeln('|---|---:|---:|---:|')
    ..writeln('| Claims proofread | ${t.items} | ${t.items} | ${t.items} |')
    ..writeln('| Claims corrected | ${perLang(t.corrected)} |')
    ..writeln('| Edits | ${perLang(t.edits)} |')
    ..writeln('| Major edits | ${perLang(t.major)} |')
    ..writeln()
    ..writeln(
      'Open findings: ${t.findings['linguistic']} linguistic, '
      '${t.findings['semantic']} semantic (cross-language), '
      '${t.findings['religious']} religious. Claims with an open '
      'cross-language finding: ${t.crossOpen}.',
    )
    ..writeln()
    ..writeln('Edit types:')
    ..writeln()
    ..writeln('| Type | Somali | Arabic | English |')
    ..writeln('|------|---:|---:|---:|');
  for (final type in kEditTypes) {
    final m = {
      for (final l in ['so', 'ar', 'en']) l: t.types[l]![type]!,
    };
    if (m.values.every((v) => v == 0)) continue;
    b.writeln('| $type | ${perLang(m)} |');
  }
  b
    ..writeln()
    ..writeln('## 2. Proofreading status per Surah')
    ..writeln()
    ..writeln(
      'Tracks: Somali, Arabic and English proofreading and the cross-language '
      'check are AI passes (at most `$kAiMaxStatus`). Qualified language '
      'review and religious meaning review need a real person and are '
      '`pending`. Edits column: Somali / Arabic / English.',
    )
    ..writeln()
    ..writeln(
      '| # | Surah | Claims | Somali | Arabic | English | Cross-language '
      '| Language review | Meaning review | Edits | Open findings |',
    )
    ..writeln(
      '|--:|-------|-------:|--------|--------|---------|--------|--------'
      '|--------|------:|------:|',
    );
  matrix.forEach(b.writeln);
  b
    ..writeln()
    ..writeln('## 3. Open findings (need a person)')
    ..writeln()
    ..writeln('| Claim | Kind | Lang | Field | Note |')
    ..writeln('|-------|------|------|-------|------|');
  findings.forEach(b.writeln);
  if (findings.isEmpty) b.writeln('| — | | | | none |');
  b
    ..writeln()
    ..writeln('## 4. Significant (major) corrections')
    ..writeln()
    ..writeln('| Claim | Lang | Field | Types | Note |')
    ..writeln('|-------|------|-------|-------|------|');
  rows.forEach(b.writeln);
  if (rows.isEmpty) b.writeln('| — | | | | none |');
  return b.toString();
}
