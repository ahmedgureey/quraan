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
import '../../core/utils/text_normalizer.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_list_item.dart';
import '../../data/models/surah_summary.dart';
import '../../data/models/topic.dart';
import '../../data/repositories/surah_repository.dart';
import '../surah_list/surah_formatting.dart';
import '../topics/topic_grid.dart';

/// Search (SCREEN_FLOW.md §2.5): the topics until something is typed, then
/// Surahs by number or name in so/ar/en, and the overviews and teachings by
/// their text in the current language. All offline and in memory. Results
/// update on every keystroke; the query stays when returning from a Surah.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Future<SurahSearchIndex>? _index;

  /// Built in the background on open, so name search never waits for it.
  Future<TeachingSearchIndex>? _teachings;
  Future<List<Topic>>? _topics;

  /// Of [_teachings] and [_topics].
  AppLanguage? _language;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repository = AppScope.of(context).surahRepository;
    _index ??= repository.listSurahs().then(SurahSearchIndex.new);
    final language = AppLocales.of(context);
    if (_language != language) {
      _language = language;
      _topics = repository.topics(language);
      _teachings = repository.teachingSearchIndex(language);
    }
  }

  void _retry() => setState(() {
    _index = null;
    _language = null;
    didChangeDependencies();
  });

  /// All three futures stay mounted, so neither the first character nor
  /// clearing the field shows a loading frame.
  Widget _body() => FutureBuilder<List<Topic>>(
    future: _topics,
    builder: (context, topics) => FutureBuilder<SurahSearchIndex>(
      future: _index,
      builder: (context, index) => FutureBuilder<TeachingSearchIndex>(
        future: _teachings,
        builder: (context, teachings) {
          final starting = _query.trim().isEmpty;
          final error = starting ? topics.error : index.error;
          if (error != null) {
            return ErrorView(
              message: contentErrorMessage(AppLocalizations.of(context), error),
              onRetry: _retry,
            );
          }
          if (starting) return _start(context, topics.data);
          final surahs = index.data;
          if (surahs == null) return const LoadingView();
          return _Results(query: _query, index: surahs, teachings: teachings);
        },
      ),
    ),
  );

  /// Before anything is typed: the topics, or a hint when this build may not
  /// show them.
  Widget _start(BuildContext context, List<Topic>? topics) {
    if (topics == null) return const LoadingView();
    if (topics.isNotEmpty) return TopicGrid(topics: topics);
    final l10n = AppLocalizations.of(context);
    return EmptyView(
      icon: AppIcons.search,
      title: l10n.searchInitialTitle,
      message: l10n.searchInitialMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppTopBar(title: l10n.searchTitle),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.sm,
              ),
              child: ReadableWidth(
                child: AppSearchField(
                  key: const ValueKey('search-field'),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }
}

/// One row of the results list.
sealed class _Row {
  const _Row();
}

final class _Heading extends _Row {
  const _Heading(this.text);
  final String text;
}

final class _SurahRow extends _Row {
  const _SurahRow(this.surah);
  final SurahSummary surah;
}

final class _TeachingRow extends _Row {
  const _TeachingRow(this.hit);
  final TeachingHit hit;
}

final class _Status extends _Row {
  const _Status({required this.loading});
  final bool loading;
}

final class _Incomplete extends _Row {
  const _Incomplete(this.count);
  final int count;
}

class _Results extends StatelessWidget {
  const _Results({
    required this.query,
    required this.index,
    required this.teachings,
  });

  final String query;
  final SurahSearchIndex index;
  final AsyncSnapshot<TeachingSearchIndex> teachings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trimmed = query.trim();
    final surahs = index.search(trimmed);
    final textIndex = teachings.data;
    final hits = textIndex?.search(trimmed) ?? const <TeachingHit>[];
    // Text search runs only from 3 characters; a failed text index leaves
    // name search working.
    final wantsText =
        normalizedLength(trimmed) >= TeachingSearchIndex.minQueryLength;
    final loading = wantsText && textIndex == null && !teachings.hasError;
    final failed = wantsText && teachings.hasError;

    // Never let an incomplete search look like a complete one.
    final unreadable = wantsText ? textIndex?.unreadable.length ?? 0 : 0;

    if (surahs.isEmpty &&
        hits.isEmpty &&
        !loading &&
        !failed &&
        unreadable == 0) {
      return EmptyView(
        icon: AppIcons.search,
        title: l10n.searchNoResultsTitle,
        // First-strong isolate (U+2068 … U+2069) keeps a mixed-direction
        // query intact inside the sentence.
        message: l10n.searchNoResultsMessage(
          '${String.fromCharCode(0x2068)}$trimmed'
          '${String.fromCharCode(0x2069)}',
        ),
      );
    }

    // Headings appear only when both kinds of result can be on screen.
    final twoSections = hits.isNotEmpty || loading || failed;
    final rows = <_Row>[
      if (unreadable > 0) _Incomplete(unreadable),
      if (twoSections && surahs.isNotEmpty) _Heading(l10n.searchSectionSurahs),
      for (final s in surahs) _SurahRow(s),
      if (twoSections) _Heading(l10n.searchSectionTeachings),
      if (loading || failed) _Status(loading: loading),
      for (final h in hits) _TeachingRow(h),
    ];

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
      itemCount: rows.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return ReadableWidth(
            child: Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.xs,
                ),
                child: Text(
                  l10n.searchResultsCount(surahs.length + hits.length),
                  style: context.typography.label.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }
        final row = rows[i - 1];
        return switch (row) {
          _Incomplete(:final count) => ReadableWidth(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
              child: ContentNotice(message: l10n.searchIncomplete(count)),
            ),
          ),
          _Heading(:final text) => _SectionLabel(text),
          _SurahRow(:final surah) => ReadableWidth(
            padding: EdgeInsetsDirectional.zero,
            child: SurahListItem(
              key: ValueKey('result-${surah.number}'),
              number: surah.number,
              name: surahName(surah, AppLocales.of(context)),
              arabicName: surah.names.ar ?? '',
              metadata: surahMetadata(l10n, surah),
              onTap: () => openSurah(context, surah.number),
            ),
          ),
          _Status(:final loading) => ReadableWidth(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.sm,
              ),
              child: loading
                  ? Row(
                      children: [
                        const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.searchTeachingsLoading,
                            style: context.typography.supporting,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      l10n.contentLoadError,
                      style: context.typography.supporting,
                    ),
            ),
          ),
          _TeachingRow(:final hit) => ReadableWidth(
            padding: EdgeInsetsDirectional.zero,
            child: _TeachingResult(
              hit: hit,
              surah: index.byNumber(hit.document.surahNumber),
            ),
          ),
        };
      },
    );
  }
}

/// Length of [query] as search compares it (no spaces, marks or punctuation).
int normalizedLength(String query) => normalizeForSearch(query).length;

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ReadableWidth(
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.md,
        bottom: AppSpacing.xxs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: context.typography.label.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

/// A matching overview or teaching: where it is, its title, and a short
/// passage with the match in bold on a muted background (never colour
/// alone).
class _TeachingResult extends StatelessWidget {
  const _TeachingResult({required this.hit, required this.surah});

  final TeachingHit hit;
  final SurahSummary? surah;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.typography;
    final colors = context.colors;
    final doc = hit.document;
    final section = switch (doc.section) {
      TeachingSection.overview => l10n.sectionOverview,
      TeachingSection.commands => l10n.sectionCommands,
      TeachingSection.prohibitions => l10n.sectionProhibitions,
    };
    final name = surah == null
        ? '${doc.surahNumber}'
        : surahName(surah!, AppLocales.of(context));
    final match = TextStyle(
      fontWeight: FontWeight.w700,
      color: colors.textPrimary,
      backgroundColor: colors.surfaceMuted,
    );

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.pageGutter,
        vertical: AppSpacing.xxs,
      ),
      child: AppCard(
        child: MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              key: ValueKey('teaching-result-${doc.itemId ?? doc.surahNumber}'),
              onTap: () =>
                  openSurah(context, doc.surahNumber, focusItemId: doc.itemId),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 72),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Column(
                    // Full width: a short result must be as wide as a long one.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${doc.surahNumber}. $name · $section',
                        style: type.supporting,
                      ),
                      if (doc.title case final title?) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text.rich(
                          _highlight(
                            title,
                            hit.inTitle ? (hit.start, hit.end) : null,
                            match,
                          ),
                          style: type.rowTitle,
                        ),
                      ],
                      if (!hit.inTitle || doc.title == null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text.rich(
                          _excerpt(doc.text, hit.start, hit.end, match),
                          style: type.body,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static TextSpan _highlight(String text, (int, int)? range, TextStyle match) {
    if (range == null) return TextSpan(text: text);
    final (start, end) = range;
    return TextSpan(
      children: [
        TextSpan(text: text.substring(0, start)),
        TextSpan(text: text.substring(start, end), style: match),
        TextSpan(text: text.substring(end)),
      ],
    );
  }

  /// About one line of text before the match, cut at a space, so the match
  /// is visible within the first lines.
  static TextSpan _excerpt(String text, int start, int end, TextStyle match) {
    var from = start <= 60 ? 0 : text.lastIndexOf(' ', start - 60);
    if (from < 0) from = 0;
    final prefix = from > 0 ? '…' : '';
    // One flowing passage: paragraph breaks would leave empty lines.
    String flat(String part) => part.replaceAll(RegExp(r'\s*\n+\s*'), ' ');
    return TextSpan(
      children: [
        TextSpan(
          text: flat('$prefix${text.substring(from, start).trimLeft()}'),
        ),
        TextSpan(text: text.substring(start, end), style: match),
        TextSpan(text: flat(text.substring(end))),
      ],
    );
  }
}
