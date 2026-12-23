import 'package:flutter/widgets.dart';

import '../constants/reading_preferences.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../utils/text_scale.dart';

/// Carries the user's reading text size and reading preferences (Settings →
/// Reading) down the tree.
///
/// The app-wide text scaler follows only the OS setting, so titles, buttons
/// and navigation keep their size; the reading size, line height and Arabic
/// font are applied where content is read, through [ReadingTextScale]
/// (Phases 16 and 25).
class ReadingScale extends InheritedWidget {
  const ReadingScale({
    super.key,
    required this.scale,
    this.preferences = const ReadingPreferences(),
    required super.child,
  });

  final double scale;
  final ReadingPreferences preferences;

  /// The reading scale, or 1.0 when no [ReadingScale] is above [context].
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReadingScale>()?.scale ?? 1.0;

  static ReadingPreferences preferencesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReadingScale>()?.preferences ??
      const ReadingPreferences();

  @override
  bool updateShouldNotify(ReadingScale oldWidget) =>
      scale != oldWidget.scale || preferences != oldWidget.preferences;
}

/// Applies the reading text size to [child]: the ambient (OS) text scale
/// times [scale] (or the inherited [ReadingScale]), clamped like the rest of
/// the app (SCREEN_FLOW.md §4). Also applies the chosen line height and
/// Arabic font.
class ReadingTextScale extends StatelessWidget {
  const ReadingTextScale({super.key, this.scale, required this.child});

  /// Overrides the inherited reading scale (used by the Settings preview).
  final double? scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final preferences = ReadingScale.preferencesOf(context);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: effectiveTextScaler(
          MediaQuery.textScalerOf(context),
          scale ?? ReadingScale.of(context),
        ),
      ),
      child: ReadingTypography(
        typography: context.typography.forReading(
          preferences.arabicFont,
          preferences.lineHeight,
        ),
        child: child,
      ),
    );
  }
}
