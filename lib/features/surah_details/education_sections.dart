import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/constants/app_language.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/reference_label.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/teaching_item.dart';
import '../../data/models/localized_text.dart';
import '../../data/models/reference.dart';
import '../../data/models/surah_education.dart';
import '../../data/models/surah_summary.dart';
import '../surah_list/surah_formatting.dart';

/// Muted explanatory line (empty section, missing translation).
class SectionNotice extends StatelessWidget {
  const SectionNotice(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xs),
      child: Text(text, style: context.typography.supporting),
    ),
  );
}

/// Space between the reading sections; the headings mark where one starts.
class SectionDivider extends StatelessWidget {
  const SectionDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: AppSpacing.sectionGap);
}

/// The educational sections of Surah Details (Phase 26), as separate list
/// blocks so the page stays lazy. Blocks with a `ValueKey<String>` are
/// anchors of the reading position: keep the keys stable.
class EducationSections {
  const EducationSections({
    required this.education,
    required this.language,
    required this.languageApproved,
    required this.sourceLabels,
    required this.surahs,
  });

  final SurahEducation education;
  final AppLanguage language;

  /// False when this build may not show [language]: the sections then say so
  /// and never fall back to another language.
  final bool languageApproved;
  final List<String> Function(Iterable<TafsirReference>) sourceLabels;

  /// The index, for the names of related Surahs.
  final List<SurahSummary> surahs;

  /// Introduction and key themes, shown after the overview.
  List<Widget> opening(AppLocalizations l10n) => [
    SectionHeader(
      key: const ValueKey('section-introduction'),
      icon: AppIcons.introduction,
      title: l10n.sectionIntroduction,
    ),
    if (!languageApproved)
      SectionNotice(l10n.translationUnavailable)
    else
      _Introduction(
        key: const ValueKey('introduction-text'),
        entries: [
          (l10n.introductionSubject, _text(l10n, _intro.subject)),
          (l10n.introductionPurpose, _text(l10n, _intro.purpose)),
          (l10n.introductionMessage, _text(l10n, _intro.message)),
        ],
        sources: sourceLabels(_intro.references),
      ),
    const SectionDivider(),
    ..._section(
      l10n,
      key: 'section-themes',
      icon: AppIcons.themes,
      title: l10n.sectionThemes,
      children: [
        for (final (i, t) in education.themes.indexed) _item(l10n, i, t),
      ],
    ),
  ];

  /// Lessons, revelation context and related Surahs, after the teachings.
  List<Widget> closing(AppLocalizations l10n) => [
    ..._section(
      l10n,
      key: 'section-lessons',
      icon: AppIcons.lessons,
      title: l10n.sectionLessons,
      children: [
        for (final (i, t) in education.lessons.indexed) _item(l10n, i, t),
      ],
    ),
    const SectionDivider(),
    ..._section(
      l10n,
      key: 'section-revelation-context',
      icon: AppIcons.revelationContext,
      title: l10n.sectionRevelationContext,
      emptyNotice: l10n.noRevelationContext,
      children: [
        for (final (i, c) in education.revelationContext.indexed)
          TeachingItem(
            key: ValueKey('${_id}context-${i + 1}'),
            index: i + 1,
            text: _text(l10n, c.text),
            badge: _GradeBadge(grade: c.grade),
            verses: c.verses,
            sources: sourceLabels(c.references),
          ),
      ],
    ),
    if (education.relatedSurahs.isNotEmpty) ...[
      const SectionDivider(),
      ..._section(
        l10n,
        key: 'section-related',
        icon: AppIcons.relatedSurahs,
        title: l10n.sectionRelatedSurahs,
        children: [
          for (final r in education.relatedSurahs)
            _Related(
              key: ValueKey('${_id}related-${r.number}'),
              number: r.number,
              name: _name(r.number),
              basis: _text(l10n, r.basis),
              sources: sourceLabels(r.references),
            ),
        ],
      ),
    ],
  ];

  SurahIntroduction get _intro => education.introduction;

  String get _id => '${'${education.number}'.padLeft(3, '0')}-';

  String _text(AppLocalizations l10n, LocalizedText text) =>
      text.of(language) ?? l10n.translationUnavailable;

  String _name(int number) {
    for (final s in surahs) {
      if (s.number == number) return numberedSurahName(s, language);
    }
    return '$number';
  }

  TeachingItem _item(AppLocalizations l10n, int i, EducationItem item) =>
      TeachingItem(
        key: ValueKey(item.id),
        index: i + 1,
        text: _text(l10n, item.text),
        kind: switch (item.isExplicit) {
          true => TeachingKind.explicit,
          false => TeachingKind.derived,
          null => null,
        },
        verses: item.verses,
        sources: sourceLabels(item.references),
      );

  List<Widget> _section(
    AppLocalizations l10n, {
    required String key,
    required IconData icon,
    required String title,
    required List<Widget> children,
    String? emptyNotice,
  }) => [
    SectionHeader(key: ValueKey(key), icon: icon, title: title),
    if (children.isEmpty)
      SectionNotice(emptyNotice ?? l10n.contentInPreparation)
    else if (!languageApproved)
      SectionNotice(l10n.translationUnavailable)
    else
      ...children,
  ];
}

/// Subject, purpose and central message, each under its own label.
class _Introduction extends StatelessWidget {
  const _Introduction({
    super.key,
    required this.entries,
    required this.sources,
  });

  final List<(String, String)> entries;
  final List<String> sources;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    return AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxs,
      ),
      child: Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (label, text) in entries) ...[
              Text(
                label,
                style: type.teachingTitle.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(text, style: type.body),
              const SizedBox(height: AppSpacing.sm),
            ],
            SourcesDisclosure(sources: sources),
          ],
        ),
      ),
    );
  }
}

/// How the cited source treats a report. Icon and words, never colour alone.
class _GradeBadge extends StatelessWidget {
  const _GradeBadge({required this.grade});

  final ReportGrade grade;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabelBadge(
      icon: switch (grade) {
        ReportGrade.authentic => AppIcons.verification,
        ReportGrade.reported => AppIcons.references,
        ReportGrade.disputed => AppIcons.disputed,
        ReportGrade.weak => AppIcons.warning,
      },
      label: switch (grade) {
        ReportGrade.authentic => l10n.gradeAuthentic,
        ReportGrade.reported => l10n.gradeReported,
        ReportGrade.disputed => l10n.gradeDisputed,
        ReportGrade.weak => l10n.gradeWeak,
      },
      filled: grade == ReportGrade.authentic,
    );
  }
}

/// A related Surah: its name opens it; the basis of the relation is below.
class _Related extends StatelessWidget {
  const _Related({
    super.key,
    required this.number,
    required this.name,
    required this.basis,
    required this.sources,
  });

  final int number;
  final String name;
  final String basis;
  final List<String> sources;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Semantics(
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                button: true,
                child: InkWell(
                  key: ValueKey('related-surah-$number'),
                  borderRadius: AppRadius.mdAll,
                  onTap: () => openSurah(context, number),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppLayout.minTouchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: type.teachingTitle.copyWith(
                                color: primary,
                              ),
                            ),
                          ),
                          Icon(AppIcons.chevron, color: primary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(basis, style: type.teaching),
                    SourcesDisclosure(sources: sources),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
