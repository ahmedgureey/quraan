import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/constants/app_language.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/reference_label.dart';
import '../../data/content_exception.dart';
import '../../data/models/reminder.dart';
import '../../data/models/surah_summary.dart';
import '../../data/services/reminder_service.dart';
import '../library/user_data_messages.dart';

const _service = ReminderService();
const _defaultTime = TimeOfDay(hour: 8, minute: 0);

/// "Allah commands" or "Allah forbids" only where the verses say so;
/// otherwise what the Surah teaches or warns of.
String reminderHeading(AppLocalizations l10n, Reminder reminder) =>
    switch ((reminder.isExplicit, reminder.isCommand)) {
      (true, true) => l10n.reminderCommand,
      (true, false) => l10n.reminderProhibition,
      (false, true) => l10n.reminderLesson,
      (false, false) => l10n.reminderWarning,
    };

/// Where the reminder comes from: Surah name and verse numbers.
String reminderSource(
  AppLocalizations l10n,
  Reminder reminder,
  SurahSummary? surah,
  AppLanguage language,
) => [
  '${reminder.surahNumber}. ${surah?.names.of(language) ?? surah?.names.ar ?? ''}',
  for (final v in reminder.verses) v.label(l10n),
].join(' · ');

/// The reminders of days 1–31 of [month]. Each month starts where the last
/// one ended, so all of [reminders] come round.
List<Reminder> remindersOfMonth(List<Reminder> reminders, int month) => [
  for (var day = 0; day < 31; day++)
    reminders[((month - 1) * 31 + day) % reminders.length],
];

/// "8:00 AM" for minutes after midnight, as the device writes times.
String reminderTimeLabel(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Lets the reader choose a time and turns the daily reminder on. The
/// device's permission question appears only here, after that choice.
Future<void> chooseReminderTime(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final controller = AppScope.of(context).settingsController;
  final current = controller.reminderTime.value;
  final time = await showTimePicker(
    context: context,
    initialTime: current == null
        ? _defaultTime
        : TimeOfDay(hour: current ~/ 60, minute: current % 60),
    helpText: l10n.reminderChooseTime,
    cancelText: l10n.cancelAction,
    confirmText: l10n.confirmAction,
    hourLabelText: l10n.reminderHour,
    minuteLabelText: l10n.reminderMinute,
    errorInvalidText: l10n.reminderTimeInvalid,
  );
  if (time == null || !context.mounted) return;
  final minutes = time.hour * 60 + time.minute;

  final ReminderOutcome? outcome;
  try {
    outcome = await _schedule(context, minutes, ask: true);
  } on ContentException {
    if (context.mounted) showAppMessage(context, l10n.contentLoadError);
    return;
  }
  if (!context.mounted) return;
  switch (outcome) {
    case null:
      showAppMessage(context, l10n.contentInPreparation);
    case ReminderOutcome.denied:
      // The old schedule is gone too: say what is true.
      await controller.setReminderTime(null);
      if (context.mounted) showAppMessage(context, l10n.reminderDenied);
    case ReminderOutcome.failed:
      showAppMessage(context, l10n.reminderFailed);
    case ReminderOutcome.scheduled:
      final saved = await controller.setReminderTime(minutes);
      if (!context.mounted) return;
      showAppMessage(
        context,
        saved
            ? l10n.reminderOn(reminderTimeLabel(context, minutes))
            : l10n.saveFailed,
      );
  }
}

Future<void> turnReminderOff(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final controller = AppScope.of(context).settingsController;
  final cancelled = await _service.cancel();
  // Kept on when the device still has it, so it can be tried again.
  final saved = cancelled && await controller.setReminderTime(null);
  if (!context.mounted) return;
  showAppMessage(
    context,
    !cancelled
        ? l10n.reminderFailed
        : saved
        ? l10n.reminderTurnedOff
        : l10n.saveFailed,
  );
}

/// Brings the device's schedule up to date when the app opens or its language
/// changes: this month's texts, in this language, that this build may show.
Future<void> refreshReminder(BuildContext context) async {
  final minutes = AppScope.of(context).settingsController.reminderTime.value;
  if (minutes == null) return;
  try {
    await _schedule(context, minutes, ask: false);
  } on ContentException {
    // The schedule stays as it was; choosing a time reports the problem.
  }
}

/// Null when this build has no reminder it may show; nothing stays scheduled
/// then.
Future<ReminderOutcome?> _schedule(
  BuildContext context,
  int minutes, {
  required bool ask,
}) async {
  final l10n = AppLocalizations.of(context);
  final language = AppLocales.of(context);
  final repository = AppScope.of(context).surahRepository;
  final reminders = await repository.reminders(language);
  if (reminders.isEmpty) {
    await _service.cancel();
    return null;
  }
  final surahs = {for (final s in await repository.listSurahs()) s.number: s};
  return _service.schedule(
    minutes: minutes,
    channelName: l10n.reminderDaily,
    ask: ask,
    month: [
      for (final r in remindersOfMonth(reminders, DateTime.now().month))
        (
          title: reminderHeading(l10n, r),
          body:
              '${r.text.of(language)!}\n'
              '${reminderSource(l10n, r, surahs[r.surahNumber], language)}',
        ),
    ],
  );
}
