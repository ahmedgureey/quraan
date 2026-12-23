import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/settings_row.dart';
import '../../data/models/user_backup.dart';
import '../../data/repositories/user_data_repository.dart';
import '../../data/services/backup_file_service.dart';
import '../library/user_data_messages.dart';
import 'restore_backup.dart';

/// Backup and restore of the reader's own data (Phase 27). The file goes
/// where the reader puts it; the app sends it nowhere. Nothing changes until
/// the reader has seen what is in the file and chosen "Add" or "Replace".
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  static const _files = BackupFileService();

  UserBackup? _opened;
  bool _busy = false;

  /// One action at a time; the buttons are off meanwhile.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _say(String message) {
    if (mounted) showAppMessage(context, message);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    final settings = scope.settingsController;
    final backup = UserBackup(
      createdAt: DateTime.now(),
      data: scope.userData.data,
      settings: settings.settings,
      lastRead: settings.lastReadSurah.value,
    );
    final result = await _files.save(
      utf8.encode(backup.encode()),
      backup.fileName,
    );
    switch (result) {
      case BackupFileResult.done:
        _say(l10n.backupSaved);
      case BackupFileResult.cancelled:
        break;
      case BackupFileResult.unavailable:
        _say(l10n.backupUnavailable);
      case BackupFileResult.failed || BackupFileResult.tooLarge:
        _say(l10n.backupSaveFailed);
    }
  }

  Future<void> _open() async {
    final l10n = AppLocalizations.of(context);
    final (:result, :bytes) = await _files.open();
    if (!mounted) return;
    switch (result) {
      case BackupFileResult.done:
        try {
          final backup = UserBackup.decode(bytes!);
          setState(() => _opened = backup);
        } on BackupException catch (e) {
          setState(() => _opened = null);
          _say(switch (e.problem) {
            BackupProblem.notABackup => l10n.backupNotABackup,
            BackupProblem.newerVersion => l10n.backupNewerVersion,
            BackupProblem.damaged => l10n.backupDamaged,
          });
        }
      case BackupFileResult.cancelled:
        break;
      case BackupFileResult.unavailable:
        _say(l10n.backupUnavailable);
      case BackupFileResult.tooLarge:
        _say(l10n.backupNotABackup);
      case BackupFileResult.failed:
        _say(l10n.backupOpenFailed);
    }
  }

  Future<void> _restore(UserBackup backup, RestoreMode mode) async {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    if (mode == RestoreMode.replace) {
      final confirmed = await showAppConfirmDialog(
        context,
        title: l10n.backupReplaceTitle,
        message: l10n.backupReplaceMessage,
        confirmLabel: l10n.backupReplace,
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }
    final restored = await restoreBackup(
      backup,
      mode,
      userData: scope.userData,
      settings: scope.settingsController,
    );
    if (!mounted) return;
    if (restored) setState(() => _opened = null);
    // The language may just have changed with the preferences.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final now = AppLocalizations.of(context);
    _say(restored ? now.backupRestored : now.backupRestoreFailed);
  }

  Future<void> _deleteUnreadable() async {
    final l10n = AppLocalizations.of(context);
    final userData = AppScope.of(context).userData;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.unreadableDelete,
      message: l10n.unreadableDeleteMessage,
      confirmLabel: l10n.deleteAction,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await reportIfNotSaved(context, userData.deleteUnreadableData());
  }

  Future<void> _copyUnreadable(String text) async {
    final l10n = AppLocalizations.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: text));
      _say(l10n.copiedMessage);
    } on Exception {
      _say(l10n.copyFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.typography;
    final scope = AppScope.of(context);
    final opened = _opened;
    const gap = SizedBox(height: AppSpacing.md);
    return Scaffold(
      appBar: AppTopBar(title: l10n.backupTitle),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: scope.userData,
          builder: (context, _) {
            final unreadable = scope.userData.unreadableData;
            return ListView(
              padding: const EdgeInsetsDirectional.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.xl,
              ),
              children: [
                for (final block in [
                  if (!scope.storageAvailable) ...[
                    ContentNotice(message: l10n.storageUnavailable),
                    gap,
                  ],
                  Text(l10n.backupIntro, style: type.body),
                  gap,
                  ContentNotice(message: l10n.backupPlainText),

                  SettingsGroupLabel(l10n.backupSaveTitle),
                  AppPrimaryButton(
                    key: const ValueKey('backup-save'),
                    label: l10n.backupSave,
                    icon: AppIcons.backupSave,
                    expand: true,
                    // Without storage a backup would be empty.
                    onPressed: _busy || !scope.storageAvailable
                        ? null
                        : () => unawaited(_run(_save)),
                  ),

                  SettingsGroupLabel(l10n.backupRestoreTitle),
                  Text(l10n.backupRestoreInfo, style: type.supporting),
                  gap,
                  AppSecondaryButton(
                    key: const ValueKey('backup-open'),
                    label: l10n.backupOpen,
                    icon: AppIcons.backupOpen,
                    expand: true,
                    onPressed: _busy || !scope.storageAvailable
                        ? null
                        : () => unawaited(_run(_open)),
                  ),
                  if (opened != null)
                    ..._preview(l10n, opened, scope.userData.data),

                  if (unreadable != null) ...[
                    SettingsGroupLabel(l10n.unreadableTitle),
                    ContentNotice(
                      key: const ValueKey('unreadable-notice'),
                      message: l10n.unreadableInfo,
                    ),
                    gap,
                    AppSecondaryButton(
                      key: const ValueKey('unreadable-copy'),
                      label: l10n.unreadableCopy,
                      icon: AppIcons.copy,
                      expand: true,
                      onPressed: () => unawaited(_copyUnreadable(unreadable)),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppSecondaryButton(
                      key: const ValueKey('unreadable-delete'),
                      label: l10n.unreadableDelete,
                      icon: AppIcons.delete,
                      expand: true,
                      onPressed: _busy
                          ? null
                          : () => unawaited(_run(_deleteUnreadable)),
                    ),
                  ],
                ])
                  ReadableWidth(child: block),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _preview(
    AppLocalizations l10n,
    UserBackup backup,
    UserData here,
  ) {
    final type = context.typography;
    final data = backup.data;
    final differing = backup.differingNotes(here);
    return [
      const SizedBox(height: AppSpacing.lg),
      Semantics(
        key: const ValueKey('backup-preview'),
        header: true,
        liveRegion: true,
        // The isolate keeps the date in one piece in Arabic.
        child: Text(
          l10n.backupFrom(
            '${String.fromCharCode(0x2066)}${backup.date}'
            '${String.fromCharCode(0x2069)}',
          ),
          style: type.rowTitle,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      AppCard(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Text(
          [
            '${l10n.favoritesTitle}: ${data.favorites.length}',
            '${l10n.bookmarksTitle}: ${data.bookmarks.length}',
            '${l10n.recentsTitle}: ${data.recents.length}',
            '${l10n.readingPlaces}: ${data.positions.length}',
            '${l10n.notesTitle}: ${data.notes.length}',
          ].join('\n'),
          style: type.body,
        ),
      ),
      if (differing > 0) ...[
        const SizedBox(height: AppSpacing.sm),
        ContentNotice(
          key: const ValueKey('backup-differing-notes'),
          message: l10n.backupDifferingNotes(differing),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      Text(l10n.backupMergeInfo, style: type.supporting),
      const SizedBox(height: AppSpacing.xs),
      AppPrimaryButton(
        key: const ValueKey('backup-merge'),
        label: l10n.backupMerge,
        expand: true,
        onPressed: _busy
            ? null
            : () => unawaited(_run(() => _restore(backup, RestoreMode.merge))),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(l10n.backupReplaceInfo, style: type.supporting),
      const SizedBox(height: AppSpacing.xs),
      AppSecondaryButton(
        key: const ValueKey('backup-replace'),
        label: l10n.backupReplace,
        expand: true,
        onPressed: _busy
            ? null
            : () =>
                  unawaited(_run(() => _restore(backup, RestoreMode.replace))),
      ),
    ];
  }
}
