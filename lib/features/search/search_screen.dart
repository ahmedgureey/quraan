import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_list_item.dart';
import '../../data/models/surah_summary.dart';
import '../../data/repositories/surah_repository.dart';
import '../surah_list/surah_formatting.dart';

/// Search by Surah number or name (so/ar/en) over sample data
/// (SCREEN_FLOW.md §2.5). Teaching-text search comes in the search phase.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Future<List<SurahSummary>>? _surahs;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _surahs ??= AppScope.of(context).surahRepository.listSurahs();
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
              child: FutureBuilder<List<SurahSummary>>(
                future: _surahs,
                builder: (context, snapshot) {
                  final surahs = snapshot.data;
                  if (surahs == null) return const LoadingView();
                  return _Results(query: _query, surahs: surahs);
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
  const _Results({required this.query, required this.surahs});

  final String query;
  final List<SurahSummary> surahs;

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
    final results = searchSurahs(surahs, query);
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
    final language = AppLanguage.fromCode(
      Localizations.localeOf(context).languageCode,
    )!;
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
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.surah,
              arguments: SurahRouteArgs(number: surah.number),
            ),
          ),
        );
      },
    );
  }
}
