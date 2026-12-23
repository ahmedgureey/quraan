import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// One option of [ChoiceSegments].
class ChoiceSegment {
  const ChoiceSegment({
    required this.key,
    required this.selected,
    required this.onTap,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  final Key key;
  final bool selected;
  final VoidCallback onTap;

  /// Built with the style that fits the option's state.
  final Widget Function(TextStyle style) label;
  final IconData? icon;

  /// Replaces what [label] says, for an option shown as a picture.
  final String? semanticLabel;
}

/// A "pick one" control: the options next to each other, equally wide. On
/// narrow screens or with large text they go under each other, so labels
/// never break inside a word. Every pick-one setting uses it
/// (DESIGN_SYSTEM.md §4).
class ChoiceSegments extends StatelessWidget {
  const ChoiceSegments({
    super.key,
    required this.segments,
    this.minSegmentWidth = 92,
  });

  final List<ChoiceSegment> segments;

  /// Room one option needs at normal text size.
  final double minSegmentWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      if (constraints.maxWidth < minSegmentWidth * segments.length * scale) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final s in segments) _Segment(s)],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final s in segments) Expanded(child: _Segment(s))],
        ),
      );
    },
  );
}

class _Segment extends StatelessWidget {
  _Segment(this.segment) : super(key: segment.key);

  final ChoiceSegment segment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    final selected = segment.selected;
    final label = segment.label(
      selected
          ? type.button.copyWith(color: colors.onSelected)
          : type.button.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: segment.semanticLabel,
      child: Material(
        color: selected ? colors.selected : Colors.transparent,
        // The edge and the heavier label show the choice without colour.
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: selected
              ? BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: AppBorderWidth.focus,
                )
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: segment.onTap,
          borderRadius: AppRadius.mdAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xxs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (segment.icon != null) ...[
                    Icon(
                      segment.icon,
                      size: AppIconSize.md,
                      color: selected ? colors.onSelected : colors.icon,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  Flexible(
                    child: ExcludeSemantics(
                      excluding: segment.semanticLabel != null,
                      child: label,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
