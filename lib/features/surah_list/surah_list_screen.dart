import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_list_item.dart';
import '../../data/models/surah_summary.dart';
import 'surah_formatting.dart';

/// Home: a compact list of Surahs (SCREEN_FLOW.md §2.3). The list itself is
/// the focus: no banners, statistics or cards.
class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  Future<List<SurahSummary>>? _surahs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _surahs ??= AppScope.of(context).surahRepository.listSurahs();
  }

  void _retry() => setState(
    () => _surahs = AppScope.of(context).surahRepository.listSurahs(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = AppLanguage.fromCode(
      Localizations.localeOf(context).languageCode,
    )!;

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.surahListTitle,
        actions: [
          AppIconButton(
            icon: AppIcons.search,
            tooltip: l10n.searchTitle,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.search),
          ),
          AppIconButton(
            icon: AppIcons.settings,
            tooltip: l10n.settingsTitle,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<SurahSummary>>(
          future: _surahs,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ErrorView(
                message: l10n.contentLoadError,
                technicalDetails: kDebugMode ? '${snapshot.error}' : null,
                onRetry: _retry,
              );
            }
            final surahs = snapshot.data;
            if (surahs == null) return const LoadingView();
            if (surahs.isEmpty) return EmptyView(message: l10n.emptyTitle);
            final repository = AppScope.of(context).surahRepository;
            // Shown until the full, verified collection is bundled.
            final showNotice =
                surahs.length < kSurahCount ||
                surahs.any((s) => !s.status.isVerified);

            // Lazy list: only visible rows are built. The PageStorageKey keeps
            // the scroll position (also across route rebuilds).
            return ListView.separated(
              key: const PageStorageKey<String>('surah-list'),
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
              itemCount: surahs.length + 1,
              separatorBuilder: (_, index) =>
                  index == 0 ? const SizedBox.shrink() : const _RowDivider(),
              itemBuilder: (context, index) {
                if (index == 0) {
                  if (!showNotice) {
                    return const SizedBox(height: AppSpacing.xs);
                  }
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: AppSpacing.xs,
                      bottom: AppSpacing.sm,
                    ),
                    child: ReadableWidth(
                      child: ContentNotice(
                        message: l10n.sampleDataNotice(
                          surahs.where((s) => !s.isPending).length,
                        ),
                      ),
                    ),
                  );
                }
                final surah = surahs[index - 1];
                return ReadableWidth(
                  padding: EdgeInsetsDirectional.zero,
                  child: SurahListItem(
                    key: ValueKey('surah-${surah.number}'),
                    number: surah.number,
                    name: surahName(surah, language),
                    arabicName: surah.names.ar ?? '',
                    metadata: surahMetadata(l10n, surah),
                    // Pending teachings, or unverified content in a release
                    // build: the Surah opens, but its summary is not ready.
                    trailingNote:
                        surah.isPending ||
                            !(repository.allowsUnverified ||
                                surah.status.isVerified)
                        ? l10n.contentInPreparation
                        : null,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.surah,
                      arguments: SurahRouteArgs(number: surah.number),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Hairline between rows, inset to align with the Surah names.
class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => const ReadableWidth(
    padding: EdgeInsetsDirectional.only(
      start: AppSpacing.pageGutter + AppLayout.surahBadgeSize + AppSpacing.md,
      end: AppSpacing.pageGutter,
    ),
    child: Divider(height: 1),
  );
}
