import 'dart:convert';

import '../../core/constants/app_language.dart';
import '../models/surah.dart';
import '../models/surah_summary.dart';
import '../models/verification.dart';
import 'surah_validator.dart';

/// Phase 10 production batches (owner's schedule): batch number → Surahs.
const List<(String, int, int)> kProductionBatches = [
  ('10.1', 1, 10),
  ('10.2', 11, 20),
  ('10.3', 21, 30),
  ('10.4', 31, 40),
  ('10.5', 41, 50),
  ('10.6', 51, 60),
  ('10.7', 61, 70),
  ('10.8', 71, 80),
  ('10.9', 81, 90),
  ('10.10', 91, 100),
  ('10.11', 101, 114),
];

String batchOf(int surah) =>
    kProductionBatches.firstWhere((b) => surah >= b.$2 && surah <= b.$3).$1;

/// Builds CONTENT_PRODUCTION_TRACKER.md from the data itself, so the
/// tracker can never claim more than the files show. Pure Dart (used by
/// scripts/content_tracker.dart and its test).
///
/// [files] maps `surahs/NNN.json` to raw JSON; [researchNotes] lists Surah
/// numbers that have a research document; [notes] holds hand-written
/// outstanding issues per Surah (content/tracker_notes.json).
String buildProductionTracker({
  required String indexJson,
  required String? metadataJson,
  required Map<String, String> files,
  required Set<int> researchNotes,
  required Map<int, List<String>> notes,
}) {
  final index = SurahIndex.fromJson(jsonDecode(indexJson), 'index');
  final report = ContentValidator(ValidationMode.development).validate(
    ContentFiles(metadata: metadataJson, index: indexJson, surahFiles: files),
  );

  final rows = <String>[];
  var drafted = 0;
  var verified = 0;
  // Release-build visibility (Phase 14 gates): language -> Surahs shown.
  final releaseLanguages = {for (final l in AppLanguage.values) l: 0};
  var withNotes = 0;
  var commands = 0;
  var prohibitions = 0;
  var jsonFailing = 0;

  for (final entry in index.surahs) {
    final n = entry.number;
    final raw = files[entry.path];
    final surah = raw == null
        ? null
        : Surah.fromJson(jsonDecode(raw), n.toString());
    final fileIssues = report.issues.where(
      (i) =>
          i.location == entry.path || i.location.startsWith('${entry.path}.'),
    );
    final errors = fileIssues.where((i) => i.isError).length;
    final warnings = fileIssues.length - errors;
    if (errors > 0) jsonFailing++;
    final json = raw == null
        ? '❌ missing'
        : errors > 0
        ? '❌ $errors error(s)'
        : warnings > 0
        ? '✅ ($warnings warn.)'
        : '✅';
    final name = '${entry.names.so ?? ''} / ${entry.names.en ?? ''}';
    final issues = [...?notes[n]];

    if (surah == null || surah.isPending) {
      rows.add(
        '| $n | $name | ${batchOf(n)} | Not started | — | — | — | — | $json '
        '| — | — | ${issues.isEmpty ? '' : issues.join('; ')} | '
        '${surah?.contentVersion ?? '—'} |',
      );
      continue;
    }

    drafted++;
    final status = surah.status;
    if (status.isVerified) {
      verified++;
      for (final l in AppLanguage.values) {
        if (surah.verification.translations[l]?.status.isApproved ?? false) {
          releaseLanguages[l] = releaseLanguages[l]! + 1;
        }
      }
    }
    final hasNote = researchNotes.contains(n);
    if (hasNote) withNotes++;
    commands += surah.commands.length;
    prohibitions += surah.prohibitions.length;

    final refs = [
      ...surah.overview.references,
      for (final t in surah.teachings) ...t.references,
    ];
    final itemsWithoutRefs = surah.teachings
        .where((t) => t.references.isEmpty)
        .length;
    final untraceable = refs
        .where(
          (r) =>
              (r.location == null || r.location!.isEmpty) &&
              r.digitalReference == null,
        )
        .length;
    final references =
        itemsWithoutRefs == 0 &&
            untraceable == 0 &&
            surah.overview.references.isNotEmpty
        ? '${refs.length} traceable, '
              '${status.isVerified ? 'verified' : 'not source-checked'}'
        : '⚠️ $itemsWithoutRefs item(s) without refs, '
              '$untraceable untraceable';

    final flagged = surah.teachings.where((t) => t.reviewFlags.isNotEmpty);
    if (flagged.isNotEmpty) {
      issues.add('${flagged.length} flagged item(s)');
    }
    if (!hasNote) issues.add('no research document');

    final v = surah.verification;
    final review = [
      status.json,
      if (v.aiAssisted) 'AI-assisted',
      if (!status.isVerified) 'not reviewed',
    ].join(' · ');
    final translations = AppLanguage.values
        .map((l) => '${l.code}: ${v.translations[l]!.status.json}')
        .join(', ');
    final overview = surah.overview.text.isComplete
        ? '${status.json} (3 lang.)'
        : '${status.json} (missing ${surah.overview.text.missing.map((l) => l.code).join(', ')})';
    final emptyNote = surah.reviewedEmptySections.isEmpty
        ? ''
        : ' (reviewed empty: ${surah.reviewedEmptySections.join(', ')})';

    rows.add(
      '| $n | $name | ${batchOf(n)} '
      '| ${hasNote ? 'Draft research' : 'Draft, notes missing'} '
      '| $overview | ${surah.commands.length}$emptyNote '
      '| ${surah.prohibitions.length} | $references | $json | $review '
      '| $translations | ${issues.join('; ')} | ${surah.contentVersion} |',
    );
  }

  final batches = [
    for (final (b, from, to) in kProductionBatches)
      '| $b | ${from.toString().padLeft(3, '0')}–${to.toString().padLeft(3, '0')} '
          '| ${index.surahs.where((s) => s.number >= from && s.number <= to && !s.isPending).length}'
          '/${to - from + 1} | ${_batchState(index, from, to)} |',
  ];

  return '''
# CONTENT_PRODUCTION_TRACKER — Hanuunka Quraanka

> **Generated** by `dart run scripts/content_tracker.dart` from `assets/data/` and the development validator. Do not edit by hand; hand-written outstanding issues live in `content/tracker_notes.json`. A test fails if this file is out of date.
>
> **"Draft" is not "verified".** Religious review status comes only from each file's `verification` record, written by human reviewers. No AI-produced content is ever verified.

## Summary

| Measure | Value |
|---------|-------|
| Surahs with drafted content | $drafted / ${index.surahs.length} |
| Surahs religiously verified | $verified / ${index.surahs.length} |
| Drafted Surahs with a research document | $withNotes / $drafted |
| Commands and guidance (drafted) | $commands |
| Prohibitions and warnings (drafted) | $prohibitions |
| Files failing development validation | $jsonFailing |
| Shown in a release build (Phase 14 gates: verified Surah and approved language) | ${[for (final l in AppLanguage.values) '${l.code} ${releaseLanguages[l]}'].join(' · ')} (of ${index.surahs.length}) |

## Batches (Phase 10)

| Batch | Surahs | Drafted | State |
|-------|--------|---------|-------|
${batches.join('\n')}

Batches are processed only when the owner authorizes them, one Surah at a time.

## All Surahs

Columns: Research · Overview (status, languages) · Cmd = commands and guidance · Proh = prohibitions and warnings · References · JSON = development validation · Religious review · Translations · Outstanding issues · Ver = contentVersion.

| # | Surah (so / en) | Batch | Research | Overview | Cmd | Proh | References | JSON | Religious review | Translations | Outstanding issues | Ver |
|---|-----------------|-------|----------|----------|-----|------|------------|------|------------------|--------------|--------------------|-----|
${rows.join('\n')}
''';
}

String _batchState(SurahIndex index, int from, int to) {
  final inBatch = index.surahs.where((s) => s.number >= from && s.number <= to);
  final drafted = inBatch.where((s) => !s.isPending).length;
  if (inBatch.every((s) => s.status == VerificationStatus.verified)) {
    return 'verified';
  }
  if (drafted == 0) return 'not started (awaiting authorization)';
  if (drafted < inBatch.length) return 'pilot Surahs only / partial';
  return 'drafted, not reviewed';
}
