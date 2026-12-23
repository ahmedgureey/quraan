import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/services/screen_service.dart';

/// Keeps the screen on while [enabled] and while [child] is really being
/// read. The device's normal behaviour returns when the page closes, when
/// another page covers it (for example the note editor) and when the app
/// goes to the background.
class KeepScreenAwake extends StatefulWidget {
  const KeepScreenAwake({
    super.key,
    required this.enabled,
    required this.child,
    this.onUnavailable,
  });

  final bool enabled;
  final Widget child;

  /// Called when the device cannot keep its screen on.
  final VoidCallback? onUnavailable;

  @override
  State<KeepScreenAwake> createState() => _KeepScreenAwakeState();
}

class _KeepScreenAwakeState extends State<KeepScreenAwake>
    with WidgetsBindingObserver {
  static const _service = ScreenService();

  /// Pages that want the screen on now. Going to the next Surah opens the
  /// new page before the old one closes; the old one must not switch off
  /// what the new one just switched on.
  static final Set<Object> _holders = {};

  bool _onScreen = true;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || !_isBackground(state);
  }

  static bool _isBackground(AppLifecycleState state) => switch (state) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => true,
    AppLifecycleState.resumed || AppLifecycleState.inactive => false,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off when a full page covers this one; still on under a menu, a dialog
    // or the reading options sheet.
    _onScreen = TickerMode.valuesOf(context).enabled;
    _update();
  }

  @override
  void didUpdateWidget(KeepScreenAwake oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = !_isBackground(state);
    _update();
  }

  void _update() {
    if (widget.enabled && _onScreen && _foreground) {
      if (_holders.add(this) && _holders.length == 1) unawaited(_turnOn());
    } else {
      _release();
    }
  }

  Future<void> _turnOn() async {
    if (!await _service.keepAwake(on: true) && mounted) {
      widget.onUnavailable?.call();
    }
  }

  void _release() {
    if (_holders.remove(this) && _holders.isEmpty) {
      unawaited(_service.keepAwake(on: false));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
