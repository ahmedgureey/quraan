import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/reading_block.dart';
import '../../core/widgets/reference_label.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_number_badge.dart';
import '../../core/widgets/teaching_item.dart';
import '../../data/models/surah.dart';
import '../surah_list/surah_formatting.dart';

/// The main reading screen (SCREEN_FLOW.md §2.4): header, then Overview,
/// Commands and Prohibitions as one continuous scroll. Never shows verse text.
class SurahDetailsScreen extends StatefulWidget {
  const SurahDetailsScreen({super.key, required this.args});

  final SurahRouteArgs args;

  @override
  State<SurahDetailsScreen> createState() => _SurahDetailsScreenState();
}

class _SurahDetailsScreenState extends State<SurahDetailsScreen> {
  Future<(SurahDetail?, List<SurahSummary>)>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<(SurahDetail?, List<SurahSummary>)> _load() async {
    final repository = AppScope.of(context).surahRepository;
    return (
      await repository.surah(widget.args.number),
      await repository.listSurahs(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<(SurahDetail?, List<SurahSummary>)>(
      future: _data,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final detail = data?.$1;
        if (snapshot.hasError || (data != null && detail == null)) {
          return Scaffold(
            appBar: const AppTopBar(title: ''),
            body: SafeArea(child: ErrorView(message: l10n.surahNotFound)),
          );
        }
        if (detail == null) {
          return const Scaffold(
            appBar: AppTopBar(title: ''),
            body: LoadingView(),
          );
        }
        return _DetailsView(detail: detail, all: data!.$2);
      },
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({required this.detail, required this.all});

  final SurahDetail detail;
  final List<SurahSummary> all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = AppLanguage.fromCode(
      Localizations.localeOf(context).languageCode,
    )!;
    final summary = detail.summary;
    final name = summary.names.of(language);
    final index = all.indexWhere((s) => s.number == summary.number);
    final previous = index > 0 ? all[index - 1] : null;
    final next = index >= 0 && index < all.length - 1 ? all[index + 1] : null;

    List<String> sourceNames(List<LocalizedText> sources) => [
      for (final s in sources) s.of(language),
    ];

    return Scaffold(
      appBar: AppTopBar(title: name, showDivider: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xxl,
          ),
          children: [
            ReadableWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    summary: summary,
                    name: name,
                    showArabic: language != AppLanguage.ar,
                  ),
                  if (detail.isSample) ...[
                    const SizedBox(height: AppSpacing.lg),
                    ContentNotice(message: l10n.sampleContentBanner),
                  ],
                  const SizedBox(height: AppSpacing.xl),

                  // 1 — General overview
                  SectionHeader(
                    key: const ValueKey('section-overview'),
                    icon: AppIcons.overview,
                    title: l10n.sectionOverview,
                  ),
                  ReadingBlock(
                    paragraphs: detail.overview.of(language).split('\n\n'),
                    footer: detail.overviewSources.isEmpty
                        ? null
                        : SourcesDisclosure(
                            sources: sourceNames(detail.overviewSources),
                          ),
                  ),
                  const _SectionDivider(),

                  // 2 — Commands and guidance
                  _TeachingSection(
                    sectionKey: const ValueKey('section-commands'),
                    icon: AppIcons.commands,
                    title: l10n.sectionCommands,
                    items: detail.commands,
                    language: language,
                    sourceNames: sourceNames,
                  ),
                  const _SectionDivider(),

                  // 3 — Prohibitions and warnings
                  _TeachingSection(
                    sectionKey: const ValueKey('section-prohibitions'),
                    icon: AppIcons.prohibitions,
                    title: l10n.sectionProhibitions,
                    items: detail.prohibitions,
                    language: language,
                    sourceNames: sourceNames,
                  ),

                  if (previous != null || next != null) ...[
                    const _SectionDivider(),
                    _PrevNext(
                      previous: previous,
                      next: next,
                      language: language,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.summary,
    required this.name,
    required this.showArabic,
  });

  final SurahSummary summary;
  final String name;
  final bool showArabic;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        SurahNumberBadge(number: summary.number, size: 56),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: Text(name, style: type.pageTitle, textAlign: TextAlign.center),
        ),
        if (showArabic) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            summary.names.ar,
            style: type.surahNameArabic.copyWith(fontSize: 26),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Text(
          surahMetadata(l10n, summary),
          style: type.supporting,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _TeachingSection extends StatelessWidget {
  const _TeachingSection({
    required this.sectionKey,
    required this.icon,
    required this.title,
    required this.items,
    required this.language,
    required this.sourceNames,
  });

  final Key sectionKey;
  final IconData icon;
  final String title;
  final List<Teaching> items;
  final AppLanguage language;
  final List<String> Function(List<LocalizedText>) sourceNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          key: sectionKey,
          icon: icon,
          title: title,
          countLabel: l10n.itemCount(items.length),
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.xs,
            ),
            child: Text(
              l10n.emptySection,
              style: context.typography.supporting,
            ),
          )
        else
          for (final (i, t) in items.indexed)
            TeachingItem(
              key: ValueKey(t.id),
              index: i + 1,
              text: t.text.of(language),
              kind: t.type == TeachingType.explicit
                  ? TeachingKind.explicit
                  : TeachingKind.derived,
              verses: [for (final v in t.verses) VerseRange(v.from, v.to)],
              sources: sourceNames(t.sources),
            ),
      ],
    );
  }
}

/// Subtle separation between the three reading sections.
class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: AppSpacing.sectionGap * 1.5);
}

class _PrevNext extends StatelessWidget {
  const _PrevNext({
    required this.previous,
    required this.next,
    required this.language,
  });

  final SurahSummary? previous;
  final SurahSummary? next;
  final AppLanguage language;

  void _open(BuildContext context, SurahSummary surah) => Navigator.of(context)
      .pushReplacementNamed(
        AppRoutes.surah,
        arguments: SurahRouteArgs(number: surah.number),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: previous == null
              ? const SizedBox.shrink()
              : AppSecondaryButton(
                  key: const ValueKey('surah-previous'),
                  icon: AppIcons.previous,
                  label:
                      '${l10n.previousSurah}\n${previous!.names.of(language)}',
                  onPressed: () => _open(context, previous!),
                ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: next == null
              ? const SizedBox.shrink()
              // Icon after the label (end side); arrow mirrors in RTL.
              : OutlinedButton(
                  key: const ValueKey('surah-next'),
                  onPressed: () => _open(context, next!),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          '${l10n.nextSurah}\n${next!.names.of(language)}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(AppIcons.next, size: AppIconSize.md),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
