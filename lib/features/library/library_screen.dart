import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_direction.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/surah_list_item.dart';
import '../../core/widgets/surah_number_badge.dart';
import '../../data/models/surah_summary.dart';
import '../surah_list/surah_formatting.dart';
import 'user_data_controller.dart';
import 'user_data_messages.dart';

/// The reader's own Surahs (Phase 24): favorites, bookmarks, recently viewed
/// and notes, one tab each. Everything is stored on the device only.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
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
    final userData = AppScope.of(context).userData;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppTopBar(title: l10n.libraryTitle),
        body: SafeArea(
          child: Column(
            children: [
              // Scrollable: four labels never fit side by side at large text.
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                tabs: [
                  Tab(
                    key: const ValueKey('tab-favorites'),
                    text: l10n.favoritesTitle,
                  ),
                  Tab(
                    key: const ValueKey('tab-bookmarks'),
                    text: l10n.bookmarksTitle,
                  ),
                  Tab(
                    key: const ValueKey('tab-recents'),
                    text: l10n.recentsTitle,
                  ),
                  Tab(key: const ValueKey('tab-notes'), text: l10n.notesTitle),
                ],
              ),
              ListenableBuilder(
                listenable: userData,
                builder: (context, _) => userData.unreadableData == null
                    ? const SizedBox.shrink()
                    : TextButton.icon(
                        key: const ValueKey('library-unreadable'),
                        icon: const Icon(AppIcons.warning),
                        label: Text(l10n.unreadableTitle),
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.backup),
                      ),
              ),
              Expanded(
                child: FutureBuilder<List<SurahSummary>>(
                  future: _surahs,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return ErrorView(
                        message: l10n.contentLoadError,
                        technicalDetails: kDebugMode
                            ? '${snapshot.error}'
                            : null,
                        onRetry: _retry,
                      );
                    }
                    final surahs = snapshot.data;
                    if (surahs == null) return const LoadingView();
                    final byNumber = {for (final s in surahs) s.number: s};
                    return ListenableBuilder(
                      listenable: userData,
                      builder: (context, _) => TabBarView(
                        children: [
                          _favorites(userData, byNumber),
                          _bookmarks(userData, byNumber),
                          _recents(userData, byNumber),
                          _notes(userData, byNumber),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _favorites(
    UserDataController userData,
    Map<int, SurahSummary> surahs,
  ) {
    final l10n = AppLocalizations.of(context);
    return _SurahTab(
      name: 'favorites',
      surahs: [for (final n in userData.favorites) ?surahs[n]],
      emptyIcon: AppIcons.favoriteAdd,
      emptyMessage: l10n.favoritesEmpty,
      removeIcon: AppIcons.favorite,
      removeLabel: l10n.removeFavorite,
      onRemove: (number) => _remove(
        userData.setFavorite(number, on: false),
        undo: () => userData.setFavorite(number, on: true),
      ),
    );
  }

  Widget _bookmarks(
    UserDataController userData,
    Map<int, SurahSummary> surahs,
  ) {
    final l10n = AppLocalizations.of(context);
    return _SurahTab(
      name: 'bookmarks',
      surahs: [for (final n in userData.bookmarks) ?surahs[n]],
      emptyIcon: AppIcons.bookmarkAdd,
      emptyMessage: l10n.bookmarksEmpty,
      removeIcon: AppIcons.bookmark,
      removeLabel: l10n.removeBookmark,
      onRemove: (number) {
        final before = userData.bookmarks;
        _remove(
          userData.setBookmark(number, on: false),
          undo: () => userData.restoreBookmarks(before),
        );
      },
    );
  }

  void _remove(Future<bool> removed, {required Future<bool> Function() undo}) {
    showAppMessage(
      context,
      AppLocalizations.of(context).removedMessage,
      onUndo: () {
        if (mounted) {
          unawaited(reportIfNotSaved(context, undo()));
        } else {
          unawaited(undo());
        }
      },
    );
    unawaited(reportIfNotSaved(context, removed));
  }

  Widget _recents(UserDataController userData, Map<int, SurahSummary> surahs) {
    final l10n = AppLocalizations.of(context);
    return _SurahTab(
      name: 'recents',
      surahs: [for (final n in userData.recents) ?surahs[n]],
      emptyIcon: AppIcons.recent,
      emptyMessage: l10n.recentsEmpty,
      header: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton.icon(
          key: const ValueKey('clear-history'),
          icon: const Icon(AppIcons.delete, size: AppIconSize.md),
          label: Text(l10n.clearHistory),
          onPressed: () async {
            final confirmed = await showAppConfirmDialog(
              context,
              title: l10n.clearHistory,
              message: l10n.clearHistoryMessage,
              confirmLabel: l10n.clearHistory,
              destructive: true,
            );
            if (confirmed && mounted) {
              unawaited(reportIfNotSaved(context, userData.clearRecents()));
            }
          },
        ),
      ),
    );
  }

  Widget _notes(UserDataController userData, Map<int, SurahSummary> surahs) {
    final l10n = AppLocalizations.of(context);
    final notes = [
      for (final MapEntry(key: n, value: text) in userData.notes.entries)
        if (surahs[n] case final surah?) (surah: surah, text: text),
    ];
    if (notes.isEmpty) {
      return EmptyView(icon: AppIcons.note, message: l10n.notesEmpty);
    }
    return ListView.builder(
      key: const PageStorageKey<String>('library-notes'),
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
      itemCount: notes.length,
      itemBuilder: (context, i) => ReadableWidth(
        padding: EdgeInsetsDirectional.zero,
        child: _NoteRow(surah: notes[i].surah, text: notes[i].text),
      ),
    );
  }
}

/// One tab of Surah rows; tapping a row opens the Surah.
class _SurahTab extends StatelessWidget {
  const _SurahTab({
    required this.name,
    required this.surahs,
    required this.emptyIcon,
    required this.emptyMessage,
    this.header,
    this.removeIcon,
    this.removeLabel,
    this.onRemove,
  });

  final String name;
  final List<SurahSummary> surahs;
  final IconData emptyIcon;
  final String emptyMessage;
  final Widget? header;
  final IconData? removeIcon;
  final String? removeLabel;
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    if (surahs.isEmpty) {
      return EmptyView(icon: emptyIcon, message: emptyMessage);
    }
    final l10n = AppLocalizations.of(context);
    final language = AppLocales.of(context);
    final offset = header == null ? 0 : 1;
    return ListView.builder(
      key: PageStorageKey<String>('library-$name'),
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
      itemCount: surahs.length + offset,
      itemBuilder: (context, i) {
        if (i < offset) return ReadableWidth(child: header!);
        final surah = surahs[i - offset];
        final surahTitle = surahName(surah, language);
        return ReadableWidth(
          padding: EdgeInsetsDirectional.zero,
          child: SurahListItem(
            key: ValueKey('$name-${surah.number}'),
            number: surah.number,
            name: surahTitle,
            arabicName: surah.names.ar ?? '',
            metadata: surahMetadata(l10n, surah),
            onTap: () => openSurah(context, surah.number),
            trailing: onRemove == null
                ? null
                : AppIconButton(
                    key: ValueKey('remove-$name-${surah.number}'),
                    icon: removeIcon!,
                    // Which Surah: a screen reader reaches it on its own.
                    tooltip: '$removeLabel: $surahTitle',
                    onPressed: () => onRemove!(surah.number),
                  ),
          ),
        );
      },
    );
  }
}

/// The start of a note under its Surah's name; opens the note.
class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.surah, required this.text});

  final SurahSummary surah;
  final String text;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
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
              key: ValueKey('note-${surah.number}'),
              onTap: () => openNote(context, surah.number),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SurahNumberBadge(number: surah.number),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            surahName(surah, AppLocales.of(context)),
                            style: type.surahName,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            text.trim(),
                            style: type.supporting,
                            textDirection: directionOfText(
                              text,
                              Directionality.of(context),
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
