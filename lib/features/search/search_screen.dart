import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/content_error_message.dart';
import '../../app/routes.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_list_item.dart';
import '../../data/repositories/surah_repository.dart';
import '../surah_list/surah_formatting.dart';

/// Search by Surah number or name in so/ar/en (SCREEN_FLOW.md §2.5), over
/// the in-memory index built once from surah_index.json (offline). Results
/// update on every keystroke; the query stays when returning from a Surah.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Future<SurahSearchIndex>? _index;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _index ??= AppScope.of(context).surahRepository
        .listSurahs()
        .then(SurahSearchIndex.new);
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
                  autofocus: true,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<SurahSearchIndex>(
                future: _index,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return ErrorView(
                      message: contentErrorMessage(
                        AppLocalizations.of(context),
                        snapshot.error!,
                      ),
                      onRetry: () => setState(() {
                        _index = null;
                        didChangeDependencies();
                      }),
                    );
                  }
                  final index = snapshot.data;
                  if (index == null) return const LoadingView();
                  return _Results(query: _query, index: index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.query, required this.index});

  final String query;
  final SurahSearchIndex index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (query.trim().isEmpty) {
      return EmptyView(
        icon: AppIcons.search,
        title: l10n.searchInitialTitle,
        message: l10n.searchInitialMessage,
      );
    }
    final results = index.search(query);
    if (results.isEmpty) {
      return EmptyView(
        icon: AppIcons.search,
        title: l10n.searchNoResultsTitle,
        // First-strong isolate (U+2068 … U+2069) keeps a mixed-direction
        // query intact inside the sentence.
        message: l10n.searchNoResultsMessage(
          '${String.fromCharCode(0x2068)}${query.trim()}'
          '${String.fromCharCode(0x2069)}',
        ),
      );
    }
    final language = AppLocales.of(context);
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
      itemCount: results.length + 1,
      separatorBuilder: (_, index) => index == 0
          ? const SizedBox.shrink()
          : const Divider(height: 1, indent: AppSpacing.pageGutter),
      itemBuilder: (context, index) {
        if (index == 0) {
          return ReadableWidth(
            child: Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.xs,
                ),
                child: Text(
                  l10n.searchResultsCount(results.length),
                  style: context.typography.label.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }
        final surah = results[index - 1];
        return ReadableWidth(
          padding: EdgeInsetsDirectional.zero,
          child: SurahListItem(
            key: ValueKey('result-${surah.number}'),
            number: surah.number,
            name: surahName(surah, language),
            arabicName: surah.names.ar ?? '',
            metadata: surahMetadata(l10n, surah),
            onTap: () => openSurah(context, surah.number),
          ),
        );
      },
    );
  }
}
