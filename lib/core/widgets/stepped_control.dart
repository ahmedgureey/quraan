import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// A setting with a few fixed steps on one line: its name, then a smaller
/// button, the present value and a larger button. With large text the
/// buttons go under the name.
class SteppedControl extends StatelessWidget {
  const SteppedControl({
    super.key,
    required this.keyPrefix,
    required this.steps,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.decreaseLabel,
    required this.increaseLabel,
  });

  /// The buttons get the keys `<prefix>-decrease` and `<prefix>-increase`.
  final String keyPrefix;
  final List<double> steps;
  final double value;
  final ValueChanged<double> onChanged;
  final String label;
  final String decreaseLabel;
  final String increaseLabel;

  static String percent(double value) => '${(value * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final index = steps.indexOf(value).clamp(0, steps.length - 1);
    void go(int i) => onChanged(steps[i]);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final name = Text(label, style: type.rowTitle);
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: ValueKey('$keyPrefix-decrease'),
          icon: const Icon(AppIcons.less),
          tooltip: decreaseLabel,
          onPressed: index > 0 ? () => go(index - 1) : null,
        ),
        // Wide enough for "150%", so the buttons stay in place.
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: 44 * scale),
          // Read as "Text size, 115%", also when a button changes it.
          child: Semantics(
            container: true,
            liveRegion: true,
            label: label,
            value: percent(steps[index]),
            child: ExcludeSemantics(
              child: Text(
                percent(steps[index]),
                style: type.rowTitle,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        IconButton(
          key: ValueKey('$keyPrefix-increase'),
          icon: const Icon(AppIcons.plus),
          tooltip: increaseLabel,
          onPressed: index < steps.length - 1 ? () => go(index + 1) : null,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.xxs,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth < 96 + 160 * scale
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.xs),
                  ExcludeSemantics(child: name),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: buttons,
                  ),
                ],
              )
            : Row(
                children: [
                  // The value beside it says the name too.
                  Expanded(child: ExcludeSemantics(child: name)),
                  buttons,
                ],
              ),
      ),
    );
  }
}
