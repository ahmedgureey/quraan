import 'package:flutter/material.dart';

/// Smaller/larger buttons around a slider with a few fixed steps. The
/// current value is not drawn here: the row above the control shows it.
class SteppedSlider extends StatelessWidget {
  const SteppedSlider({
    super.key,
    required this.keyPrefix,
    required this.steps,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.decreaseIcon,
    required this.decreaseLabel,
    required this.increaseIcon,
    required this.increaseLabel,
  });

  /// The buttons get the keys `<prefix>-decrease` and `<prefix>-increase`.
  final String keyPrefix;
  final List<double> steps;
  final double value;
  final ValueChanged<double> onChanged;

  /// What the slider changes, for screen readers.
  final String label;
  final IconData decreaseIcon;
  final String decreaseLabel;
  final IconData increaseIcon;
  final String increaseLabel;

  static String percent(double value) => '${(value * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final index = steps.indexOf(value).clamp(0, steps.length - 1);
    void go(int i) => onChanged(steps[i]);
    return Row(
      children: [
        IconButton(
          key: ValueKey('$keyPrefix-decrease'),
          icon: Icon(decreaseIcon),
          tooltip: decreaseLabel,
          onPressed: index > 0 ? () => go(index - 1) : null,
        ),
        Expanded(
          // Read as "Text size, 115%, slider". Slider uses its label as
          // the spoken label; the value bubble is off so the label is
          // never drawn.
          child: SliderTheme(
            data: SliderTheme.of(context)
                .copyWith(showValueIndicator: ShowValueIndicator.never),
            child: Slider(
              value: index.toDouble(),
              max: (steps.length - 1).toDouble(),
              divisions: steps.length - 1,
              label: label,
              semanticFormatterCallback: (_) => percent(steps[index]),
              onChanged: (v) => go(v.round()),
            ),
          ),
        ),
        IconButton(
          key: ValueKey('$keyPrefix-increase'),
          icon: Icon(increaseIcon),
          tooltip: increaseLabel,
          onPressed: index < steps.length - 1 ? () => go(index + 1) : null,
        ),
      ],
    );
  }
}
