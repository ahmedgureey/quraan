import 'package:flutter/widgets.dart';

import '../constants/reading_preferences.dart';
import '../theme/app_spacing.dart';
import 'reading_text_scale.dart';

/// Centres content and caps its width for comfortable line lengths on
/// tablets and landscape phones. Applies the standard page gutter.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.pageGutter,
    ),
  }) : width = null;

  /// Reading content, at the [width] the reader chose. On a phone, where no
  /// choice reaches its maximum, the gutter changes instead.
  const ReadableWidth.reading({
    super.key,
    required this.child,
    required ReadingWidth this.width,
  }) : padding = null;

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ReadingWidth? width;

  /// Below this width (at normal text size) the narrow choice adds no
  /// margin: lines would hold too few words.
  static const double _minWidthForMargin = 360;

  double _gutter(BuildContext context) {
    switch (width) {
      case ReadingWidth.narrow:
        final scale =
            MediaQuery.textScalerOf(context).scale(1) *
            ReadingScale.of(context);
        return MediaQuery.sizeOf(context).width / scale >= _minWidthForMargin
            ? AppSpacing.xl
            : AppSpacing.pageGutter;
      case ReadingWidth.wide:
        return AppSpacing.xs;
      case ReadingWidth.standard || null:
        return AppSpacing.pageGutter;
    }
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: switch (width) {
          ReadingWidth.narrow => AppLayout.narrowContentWidth,
          ReadingWidth.wide => AppLayout.wideContentWidth,
          ReadingWidth.standard || null => AppLayout.maxContentWidth,
        },
      ),
      // Fill the column so short children start-align instead of centring.
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding:
              padding ??
              EdgeInsetsDirectional.symmetric(horizontal: _gutter(context)),
          child: child,
        ),
      ),
    ),
  );
}
