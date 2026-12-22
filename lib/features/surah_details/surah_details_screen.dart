import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/content_error_message.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/reading_block.dart';
import '../../core/widgets/reading_text_scale.dart';
import '../../core/widgets/reference_label.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_number_badge.dart';
import '../../core/widgets/teaching_item.dart';
import '../../data/models/content_metadata.dart';
import '../../data/models/reference.dart';
import '../../data/models/surah.dart';
import '../../data/models/surah_summary.dart';
import '../../data/models/teaching.dart';
import '../../data/models/verification.dart';
import '../surah_list/surah_formatting.dart';

/// The main reading screen (SCREEN_FLOW.md §2.4): header, then Overview,
/// Commands and Prohibitions as one continuous scroll. Never shows verse text.
/// All content comes from the repository; this screen never parses JSON.
class SurahDetailsScreen extends StatefulWidget {
  const SurahDetailsScreen({super.key, required this.args});

  final SurahRouteArgs args;

  @override
  State<SurahDetailsScreen> createState() => _SurahDetailsScreenState();
}

/// Everything the screen needs, loaded together.
typedef _DetailsData = ({
  Surah surah,
  List<SurahSummary> all,
  Map<String, TafsirSource> sources,
});

class _SurahDetailsScreenState extends State<SurahDetailsScreen> {
  Future<_DetailsData>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<_DetailsData> _load() async {
    final scope = AppScope.of(context);
    final repository = scope.surahRepository;
    final surah = await repository.surah(widget.args.number);
    // "Continue reading" on the Surah list (saved on the device only).
    unawaited(scope.settingsController.rememberLastRead(surah.number));
    final all = await repository.listSurahs();
    final ids = {
      for (final r in surah.overview.references) r.sourceId,
      for (final t in surah.teachings)
        for (final r in t.references) r.sourceId,
    };
    final sources = <String, TafsirSource>{};
    for (final id in ids) {
      final source = await repository.source(id);
      if (source != null) sources[id] = source;
    }
    return (surah: surah, all: all, sources: sources);
  }

  void _retry() => setState(() => _data = _load());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<_DetailsData>(
      future: _data,
      builder: (context, snapshot) {
        final error = snapshot.error;
        if (error != null) {
          return Scaffold(
            appBar: const AppTopBar(title: ''),
            body: SafeArea(
              child: ErrorView(
                message: contentErrorMessage(l10n, error),
                technicalDetails: kDebugMode ? '$error' : null,
                onRetry: _retry,
              ),
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Scaffold(
            appBar: AppTopBar(title: ''),
            body: LoadingView(),
          );
        }
        return _DetailsView(data: data, focusItemId: widget.args.focusItemId);
      },
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.data, this.focusItemId});

  final _DetailsData data;

  /// A teaching to bring into view once (from a teaching search result).
  final String? focusItemId;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  final _controller = ScrollController();
  final _focusKey = GlobalKey(debugLabel: 'focused-teaching');

  @override
  void initState() {
    super.initState();
    if (widget.focusItemId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToFocus());
    }
  }

  /// The page builds its blocks lazily, so the teaching may not exist yet:
  /// move down a screen at a time until it is built, then show it.
  Future<void> _scrollToFocus() async {
    for (var i = 0; i < 100; i++) {
      if (!mounted) return;
      final target = _focusKey.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(target, alignment: 0.05);
        return;
      }
      if (!_controller.hasClients) return;
      final p = _controller.position;
      if (p.pixels >= p.maxScrollExtent) return;
      _controller.jumpTo(
        math.min(p.pixels + p.viewportDimension * 0.8, p.maxScrollExtent),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final l10n = AppLocalizations.of(context);
    final language = AppLocales.of(context);
    final surah = data.surah;
    final all = data.all;
    final index = all.indexWhere((s) => s.number == surah.number);
    final summary = index >= 0 ? all[index] : null;
    final name = surah.names.of(language) ?? surah.names.ar ?? surah.id;
    final previous = index > 0 ? all[index - 1] : null;
    final next = index >= 0 && index < all.length - 1 ? all[index + 1] : null;

    List<String> sourceLabels(Iterable<TafsirReference> refs) => [
      for (final r in refs)
        referenceLabel(l10n, r, data.sources[r.sourceId], language),
    ];

    // Production builds show a language only once its translation is
    // approved; otherwise every text is reported as unavailable.
    final approved = AppScope.of(context).surahRepository
        .languageApproved(surah, language);
    final overviewText = approved ? surah.overview.text.of(language) : null;
    final pending = surah.isPending;
    final notice = pending
        ? l10n.contentPendingNotice
        : switch (surah.status) {
            VerificationStatus.placeholder => l10n.sampleContentBanner,
            VerificationStatus.draft ||
            VerificationStatus.underReview ||
            VerificationStatus.revisionRequired => l10n.unverifiedContentBanner,
            VerificationStatus.verified => null,
          };

    return _TitleOnScroll(
      title: name,
      body: SafeArea(
        top: false,
        // One list item per block (header, overview, each teaching …), so
        // only what is on screen is built and laid out: a long Surah no
        // longer builds all its teachings in the first frame
        // (PERFORMANCE_AUDIT_REPORT.md P2).
        child: ListView(
          controller: _controller,
          padding: const EdgeInsetsDirectional.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xxl,
          ),
          children: [
            for (final (i, block) in [
              _Header(
                surah: surah,
                summary: summary,
                name: name,
                showArabic: language != AppLanguage.ar,
              ),
              if (notice != null) ...[
                const SizedBox(height: AppSpacing.lg),
                ContentNotice(
                  key: const ValueKey('content-status-notice'),
                  message: notice,
                ),
              ],
              const SizedBox(height: AppSpacing.xl),

              // 1 — General overview
              SectionHeader(
                key: const ValueKey('section-overview'),
                icon: AppIcons.overview,
                title: l10n.sectionOverview,
              ),
              if (pending)
                _Notice(l10n.contentInPreparation)
              else if (overviewText == null)
                _Notice(l10n.translationUnavailable)
              else
                ReadingBlock(
                  paragraphs: overviewText.split('\n\n'),
                  footer: surah.overview.references.isEmpty
                      ? null
                      : SourcesDisclosure(
                          sources: sourceLabels(surah.overview.references),
                        ),
                ),
              const _SectionDivider(),

              // 2 — Commands and guidance
              ..._TeachingSection(
                sectionKey: const ValueKey('section-commands'),
                icon: AppIcons.commands,
                title: l10n.sectionCommands,
                items: surah.commands,
                pending: pending,
                reviewedEmpty: surah.reviewedEmptySections.contains('commands'),
                language: language,
                languageApproved: approved,
                sourceLabels: sourceLabels,
                focusItemId: widget.focusItemId,
                focusKey: _focusKey,
              ).blocks(l10n),
              const _SectionDivider(),

              // 3 — Prohibitions and warnings
              ..._TeachingSection(
                sectionKey: const ValueKey('section-prohibitions'),
                icon: AppIcons.prohibitions,
                title: l10n.sectionProhibitions,
                items: surah.prohibitions,
                pending: pending,
                reviewedEmpty: surah.reviewedEmptySections.contains(
                  'prohibitions',
                ),
                language: language,
                languageApproved: approved,
                sourceLabels: sourceLabels,
                focusItemId: widget.focusItemId,
                focusKey: _focusKey,
              ).blocks(l10n),
            ].indexed)
              ReadableWidth(
                // The reading text size applies to the content only.
                child: ReadingTextScale(
                  key: i == 0 ? const ValueKey('reading-content') : null,
                  child: block,
                ),
              ),

            if (previous != null || next != null) ...[
              const ReadableWidth(child: _SectionDivider()),
              ReadableWidth(
                child: _PrevNext(
                  previous: previous,
                  next: next,
                  language: language,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows [title] in the app bar (with its hairline) only after the page
/// header, which already shows the Surah name, has scrolled away, so the
/// name is never on screen twice.
class _TitleOnScroll extends StatefulWidget {
  const _TitleOnScroll({required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  State<_TitleOnScroll> createState() => _TitleOnScrollState();
}

class _TitleOnScrollState extends State<_TitleOnScroll> {
  /// About where the header's Surah name ends (top padding, badge, gap and
  /// the title line).
  static const double _threshold =
      AppSpacing.lg + AppLayout.surahHeaderBadgeSize + AppSpacing.md * 3;

  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0) {
      final scrolled = n.metrics.pixels > _threshold;
      if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(
      title: _scrolled ? widget.title : '',
      showDivider: _scrolled,
    ),
    body: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.body,
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.surah,
    required this.summary,
    required this.name,
    required this.showArabic,
  });

  final Surah surah;
  final SurahSummary? summary;
  final String name;
  final bool showArabic;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final l10n = AppLocalizations.of(context);
    final arabic = surah.names.ar;
    // Read as one heading: "Surah 2, Al-Baqarah, البقرة, Madani · 286 āyāt".
    return MergeSemantics(
      child: Column(
        children: [
          SurahNumberBadge(
            number: surah.number,
            size: AppLayout.surahHeaderBadgeSize,
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              name,
              style: type.pageTitle,
              textAlign: TextAlign.center,
            ),
          ),
          if (showArabic && arabic != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              arabic,
              style: type.surahTitleArabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
          ],
          if (summary != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              surahMetadata(l10n, summary!),
              style: type.supporting,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Builds a teaching section as separate list blocks (heading, then each
/// teaching or a notice), so the page list can build them lazily.
class _TeachingSection {
  const _TeachingSection({
    required this.sectionKey,
    required this.icon,
    required this.title,
    required this.items,
    required this.language,
    required this.languageApproved,
    required this.sourceLabels,
    required this.pending,
    required this.reviewedEmpty,
    required this.focusItemId,
    required this.focusKey,
  });

  final String? focusItemId;
  final GlobalKey focusKey;

  final Key sectionKey;
  final IconData icon;
  final String title;
  final List<Teaching> items;
  final AppLanguage language;

  /// False when this build may not show [language] (translation not
  /// approved): items are listed as unavailable, never in another language.
  final bool languageApproved;
  final List<String> Function(Iterable<TafsirReference>) sourceLabels;

  /// Teachings not written yet: say so instead of "no items".
  final bool pending;

  /// A reviewer confirmed this section has no applicable teachings. An
  /// empty section without this flag is unfinished, not "none".
  final bool reviewedEmpty;

  List<Widget> blocks(AppLocalizations l10n) {
    final unfinished = pending || (items.isEmpty && !reviewedEmpty);
    return [
      SectionHeader(
        key: sectionKey,
        icon: icon,
        title: title,
        countLabel: unfinished ? null : l10n.itemCount(items.length),
      ),
      if (unfinished)
        _Notice(l10n.contentInPreparation)
      else if (!languageApproved && items.isNotEmpty)
        _Notice(l10n.translationUnavailable)
      else if (items.isEmpty)
        _Notice(l10n.emptySection)
      else
        for (final (i, t) in items.indexed) _teaching(l10n, i, t),
    ];
  }

  Widget _teaching(AppLocalizations l10n, int i, Teaching t) {
    final explanation = t.explanation.of(language);
    final item = TeachingItem(
      key: ValueKey(t.id),
      index: i + 1,
      title: t.title.of(language),
      // A missing translation is shown as missing, never replaced by
      // another language.
      text: explanation ?? l10n.translationUnavailable,
      textIsNotice: explanation == null,
      kind: t.type.isExplicit ? TeachingKind.explicit : TeachingKind.derived,
      verses: t.verses,
      sources: sourceLabels(t.references),
    );
    return t.id == focusItemId
        ? KeyedSubtree(key: focusKey, child: item)
        : item;
  }
}

/// Muted explanatory line (empty section, missing translation).
class _Notice extends StatelessWidget {
  const _Notice(this.text);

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
    final previousButton = previous == null
        ? null
        : AppSecondaryButton(
            key: const ValueKey('surah-previous'),
            icon: AppIcons.previous,
            label: [
              l10n.previousSurah,
              surahName(previous!, language),
            ].join('\n'),
            onPressed: () => _open(context, previous!),
          );
    final nextButton = next == null
        ? null
        // Icon after the label (end side); the arrow mirrors in RTL.
        : AppSecondaryButton(
            key: const ValueKey('surah-next'),
            icon: AppIcons.next,
            iconAtEnd: true,
            label: [l10n.nextSurah, surahName(next!, language)].join('\n'),
            onPressed: () => _open(context, next!),
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Side by side, each button gets about half the width. At large
        // text sizes that is too narrow and words break mid-word (seen in
        // the Phase 9 pilot at 1.6x), so the buttons stack instead.
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 280 * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?previousButton,
              if (previousButton != null && nextButton != null)
                const SizedBox(height: AppSpacing.sm),
              ?nextButton,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: previousButton ?? const SizedBox.shrink()),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: nextButton ?? const SizedBox.shrink()),
          ],
        );
      },
    );
  }
}
