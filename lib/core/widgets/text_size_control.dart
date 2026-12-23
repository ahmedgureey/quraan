import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'reading_text_scale.dart';
import 'stepped_slider.dart';

/// Discrete text-size control: smaller/larger buttons, a stepped slider and a
/// live preview sentence rendered at the chosen size.
class TextSizeControl extends StatelessWidget {
  const TextSizeControl({
    super.key,
    required this.value,
    required this.onChanged,
    this.steps = kTextScaleSteps,
    this.showPreview = true,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final List<double> steps;

  /// Off where the content itself is visible next to the control.
  final bool showPreview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = steps.indexOf(value).clamp(0, steps.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SteppedSlider(
          keyPrefix: 'text-size',
          steps: steps,
          value: value,
          onChanged: onChanged,
          label: l10n.settingsTextSize,
          decreaseIcon: AppIcons.textSmaller,
          decreaseLabel: l10n.textSizeDecrease,
          increaseIcon: AppIcons.textLarger,
          increaseLabel: l10n.textSizeIncrease,
        ),
        if (showPreview)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.sm,
            ),
            // Rendered at the chosen reading size, like Surah Details
            // content. Own node, so it is read here and not before the
            // whole screen. The builder picks up the reading typography.
            child: ReadingTextScale(
              key: const ValueKey('text-size-preview'),
              scale: steps[index],
              child: Semantics(
                container: true,
                child: Builder(
                  builder: (context) => Text(
                    l10n.textSizePreview,
                    style: context.typography.body,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
