import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_top_bar.dart';

/// The bars and buttons around a Surah's scrolling [body].
///
/// Normally: the app bar, which shows [title] (with its hairline) only after
/// the page header, which already shows the Surah name, has scrolled away,
/// so the name is never on screen twice.
///
/// In focus mode: no app bar. A bar with Back, reading options and "Exit
/// focus mode" lies over the page; it goes away when the reader scrolls down
/// and returns on scrolling up or tapping the text. It never goes away for
/// screen-reader users, and Escape always leaves focus mode.
///
/// [body] keeps its place in the tree in both modes, so switching keeps the
/// scroll position.
class ReadingFrame extends StatefulWidget {
  const ReadingFrame({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
    required this.focusActions,
    required this.focusMode,
    required this.onExitFocus,
    required this.onScrollEnd,
    required this.onScrollToTop,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final List<Widget> focusActions;
  final bool focusMode;
  final VoidCallback onExitFocus;
  final VoidCallback onScrollEnd;
  final VoidCallback onScrollToTop;

  @override
  State<ReadingFrame> createState() => _ReadingFrameState();
}

class _ReadingFrameState extends State<ReadingFrame> {
  /// About where the header's Surah name ends (top padding, badge, gap and
  /// the title line).
  static const double _threshold =
      AppSpacing.lg + AppLayout.surahHeaderBadgeSize + AppSpacing.md * 3;

  bool _scrolled = false;

  /// More than a screen down: going back up by hand takes a while.
  bool _far = false;

  /// The reader is moving down through the text.
  bool _movingDown = false;

  /// Whether the focus-mode bar and "Back to top" may show.
  bool _controls = true;

  @override
  void didUpdateWidget(ReadingFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Entering focus mode first shows where the exit is.
    if (widget.focusMode != oldWidget.focusMode) {
      _movingDown = false;
      _controls = true;
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final m = n.metrics;
    final scrolled = m.pixels > _threshold;
    final far = m.pixels > m.viewportDimension;
    if (n is UserScrollNotification && n.direction != ScrollDirection.idle) {
      _movingDown = n.direction == ScrollDirection.reverse;
    }
    // Always there at the start, and at the end, where the reader is done.
    final controls = !_movingDown || !scrolled || m.extentAfter < 1;
    if (scrolled != _scrolled || far != _far || controls != _controls) {
      _scrolled = scrolled;
      _far = far;
      _controls = controls;
      // The list also reports scrolling while it is being laid out, when its
      // length turns out different; rebuilding must then wait for the frame.
      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() {});
        });
      } else {
        setState(() {});
      }
    }
    if (n is ScrollEndNotification) widget.onScrollEnd();
    return false;
  }

  void _showControls() {
    _movingDown = false;
    if (!_controls) setState(() => _controls = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final focus = widget.focusMode;
    final visible = _controls || MediaQuery.accessibleNavigationOf(context);
    return CallbackShortcuts(
      bindings: {
        if (focus)
          const SingleActivator(LogicalKeyboardKey.escape): widget.onExitFocus,
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        includeSemantics: false,
        child: Scaffold(
          appBar: focus
              ? null
              : AppTopBar(
                  title: _scrolled ? widget.title : '',
                  showDivider: _scrolled,
                  actions: widget.actions,
                ),
          body: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: focus ? _showControls : null,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: widget.body,
                  ),
                ),
              ),
              if (_far && visible)
                PositionedDirectional(
                  end: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: SafeArea(
                    child: _ScrollToTopButton(onPressed: widget.onScrollToTop),
                  ),
                ),
              if (focus)
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  height: kToolbarHeight + MediaQuery.paddingOf(context).top,
                  child: _Hideable(
                    visible: visible,
                    child: AppTopBar(
                      key: const ValueKey('focus-bar'),
                      title: _scrolled ? widget.title : '',
                      showDivider: _scrolled,
                      actions: [
                        ...widget.focusActions,
                        AppIconButton(
                          key: const ValueKey('exit-focus-mode'),
                          icon: AppIcons.exitFocusMode,
                          tooltip: l10n.exitFocusMode,
                          onPressed: widget.onExitFocus,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slides [child] up out of sight; while hidden it cannot be tapped,
/// focused or read. No movement when the device asks for less motion.
class _Hideable extends StatelessWidget {
  const _Hideable({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: IgnorePointer(
      ignoring: !visible,
      child: ExcludeFocus(
        excluding: !visible,
        child: ExcludeSemantics(
          excluding: !visible,
          child: AnimatedSlide(
            offset: visible ? Offset.zero : const Offset(0, -1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _ScrollToTopButton extends StatelessWidget {
  const _ScrollToTopButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      key: const ValueKey('scroll-to-top'),
      icon: const Icon(AppIcons.scrollToTop),
      tooltip: AppLocalizations.of(context).scrollToTop,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        side: BorderSide(color: scheme.outline),
      ),
    );
  }
}
