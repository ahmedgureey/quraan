import 'package:flutter/services.dart';

typedef ReminderNotice = ({String title, String body});

enum ReminderOutcome {
  scheduled,

  /// Notifications are not allowed for the app.
  denied,

  /// This device cannot do it (e.g. the web build), or it failed.
  failed,
}

/// The daily reminder as a notification of the device itself: nothing is sent
/// or received. A few lines of native code instead of a package
/// (CLAUDE.md §4). Counterparts: `Reminders.kt`, `AppDelegate.swift`.
class ReminderService {
  const ReminderService();

  static const channel = MethodChannel('hanuunkaquraanka/reminder');

  /// Replaces the schedule: every day at [minutes] after midnight, the entry
  /// of [month] for that day of the month (31 entries). With [ask], the
  /// device may ask the reader to allow notifications.
  Future<ReminderOutcome> schedule({
    required int minutes,
    required List<ReminderNotice> month,
    required String channelName,
    required bool ask,
  }) async {
    try {
      final allowed = await channel.invokeMethod<bool>('schedule', {
        'minutes': minutes,
        'titles': [for (final n in month) n.title],
        'bodies': [for (final n in month) n.body],
        'channelName': channelName,
        'ask': ask,
      });
      return allowed ?? false
          ? ReminderOutcome.scheduled
          : ReminderOutcome.denied;
    } on MissingPluginException {
      return ReminderOutcome.failed;
    } on PlatformException {
      return ReminderOutcome.failed;
    }
  }

  /// False when the device could not cancel it.
  Future<bool> cancel() async {
    try {
      await channel.invokeMethod<void>('cancel');
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
