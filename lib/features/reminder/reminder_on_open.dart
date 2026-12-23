import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/constants/app_language.dart';
import '../../core/localization/app_locales.dart';
import 'daily_reminder.dart';
import 'reminder_dialog.dart';

/// Shows one reminder when the app opens (owner's request, 2026-12-23) and
/// when the reader comes back to [child] after at least [away]. Reading a
/// Surah is never interrupted. It also keeps the daily reminder up to date.
class ReminderOnOpen extends StatefulWidget {
  const ReminderOnOpen({
    super.key,
    this.away = const Duration(minutes: 10),
    required this.child,
  });

  final Duration away;
  final Widget child;

  @override
  State<ReminderOnOpen> createState() => _ReminderOnOpenState();
}

class _ReminderOnOpenState extends State<ReminderOnOpen> {
  late final AppLifecycleListener _lifecycle;
  DateTime? _hiddenAt;
  AppLanguage? _refreshedFor;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt = DateTime.now(),
      onShow: () {
        final hiddenAt = _hiddenAt;
        if (hiddenAt != null &&
            DateTime.now().difference(hiddenAt) >= widget.away) {
          unawaited(_show());
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = AppLocales.of(context);
    if (language == _refreshedFor) return;
    _refreshedFor = language;
    unawaited(refreshReminder(context));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  bool get _onTop => mounted && (ModalRoute.of(context)?.isCurrent ?? true);

  Future<void> _show() async {
    if (_showing || !_onTop || !AppScope.of(context).remindOnOpen) return;
    _showing = true;
    try {
      await showNextReminder(context, quiet: true);
    } finally {
      _showing = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
