import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/reference_label.dart';
import '../../data/models/reference.dart';
import '../../data/models/surah.dart';
import '../../data/models/teaching.dart';
import '../../data/services/share_service.dart';
import '../library/user_data_messages.dart';

/// The parts of a Surah a reader can share.
enum ShareSection { overview, commands, prohibitions }

/// Whether [surah] may leave the app in [language]: only a Surah a scholar
/// verified, in a language whose translation is approved. Deliberately does
/// not look at `allowsUnverified`: a development build may show drafts, but
/// no build may share them.
bool canShareSurah(Surah surah, AppLanguage language) =>
    !surah.isPending &&
    surah.status.isVerified &&
    (surah.verification.translations[language]?.status.isApproved ?? false);

/// The sections with complete text in [language]. A section with a missing
/// translation is left out as a whole, never shared with a gap.
List<ShareSection> shareableSections(Surah surah, AppLanguage language) {
  if (!canShareSurah(surah, language)) return const [];
  bool complete(List<Teaching> items) =>
      items.isNotEmpty &&
      items.every((t) => t.explanation.of(language) != null);
  return [
    if (surah.overview.text.of(language) != null) ShareSection.overview,
    if (complete(surah.commands)) ShareSection.commands,
    if (complete(surah.prohibitions)) ShareSection.prohibitions,
  ];
}

/// The text to share: Surah number and name, then each chosen section word
/// for word as in the app, with its verse numbers, whether it is stated or
/// derived, and its sources. Throws [StateError] for content that may not be
/// shared, so no caller can bypass the approval check.
String buildSurahShareText({
  required AppLocalizations l10n,
  required Surah surah,
  required AppLanguage language,
  required Set<ShareSection> sections,
  required List<String> Function(Iterable<TafsirReference>) sourceLabels,
}) {
  final allowed = shareableSections(surah, language);
  if (sections.isEmpty || !allowed.toSet().containsAll(sections)) {
    throw StateError('Surah ${surah.id} ($language): not approved for sharing');
  }
  final name = surah.names.of(language) ?? surah.names.ar ?? surah.id;
  final arabic = surah.names.ar;
  final out = StringBuffer()
    ..writeln(
      [
        l10n.surahNumberLabel(surah.number),
        name,
        if (language != AppLanguage.ar && arabic != null) arabic,
      ].join(' · '),
    );

  void sources(Iterable<TafsirReference> references) {
    final labels = sourceLabels(references);
    if (labels.isEmpty) return;
    out.writeln('${l10n.settingsSources}:');
    for (final label in labels) {
      out.writeln('- $label');
    }
  }

  void teachings(String title, List<Teaching> items) {
    out.writeln('\n$title');
    for (final (i, t) in items.indexed) {
      final heading = t.title.of(language);
      out
        ..writeln('\n${i + 1}. ${heading ?? t.explanation.of(language)}')
        ..write(heading == null ? '' : '${t.explanation.of(language)}\n')
        ..writeln(
          [
            t.type.isExplicit ? l10n.teachingExplicit : l10n.teachingDerived,
            for (final v in t.verses) v.label(l10n),
          ].join(' · '),
        );
      sources(t.references);
    }
  }

  if (sections.contains(ShareSection.overview)) {
    out
      ..writeln('\n${l10n.sectionOverview}')
      ..writeln(surah.overview.text.of(language));
    sources(surah.overview.references);
  }
  if (sections.contains(ShareSection.commands)) {
    teachings(l10n.sectionCommands, surah.commands);
  }
  if (sections.contains(ShareSection.prohibitions)) {
    teachings(l10n.sectionProhibitions, surah.prohibitions);
  }
  out
    ..writeln('\n${l10n.appTitle}')
    ..write(l10n.aboutDisclaimerBody);
  return out.toString();
}

/// Lets the reader choose sections and opens the system share sheet; for
/// content that is not approved, explains why it cannot be shared.
Future<void> showShareDialog(
  BuildContext context, {
  required Surah surah,
  required AppLanguage language,
  required List<String> Function(Iterable<TafsirReference>) sourceLabels,
}) async {
  final l10n = AppLocalizations.of(context);
  final available = shareableSections(surah, language);
  final chosen = await showDialog<Set<ShareSection>>(
    context: context,
    builder: (_) => _ShareDialog(available: available),
  );
  if (chosen == null || chosen.isEmpty) return;
  final outcome = await const ShareService().share(
    buildSurahShareText(
      l10n: l10n,
      surah: surah,
      language: language,
      sections: chosen,
      sourceLabels: sourceLabels,
    ),
    subject: surah.names.of(language) ?? l10n.surahNumberLabel(surah.number),
  );
  if (!context.mounted) return;
  switch (outcome) {
    case ShareOutcome.shared:
      break;
    case ShareOutcome.copied:
      showAppMessage(context, l10n.shareCopied);
    case ShareOutcome.failed:
      showAppMessage(context, l10n.shareFailed);
  }
}

class _ShareDialog extends StatefulWidget {
  const _ShareDialog({required this.available});

  final List<ShareSection> available;

  @override
  State<_ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<_ShareDialog> {
  late final Set<ShareSection> _chosen = {...widget.available.take(1)};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (widget.available.isEmpty) {
      return AlertDialog(
        key: const ValueKey('share-not-approved'),
        scrollable: true,
        title: Text(l10n.shareSurah),
        content: Text(l10n.shareNotApproved),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.closeAction),
          ),
        ],
      );
    }
    return AlertDialog(
      key: const ValueKey('share-dialog'),
      scrollable: true,
      title: Text(l10n.shareSurah),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.shareChoose),
          const SizedBox(height: AppSpacing.xs),
          for (final section in widget.available)
            CheckboxListTile(
              key: ValueKey('share-${section.name}'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(switch (section) {
                ShareSection.overview => l10n.sectionOverview,
                ShareSection.commands => l10n.sectionCommands,
                ShareSection.prohibitions => l10n.sectionProhibitions,
              }),
              value: _chosen.contains(section),
              onChanged: (on) => setState(
                () => on! ? _chosen.add(section) : _chosen.remove(section),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        TextButton(
          key: const ValueKey('share-confirm'),
          onPressed: _chosen.isEmpty
              ? null
              : () => Navigator.of(context).pop({..._chosen}),
          child: Text(l10n.shareAction),
        ),
      ],
    );
  }
}
