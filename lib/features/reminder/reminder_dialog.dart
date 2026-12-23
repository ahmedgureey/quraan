import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/content_exception.dart';
import '../../data/models/reminder.dart';
import '../../data/models/surah_summary.dart';
import '../library/user_data_messages.dart';
import 'daily_reminder.dart';

/// Shows one reminder that the reader has not seen yet. [quiet]: the app shows it by itself, so it says
/// nothing when there is none, and stays away once another page is open.
Future<void> showNextReminder(
  BuildContext context, {
  bool quiet = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final repository = AppScope.of(context).surahRepository;
  try {
    final reminders = await repository.reminders(AppLocales.of(context));
    final surahs = await repository.listSurahs();
    if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return;
    }
    if (reminders.isEmpty) {
      if (!quiet) showAppMessage(context, l10n.contentInPreparation);
      return;
    }
    final reminder = await AppScope.of(context).settingsController
        .nextReminder(reminders);
    if (!context.mounted) return;
    await showReminderDialog(
      context,
      reminder,
      surahs.where((s) => s.number == reminder.surahNumber).firstOrNull,
    );
  } on ContentException {
    // By itself: the list behind it reports content that cannot be read.
    if (!quiet && context.mounted) {
      showAppMessage(context, l10n.contentLoadError);
    }
  }
}

/// One short reminder. It closes only with the X
/// (or Back), so it is seen.
Future<void> showReminderDialog(
  BuildContext context,
  Reminder reminder,
  SurahSummary? surah,
) async {
  final daily = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ReminderDialog(
      reminder: reminder,
      surah: surah,
      offerDaily:
          AppScope.of(context).settingsController.reminderTime.value == null,
    ),
  );
  if ((daily ?? false) && context.mounted) await chooseReminderTime(context);
}

class _ReminderDialog extends StatelessWidget {
  const _ReminderDialog({
    required this.reminder,
    required this.surah,
    required this.offerDaily,
  });

  final Reminder reminder;
  final SurahSummary? surah;
  final bool offerDaily;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = AppLocales.of(context);
    final type = context.typography;
    final colors = context.colors;
    return AlertDialog(
      scrollable: true,
      iconPadding: const EdgeInsetsDirectional.all(AppSpacing.xs),
      icon: Row(
        children: [
          // As wide as the X, so the icon stands in the middle.
          const SizedBox(width: AppLayout.minTouchTarget),
          Expanded(
            child: Icon(
              reminder.isCommand ? AppIcons.commands : AppIcons.prohibitions,
              size: AppIconSize.xl,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          AppIconButton(
            key: const ValueKey('reminder-close'),
            icon: AppIcons.clear,
            tooltip: l10n.closeAction,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      title: Text(
        reminderHeading(l10n, reminder),
        textAlign: TextAlign.center,
        style: type.label.copyWith(color: colors.textSecondary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            reminder.text.of(language)!,
            textAlign: TextAlign.center,
            style: type.sectionHeading,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            reminderSource(l10n, reminder, surah, language),
            textAlign: TextAlign.center,
            style: type.reference,
          ),
          if (offerDaily) ...[
            const SizedBox(height: AppSpacing.md),
            TextButton.icon(
              key: const ValueKey('reminder-daily'),
              icon: const Icon(AppIcons.reminder, size: AppIconSize.md),
              label: Text(l10n.reminderDailyOffer),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ],
      ),
    );
  }
}
