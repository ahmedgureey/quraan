import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'reading_text_scale.dart';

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
              // Read as "Text size, 115%, slider". Slider uses its label as
              // the spoken label; the value bubble is off so the label is
              // never drawn (the size is shown above and in the preview).
              child: SliderTheme(
                data: SliderTheme.of(context)
                    .copyWith(showValueIndicator: ShowValueIndicator.never),
                child: Slider(
                  value: index.toDouble(),
                  max: (steps.length - 1).toDouble(),
                  divisions: steps.length - 1,
                  label: l10n.settingsTextSize,
                  semanticFormatterCallback: (_) => percent,
                  onChanged: (v) => go(v.round()),
                ),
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
          // Rendered at the chosen reading size, like Surah Details content.
          // Own node, so it is read here and not before the whole screen.
          child: ReadingTextScale(
            key: const ValueKey('text-size-preview'),
            scale: steps[index],
            child: Semantics(
              container: true,
              child: Text(l10n.textSizePreview, style: context.typography.body),
            ),
          ),
        ),
      ],
    );
  }
}
