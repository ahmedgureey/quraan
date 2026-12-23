import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/random_surah.dart';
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
  int _unreadable = 0;
  final _random = Random();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _surahs ??= _load();
  }

  Future<List<SurahSummary>> _load() async {
    final repository = AppScope.of(context).surahRepository;
    final surahs = await repository.listSurahs();
    _unreadable = (await repository.indexProblems()).length;
    return surahs;
  }

  void _retry() => setState(() => _surahs = _load());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = AppLocales.of(context);

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.surahListTitle,
        actions: [
          AppIconButton(
            key: const ValueKey('open-library'),
            icon: AppIcons.library,
            tooltip: l10n.libraryTitle,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.library),
          ),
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
            // Pending teachings, or unverified content in a release build:
            // the Surah opens, but its summary is not ready.
            String? note(SurahSummary surah) =>
                surah.isPending ||
                    !(repository.allowsUnverified || surah.status.isVerified)
                ? l10n.contentInPreparation
                : null;
            SurahListItem row(SurahSummary surah, Key key) => SurahListItem(
              key: key,
              number: surah.number,
              name: surahName(surah, language),
              arabicName: surah.names.ar ?? '',
              metadata: surahMetadata(l10n, surah),
              trailingNote: note(surah),
              onTap: () => openSurah(context, surah.number),
            );
            final lastRead = AppScope.of(context)
                .settingsController
                .lastReadSurah;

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
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showNotice)
                        Padding(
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
                        )
                      else
                        const SizedBox(height: AppSpacing.xs),
                      for (final (key, message) in [
                        if (_unreadable > 0)
                          (
                            'index-incomplete',
                            l10n.listIncomplete(_unreadable),
                          ),
                        if (!AppScope.of(context).storageAvailable)
                          ('storage-unavailable', l10n.storageUnavailable),
                      ])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: ReadableWidth(
                            child: ContentNotice(
                              key: ValueKey(key),
                              message: message,
                            ),
                          ),
                        ),
                      ValueListenableBuilder<int?>(
                        valueListenable: lastRead,
                        builder: (context, number, _) {
                          final surah = number == null
                              ? null
                              : surahs
                                    .where((s) => s.number == number)
                                    .firstOrNull;
                          if (surah == null) return const SizedBox.shrink();
                          return _ContinueReading(
                            label: l10n.continueReading,
                            child: row(
                              surah,
                              const ValueKey('continue-reading'),
                            ),
                          );
                        },
                      ),
                      ReadableWidth(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: const ValueKey('random-surah'),
                            icon: const Icon(
                              AppIcons.random,
                              size: AppIconSize.md,
                            ),
                            label: Text(l10n.randomSurah),
                            onPressed: () =>
                                openSurah(context, randomSurahNumber(_random)),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                final surah = surahs[index - 1];
                return ReadableWidth(
                  padding: EdgeInsetsDirectional.zero,
                  child: row(surah, ValueKey('surah-${surah.number}')),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// The Surah opened last, above the list. Read as one button: "Continue
/// reading, Surah 2, Al-Baqarah …". Not a card: a label, the usual row and
/// a full-width hairline that separates it from the list.
class _ContinueReading extends StatelessWidget {
  const _ContinueReading({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReadableWidth(
          child: Text(
            label,
            style: context.typography.label.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        ReadableWidth(padding: EdgeInsetsDirectional.zero, child: child),
        const Divider(height: 1),
        const SizedBox(height: AppSpacing.xs),
      ],
    ),
  );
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
