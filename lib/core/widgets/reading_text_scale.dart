import 'package:flutter/widgets.dart';

import '../utils/text_scale.dart';

/// Carries the user's reading text size (Settings → Reading) down the tree.
///
/// The app-wide text scaler follows only the OS setting, so titles, buttons
/// and navigation keep their size; the reading size is applied where content
/// is read, through [ReadingTextScale] (Phase 16).
class ReadingScale extends InheritedWidget {
  const ReadingScale({super.key, required this.scale, required super.child});

  final double scale;

  /// The reading scale, or 1.0 when no [ReadingScale] is above [context].
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReadingScale>()?.scale ?? 1.0;

  @override
  bool updateShouldNotify(ReadingScale oldWidget) => scale != oldWidget.scale;
}

/// Applies the reading text size to [child]: the ambient (OS) text scale
/// times [scale] (or the inherited [ReadingScale]), clamped like the rest of
/// the app (SCREEN_FLOW.md §4).
class ReadingTextScale extends StatelessWidget {
  const ReadingTextScale({super.key, this.scale, required this.child});

  /// Overrides the inherited reading scale (used by the Settings preview).
  final double? scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: effectiveTextScaler(
          MediaQuery.textScalerOf(context),
          scale ?? ReadingScale.of(context),
        ),
      ),
      child: child,
    );
  }
}
