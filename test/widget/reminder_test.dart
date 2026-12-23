import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/localization/generated/app_localizations.dart';
import 'package:hanuunkaquraanka/core/theme/app_icons.dart';
import 'package:hanuunkaquraanka/data/models/localized_text.dart';
import 'package:hanuunkaquraanka/data/models/reference.dart';
import 'package:hanuunkaquraanka/data/models/reminder.dart';
import 'package:hanuunkaquraanka/data/repositories/settings_repository.dart';
import 'package:hanuunkaquraanka/data/services/reminder_service.dart';
import 'package:hanuunkaquraanka/features/reminder/reminder_on_open.dart';
import 'package:hanuunkaquraanka/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// The reminder shown when the app opens, and the daily notification
/// (owner's request, 2026-12-23).
void main() {
  final close = find.byKey(const ValueKey('reminder-close'));
  final daily = find.byKey(const ValueKey('reminder-daily'));
  final row = find.byKey(const ValueKey('settings-reminder'));
  Map<String, Object> prefs(String lang, [int? minutes]) => {
    PrefKeys.languageCode: lang,
    PrefKeys.reminderTime: ?minutes,
  };
  AppLocalizations l10n(WidgetTester t) =>
      AppLocalizations.of(t.element(find.byType(Scaffold).last));
  Future<Object?> stored() async =>
      (await SharedPreferences.getInstance()).get(PrefKeys.reminderTime);

  /// Records the calls and answers "schedule" with [allowed].
  List<MethodCall> device(WidgetTester t, {bool allowed = true}) {
    final calls = <MethodCall>[];
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(ReminderService.channel, (call) async {
      calls.add(call);
      return call.method == 'schedule' ? allowed : null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(ReminderService.channel, null),
    );
    return calls;
  }

  Future<void> openSettings(WidgetTester t) async {
    await t.tap(find.byIcon(AppIcons.settings).first);
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await settle(t);
  }

  group('when the app opens', () {
    testWidgets('a reminder is shown until it is closed', (t) async {
      await launchApp(t, prefs: prefs('so'), remindOnOpen: true);
      expect(close, findsOneWidget);
      await t.tapAt(const Offset(5, 5)); // outside: stays
      await t.pumpAndSettle();
      expect(close, findsOneWidget);
      await tap(t, close);
      expect(close, findsNothing);
      // Going to a Surah and back does not bring another one.
      await openSurah(t, 1);
      await tapBack(t);
      await settle(t);
      expect(close, findsNothing);
    });

    testWidgets('also after the first run', (t) async {
      await launchApp(t, remindOnOpen: true);
      expect(close, findsOneWidget);
    });

    testWidgets('a build that shows approved text only shows none', (t) async {
      await launchApp(
        t,
        prefs: prefs('so'),
        remindOnOpen: true,
        allowsUnverified: false,
      );
      expect(find.byType(AlertDialog), findsNothing);
    });

    for (final (away, shown) in [
      (Duration.zero, findsOneWidget),
      (const Duration(minutes: 10), findsNothing),
    ]) {
      testWidgets('coming back, away for at least $away', (t) async {
        await launchApp(t, prefs: prefs('so'), remindOnOpen: true);
        await tap(t, close);
        Navigator.of(t.element(find.byType(Scaffold).last))
            .pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ReminderOnOpen(away: away, child: const Scaffold()),
              ),
            )
            .ignore();
        await settle(t);
        await tap(t, close);
        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          t.binding.handleAppLifecycleStateChanged(state);
        }
        await settle(t);
        expect(close, shown);
      });
    }

    for (final lang in AppLanguage.values) {
      for (final (size, scale) in const [
        (Size(320, 640), 2.0),
        (Size(640, 320), 2.0),
        (Size(360, 800), 1.0),
      ]) {
        testWidgets('fits: ${lang.code} $size x$scale', (t) async {
          final handle = t.ensureSemantics();
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await launchApp(
            t,
            prefs: prefs(lang.code),
            size: size,
            remindOnOpen: true,
          );
          expect(t.takeException(), isNull);
          for (final g in [
            androidTapTargetGuideline,
            labeledTapTargetGuideline,
            textContrastGuideline,
          ]) {
            await expectLater(t, meetsGuideline(g));
          }
          // The time picker fits as well.
          device(t);
          await tap(t, daily);
          expect(find.byType(TimePickerDialog), findsOneWidget);
          expect(t.takeException(), isNull);
          handle.dispose();
        });
      }
    }
  });

  group('no reminder comes twice', () {
    Reminder reminder(int n) => Reminder(
      teaching: '002-c0$n',
      basis: ReminderBasis.explicit,
      verses: const [VerseRange(1, 1)],
      text: const LocalizedText(),
    );
    final all = [for (var n = 1; n < 6; n++) reminder(n)];
    Future<SettingsController> controller() async => SettingsController(
      SettingsRepository(await SharedPreferences.getInstance()),
    );

    test('until all have been shown, also after a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final shown = <String>[];
      for (var round = 0; round < 4; round++) {
        for (var i = 0; i < all.length; i++) {
          // A new controller each time: the app was closed in between.
          final c = await controller();
          shown.add((await c.nextReminder(all)).teaching);
          c.dispose();
        }
        expect(shown.skip(round * all.length).toSet(), hasLength(all.length));
      }
      for (var i = 1; i < shown.length; i++) {
        expect(shown[i], isNot(shown[i - 1]));
      }
    });

    test('one alone, and damaged storage', () async {
      SharedPreferences.setMockInitialValues({PrefKeys.remindersShown: 7});
      final c = await controller();
      for (var i = 0; i < 3; i++) {
        expect(await c.nextReminder([all.first]), all.first);
      }
      c.dispose();
    });
  });

  group('the bell on the home screen', () {
    final bell = find.byKey(const ValueKey('open-reminder'));

    testWidgets('shows a reminder, as often as asked', (t) async {
      await launchApp(t, prefs: prefs('so'));
      for (var i = 0; i < 2; i++) {
        expect(close, findsNothing);
        await tap(t, bell);
        expect(close, findsOneWidget);
        await tap(t, close);
      }
    });

    testWidgets('says so when no text is approved yet', (t) async {
      await launchApp(t, prefs: prefs('en'), allowsUnverified: false);
      await tap(t, bell);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('the daily reminder', () {
    testWidgets('on from Settings, changed, then off', (t) async {
      final calls = device(t);
      await launchApp(t, prefs: prefs('so'));
      expect(calls, isEmpty); // nothing without the reader's choice
      await openSettings(t);
      expect(find.text(l10n(t).reminderOff), findsOneWidget);

      await tap(t, row);
      await tap(t, find.text(l10n(t).confirmAction));
      expect(calls.single.method, 'schedule');
      final args = calls.single.arguments as Map;
      expect(args['minutes'], 8 * 60);
      expect(args['ask'], isTrue);
      expect(args['titles'], hasLength(31));
      expect(args['bodies'], hasLength(31));
      expect(args['bodies'], everyElement(contains('Aayad')));
      expect(await stored(), 8 * 60);
      expect(find.text(l10n(t).reminderOff), findsNothing);

      await tap(t, row);
      await tap(t, find.byKey(const ValueKey('reminder-change-time')));
      await tap(t, find.text(l10n(t).cancelAction)); // changes nothing
      expect(await stored(), 8 * 60);

      await tap(t, row);
      await tap(t, find.byKey(const ValueKey('reminder-turn-off')));
      expect(calls.last.method, 'cancel');
      expect(await stored(), isNull);
      expect(find.text(l10n(t).reminderOff), findsOneWidget);
    });

    testWidgets('stays off when notifications are not allowed', (t) async {
      device(t, allowed: false);
      await launchApp(t, prefs: prefs('en'));
      await openSettings(t);
      await tap(t, row);
      await tap(t, find.text(l10n(t).confirmAction));
      expect(find.text(l10n(t).reminderDenied), findsOneWidget);
      expect(await stored(), isNull);
    });

    testWidgets('says so where the device cannot do it', (t) async {
      await launchApp(t, prefs: prefs('en'));
      await openSettings(t);
      await tap(t, row);
      await tap(t, find.text(l10n(t).confirmAction));
      expect(find.text(l10n(t).reminderFailed), findsOneWidget);
      expect(await stored(), isNull);
    });

    testWidgets('can be turned on from the reminder', (t) async {
      device(t);
      await launchApp(t, prefs: prefs('so'), remindOnOpen: true);
      await tap(t, daily);
      await tap(t, find.text(l10n(t).confirmAction));
      expect(await stored(), 8 * 60);
    });

    testWidgets('is not offered while it is on', (t) async {
      device(t);
      await launchApp(t, prefs: prefs('so', 60), remindOnOpen: true);
      expect(close, findsOneWidget);
      expect(daily, findsNothing);
    });

    testWidgets('texts follow the language and never ask again', (t) async {
      final calls = device(t);
      await launchApp(t, prefs: prefs('so', 60));
      expect((calls.single.arguments as Map)['ask'], isFalse);
      await openSettings(t);
      await t.tap(find.text('English'));
      await settle(t);
      expect(calls, hasLength(2));
      expect(
        (calls.last.arguments as Map)['titles'],
        contains(l10n(t).reminderProhibition),
      );
    });

    testWidgets('unapproved texts are taken off the device', (t) async {
      final calls = device(t);
      await launchApp(t, prefs: prefs('so', 60), allowsUnverified: false);
      expect(calls.single.method, 'cancel');
      await openSettings(t);
      await tap(t, row);
      await tap(t, find.byKey(const ValueKey('reminder-change-time')));
      await tap(t, find.text(l10n(t).confirmAction));
      expect(calls.map((c) => c.method), everyElement('cancel'));
      expect(find.text(l10n(t).contentInPreparation), findsWidgets);
    });

    for (final bad in <Object>['8:00', -1, 1440]) {
      testWidgets('a damaged stored time ($bad) means off', (t) async {
        final calls = device(t);
        await launchApp(
          t,
          prefs: {PrefKeys.languageCode: 'so', PrefKeys.reminderTime: bad},
        );
        expect(calls, isEmpty);
      });
    }
  });
}
