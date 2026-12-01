import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Discrete text-size control: smaller/larger buttons, a stepped slider and a
/// live preview sentence rendered at the chosen size.
class TextSizeControl extends StatelessWidget {
  const TextSizeControl({
    super.key,
    required this.value,
    required this.onChanged,
    this.steps = kTextScaleSteps,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final List<double> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = steps.indexOf(value).clamp(0, steps.length - 1);
    final percent = '${(steps[index] * 100).round()}%';

    void go(int i) => onChanged(steps[i]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('text-size-decrease'),
              icon: const Icon(AppIcons.textSmaller),
              tooltip: l10n.textSizeDecrease,
              onPressed: index > 0 ? () => go(index - 1) : null,
            ),
            Expanded(
              child: Slider(
                value: index.toDouble(),
                max: (steps.length - 1).toDouble(),
                divisions: steps.length - 1,
                label: percent,
                semanticFormatterCallback: (_) => percent,
                onChanged: (v) => go(v.round()),
              ),
            ),
            IconButton(
              key: const ValueKey('text-size-increase'),
              icon: const Icon(AppIcons.textLarger),
              tooltip: l10n.textSizeIncrease,
              onPressed: index < steps.length - 1 ? () => go(index + 1) : null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xs,
          ),
          // The app applies the chosen size globally, so the preview simply
          // inherits the ambient text scaler and updates live.
          child: Text(l10n.textSizePreview, style: context.typography.body),
        ),
      ],
    );
  }
}
