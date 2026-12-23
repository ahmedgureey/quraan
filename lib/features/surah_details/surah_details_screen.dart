import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../app/app_scope.dart';
import '../../app/content_error_message.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_direction.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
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
import '../../data/content_exception.dart';
import '../../data/models/content_metadata.dart';
import '../../data/models/reference.dart';
import '../../data/models/surah.dart';
import '../../data/models/surah_education.dart';
import '../../data/models/surah_summary.dart';
import '../../data/models/teaching.dart';
import '../../data/models/verification.dart';
import '../../data/repositories/user_data_repository.dart';
import '../library/user_data_messages.dart';
import '../surah_list/surah_formatting.dart';
import 'education_sections.dart';
import 'keep_screen_awake.dart';
import 'reading_frame.dart';
import 'reading_options_sheet.dart';
import 'surah_share.dart';

/// The main reading screen (SCREEN_FLOW.md §2.4): header, Overview,
/// introduction and themes, Commands, Prohibitions, then lessons, revelation
/// context and related Surahs, as one scroll. Never shows verse text.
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
  SurahEducation? education,
  List<SurahSummary> all,
  Map<String, TafsirSource> sources,

  /// Part of the page (educational sections, names of the sources) could
  /// not be read; the page says so.
  bool incomplete,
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
    unawaited(scope.userData.addRecent(surah.number));
    final all = await repository.listSurahs();
    // The Surah itself never waits for a repair of its additions: a broken
    // education file or metadata.json is shown as a notice.
    var incomplete = false;
    SurahEducation? education;
    try {
      if (!surah.isPending) {
        education = await repository.education(surah.number);
      }
    } on ContentException {
      incomplete = true;
    }
    final ids = {
      for (final r in surah.overview.references) r.sourceId,
      for (final t in surah.teachings)
        for (final r in t.references) r.sourceId,
      for (final r in education?.references ?? <TafsirReference>[]) r.sourceId,
    };
    final sources = <String, TafsirSource>{};
    try {
      for (final id in ids) {
        final source = await repository.source(id);
        if (source != null) sources[id] = source;
      }
    } on ContentException {
      incomplete = true;
    }
    return (
      surah: surah,
      education: education,
      all: all,
      sources: sources,
      incomplete: incomplete,
    );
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

  /// The blocks of the page that have an ID (sections, overview text, each
  /// teaching), to find a teaching or the reader's place again.
  final _anchors = <String, GlobalKey>{};

  /// Where the reader last stopped, also at the end of the page. Changing
  /// the text size, font, line height or width moves every block; this is
  /// the place to return to.
  ReadingPosition? _place;
  (double, ReadingPreferences)? _style;
  Size? _size;

  /// True while the app itself scrolls to a place: not the reader's moves.
  bool _moving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openAtPlace());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final style = (
      ReadingScale.of(context),
      ReadingScale.preferencesOf(context),
    );
    final size = MediaQuery.sizeOf(context);
    final changed = _style != null && (_style != style || _size != size);
    _style = style;
    _size = size;
    if (changed && _place != null && !_moving) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _keepPlace());
    }
  }

  Future<void> _keepPlace() async {
    final place = _place;
    if (!mounted || place == null || _moving) return;
    _moving = true;
    try {
      await _goTo(place);
    } finally {
      _moving = false;
    }
  }

  bool get _focusMode => ReadingScale.preferencesOf(context).focusMode;

  /// Height of the focus-mode bar, which lies over the top of the page.
  double get _covered => _focusMode ? kToolbarHeight : 0;

  /// A teaching from a search result comes first; otherwise the page opens
  /// where the reader stopped.
  Future<void> _openAtPlace() async {
    if (!mounted) return;
    final focus = widget.focusItemId;
    final place = AppScope.of(context).userData
        .position(widget.data.surah.number);
    if (focus == null && place == null) return;
    _moving = true;
    try {
      if (focus != null) {
        final target = await _build(focus);
        if (target != null && target.mounted) {
          await Scrollable.ensureVisible(target, alignment: 0.05);
          if (mounted && _covered > 0) {
            _controller.jumpTo(math.max(0, _controller.offset - _covered));
          }
        }
        return;
      }
      _place = place;
      await _goTo(place!);
    } finally {
      _moving = false;
    }
  }

  Future<void> _goTo(ReadingPosition place) async {
    if (await _build(place.anchor) == null) return;
    // Twice: the first jump lays out blocks whose height was estimated.
    for (var i = 0; i < 2; i++) {
      final box = _box(place.anchor);
      if (!mounted || box == null) return;
      final p = _controller.position;
      _controller.jumpTo(
        (_top(box) + place.fraction * box.size.height - _covered).clamp(
          0.0,
          p.maxScrollExtent,
        ),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  /// Back to the start. From far down it first jumps near the top, so the
  /// movement stays short and does not run through every teaching.
  Future<void> _scrollToTop() async {
    if (!_controller.hasClients) return;
    final p = _controller.position;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(0);
      return;
    }
    if (p.pixels > p.viewportDimension * 2) {
      _controller.jumpTo(p.viewportDimension * 2);
    }
    await _controller.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _setFocusMode(bool on) {
    final controller = AppScope.of(context).settingsController;
    unawaited(
      controller.setReading(
        controller.settings.reading.copyWith(focusMode: on),
      ),
    );
  }

  RenderBox? _box(String anchor) {
    final box = _anchors[anchor]?.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  /// Scroll offset at which [box] is at the top of the screen.
  static double _top(RenderBox box) =>
      RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;

  /// Remembers the place at the top of the screen each time scrolling
  /// stops. The start of the page and its very end (the Surah has been read)
  /// are not kept: next time it opens at the start.
  void _rememberPlace() {
    if (_moving || !mounted || !_controller.hasClients) return;
    final p = _controller.position;
    final from = p.pixels + _covered;
    ReadingPosition? place;
    if (p.pixels > AppSpacing.xxl) {
      var best = double.negativeInfinity;
      for (final id in _anchors.keys) {
        final box = _box(id);
        if (box == null) continue;
        final top = _top(box);
        if (top <= from && top > best && box.size.height > 0) {
          best = top;
          place = (
            anchor: id,
            fraction: ((from - top) / box.size.height).clamp(0.0, 1.0),
          );
        }
      }
      if (place == null) return;
    }
    _place = place;
    if (p.extentAfter <= 1) place = null;
    unawaited(
      AppScope.of(context).userData
          .setPosition(widget.data.surah.number, place),
    );
  }

  /// The page builds its blocks lazily, so a block may not exist yet: move a
  /// screen at a time until [anchor] is built.
  Future<BuildContext?> _build(String anchor) async {
    var down = true;
    for (var i = 0; i < 200; i++) {
      if (!mounted) return null;
      final target = _anchors[anchor]?.currentContext;
      if (target != null && target.mounted) return target;
      if (!_controller.hasClients) return null;
      final p = _controller.position;
      if (down && p.pixels >= p.maxScrollExtent) down = false;
      if (!down && p.pixels <= 0) return null;
      final step = p.viewportDimension * (down ? 0.8 : -0.8);
      _controller.jumpTo((p.pixels + step).clamp(0.0, p.maxScrollExtent));
      await WidgetsBinding.instance.endOfFrame;
    }
    return null;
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
    final repository = AppScope.of(context).surahRepository;
    final education = data.education;
    final sections = education == null
        ? null
        : EducationSections(
            education: education,
            language: language,
            languageApproved: repository.educationLanguageApproved(
              education,
              language,
            ),
            sourceLabels: sourceLabels,
            surahs: all,
          );
    final pending = surah.isPending;
    // Unreviewed text carries no notice (owner's decision, 2026-12-23). It is
    // kept out of release builds by the approval gate in SurahRepository.
    final notice = pending
        ? l10n.contentPendingNotice
        : surah.status == VerificationStatus.placeholder
        ? l10n.sampleContentBanner
        : null;

    final reading = ReadingScale.preferencesOf(context);
    final focusMode = reading.focusMode;
    final width = reading.width;

    final frame = ReadingFrame(
      title: name,
      onScrollEnd: _rememberPlace,
      onScrollToTop: _scrollToTop,
      focusMode: focusMode,
      onExitFocus: () => _setFocusMode(false),
      focusActions: [
        AppIconButton(
          key: const ValueKey('focus-reading-options'),
          icon: AppIcons.textSize,
          tooltip: l10n.readingOptions,
          onPressed: () => showReadingOptions(context),
        ),
      ],
      actions: [
        _SurahActions(
          number: surah.number,
          onFocusMode: () => _setFocusMode(true),
          onShare: () => showShareDialog(
            context,
            surah: surah,
            language: language,
            sourceLabels: sourceLabels,
          ),
        ),
      ],
      body: SafeArea(
        top: focusMode, // the app bar covers it otherwise
        // One list item per block (header, overview, each teaching …), so
        // only what is on screen is built and laid out: a long Surah no
        // longer builds all its teachings in the first frame
        // (PERFORMANCE_AUDIT_REPORT.md P2).
        child: ListView(
          controller: _controller,
          // The focus-mode bar lies over the page: the same offset as under
          // the app bar, so switching does not move the text. Room at the
          // end keeps the last button clear of "Back to top".
          padding: EdgeInsetsDirectional.only(
            top: AppSpacing.xs + (focusMode ? kToolbarHeight : 0),
            bottom: AppSpacing.xxl + AppLayout.minTouchTarget,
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
              if (data.incomplete) ...[
                const SizedBox(height: AppSpacing.sm),
                ContentNotice(
                  key: const ValueKey('content-incomplete-notice'),
                  message: l10n.surahIncomplete,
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
                SectionNotice(l10n.contentInPreparation)
              else if (overviewText == null)
                SectionNotice(l10n.translationUnavailable)
              else
                ReadingBlock(
                  key: const ValueKey('overview-text'),
                  paragraphs: overviewText.split('\n\n'),
                  footer: surah.overview.references.isEmpty
                      ? null
                      : SourcesDisclosure(
                          sources: sourceLabels(surah.overview.references),
                        ),
                ),
              const SectionDivider(),
              if (sections != null) ...[
                ...sections.opening(l10n),
                const SectionDivider(),
              ],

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
              ).blocks(l10n),
              const SectionDivider(),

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
              ).blocks(l10n),
              if (sections != null) ...[
                const SectionDivider(),
                ...sections.closing(l10n),
              ],
            ].indexed)
              ReadableWidth.reading(
                width: width,
                key: switch (block.key) {
                  ValueKey<String>(:final value) => _anchors.putIfAbsent(
                    value,
                    () => GlobalKey(debugLabel: value),
                  ),
                  _ => null,
                },
                // The reading text size applies to the content only.
                child: ReadingTextScale(
                  key: i == 0 ? const ValueKey('reading-content') : null,
                  child: block,
                ),
              ),

            if (!focusMode) ...[
              ReadableWidth.reading(
                width: width,
                child: const SectionDivider(),
              ),
              ReadableWidth.reading(
                width: width,
                child: _NoteBlock(number: surah.number),
              ),
            ],

            if (previous != null || next != null) ...[
              ReadableWidth.reading(
                width: width,
                child: const SectionDivider(),
              ),
              ReadableWidth.reading(
                width: width,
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
    return KeepScreenAwake(
      enabled: reading.keepAwake,
      onUnavailable: () => showAppMessage(context, l10n.keepAwakeUnavailable),
      child: frame,
    );
  }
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
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final arabic = surah.names.ar;
    // Read as one heading: "Surah 2, Al-Baqarah, البقرة, Madani · 286 āyāt".
    return HeroPanel(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: SurahNumberBadge(
                  number: surah.number,
                  size: AppLayout.surahHeaderBadgeSize,
                  onHero: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                header: true,
                child: Text(
                  name,
                  style: type.pageTitle.copyWith(color: colors.onHero),
                  textAlign: TextAlign.center,
                ),
              ),
              if (showArabic && arabic != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  arabic,
                  style: type.surahTitleArabic.copyWith(color: colors.onHero),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                ),
              ],
              if (summary != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  surahMetadata(l10n, summary!),
                  style: type.supporting.copyWith(color: colors.onHeroMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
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
  });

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
        SectionNotice(l10n.contentInPreparation)
      else if (!languageApproved && items.isNotEmpty)
        SectionNotice(l10n.translationUnavailable)
      else if (items.isEmpty)
        SectionNotice(l10n.emptySection)
      else
        for (final (i, t) in items.indexed) _teaching(l10n, i, t),
    ];
  }

  Widget _teaching(AppLocalizations l10n, int i, Teaching t) {
    final explanation = t.explanation.of(language);
    return TeachingItem(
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
  }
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
              numberedSurahName(previous!, language),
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
            label: [
              l10n.nextSurah,
              numberedSurahName(next!, language),
            ].join('\n'),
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

/// App-bar actions of a Surah: favorite, bookmark, and a menu with the note
/// and sharing. Listens to the reader's data, so only these rebuild.
class _SurahActions extends StatelessWidget {
  const _SurahActions({
    required this.number,
    required this.onFocusMode,
    required this.onShare,
  });

  final int number;
  final VoidCallback onFocusMode;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userData = AppScope.of(context).userData;
    return ListenableBuilder(
      listenable: userData,
      builder: (context, _) {
        final favorite = userData.isFavorite(number);
        final bookmarked = userData.isBookmarked(number);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconButton(
              key: const ValueKey('toggle-favorite'),
              icon: favorite ? AppIcons.favorite : AppIcons.favoriteAdd,
              tooltip: favorite ? l10n.removeFavorite : l10n.addFavorite,
              isSelected: favorite,
              onPressed: () => unawaited(
                reportIfNotSaved(
                  context,
                  userData.setFavorite(number, on: !favorite),
                ),
              ),
            ),
            AppIconButton(
              key: const ValueKey('toggle-bookmark'),
              icon: bookmarked ? AppIcons.bookmark : AppIcons.bookmarkAdd,
              tooltip: bookmarked ? l10n.removeBookmark : l10n.addBookmark,
              isSelected: bookmarked,
              onPressed: () => unawaited(
                reportIfNotSaved(
                  context,
                  userData.setBookmark(number, on: !bookmarked),
                ),
              ),
            ),
            PopupMenuButton<VoidCallback>(
              key: const ValueKey('surah-menu'),
              icon: const Icon(AppIcons.more),
              tooltip: l10n.moreActions,
              onSelected: (action) => action(),
              itemBuilder: (menuContext) => [
                _menuItem(
                  'menu-reading-options',
                  AppIcons.textSize,
                  l10n.readingOptions,
                  () => showReadingOptions(context),
                ),
                _menuItem(
                  'menu-focus-mode',
                  AppIcons.focusMode,
                  l10n.focusMode,
                  onFocusMode,
                ),
                _menuItem(
                  'menu-note',
                  AppIcons.note,
                  userData.note(number) == null ? l10n.addNote : l10n.editNote,
                  () => openNote(context, number),
                ),
                _menuItem(
                  'menu-share',
                  AppIcons.share,
                  l10n.shareSurah,
                  onShare,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static PopupMenuItem<VoidCallback> _menuItem(
    String key,
    IconData icon,
    String label,
    VoidCallback action,
  ) => PopupMenuItem(
    key: ValueKey(key),
    value: action,
    child: Row(
      children: [
        Icon(icon, size: AppIconSize.md),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label)),
      ],
    ),
  );
}

/// The reader's own note, after the content and clearly labelled as theirs,
/// so it is never taken for part of the Surah's summary.
class _NoteBlock extends StatelessWidget {
  const _NoteBlock({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userData = AppScope.of(context).userData;
    return ListenableBuilder(
      listenable: userData,
      builder: (context, _) {
        final note = userData.note(number);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (note != null) ...[
              SectionHeader(icon: AppIcons.note, title: l10n.noteTitle),
              AppCard(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Semantics(
                  container: true,
                  child: Text(
                    note,
                    key: const ValueKey('surah-note'),
                    style: context.typography.body,
                    textDirection: directionOfText(
                      note,
                      Directionality.of(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppSecondaryButton(
              key: const ValueKey('surah-note-edit'),
              icon: AppIcons.note,
              label: note == null ? l10n.addNote : l10n.editNote,
              onPressed: () => openNote(context, number),
            ),
          ],
        );
      },
    );
  }
}
