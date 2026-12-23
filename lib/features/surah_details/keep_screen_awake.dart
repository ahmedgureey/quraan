import 'dart:async';

import 'package:flutter/services.dart';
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

  /// How long the screen stays on without a touch, scroll or key press.
  /// Longer than one screen of text takes to read; short enough that a phone
  /// left open on a table does not run its battery down.
  static const Duration idleLimit = Duration(minutes: 10);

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

  /// Runs only while the screen is held on: once, never periodically.
  Timer? _idle;
  bool _left = false;
  bool _onScreen = true;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKey);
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
    final back = !_foreground && !_isBackground(state);
    _foreground = !_isBackground(state);
    if (back) _left = false; // the reader has just returned
    _update();
  }

  void _update() {
    if (widget.enabled && _onScreen && _foreground && !_left) {
      if (_holders.add(this)) {
        _restartIdle();
        if (_holders.length == 1) unawaited(_turnOn());
      }
    } else {
      _release();
    }
  }

  void _restartIdle() {
    _idle?.cancel();
    _idle = Timer(KeepScreenAwake.idleLimit, () {
      _left = true;
      _release();
    });
  }

  /// Any sign of the reader.
  void _active() {
    if (_left) {
      _left = false;
      _update();
    } else if (_holders.contains(this)) {
      _restartIdle();
    }
  }

  bool _onKey(KeyEvent _) {
    _active();
    return false; // only watching
  }

  Future<void> _turnOn() async {
    if (!await _service.keepAwake(on: true) && mounted) {
      widget.onUnavailable?.call();
    }
  }

  void _release() {
    _idle?.cancel();
    _idle = null;
    if (_holders.remove(this) && _holders.isEmpty) {
      unawaited(_service.keepAwake(on: false));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        // Also scrolling by a screen reader, which sends no pointer events.
        onNotification: (_) {
          _active();
          return false;
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _active(),
          child: widget.child,
        ),
      );
}
