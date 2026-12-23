import 'package:flutter/material.dart';

import '../constants/reading_preferences.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';
import 'choice_segments.dart';
import 'stepped_control.dart';
import 'text_size_control.dart';

/// Every reading control, used in Settings and in the reading options sheet
/// of a Surah. Changes apply at once; the owner saves them.
class ReadingOptions extends StatelessWidget {
  const ReadingOptions({
    super.key,
    required this.textScale,
    required this.onTextScale,
    required this.preferences,
    required this.onChanged,
    this.showPreview = true,
  });

  final double textScale;
  final ValueChanged<double> onTextScale;
  final ReadingPreferences preferences;
  final ValueChanged<ReadingPreferences> onChanged;
  final bool showPreview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = preferences;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextSizeControl(
            value: textScale,
            onChanged: onTextScale,
            showPreview: showPreview,
          ),
          const _Line(),
          SteppedControl(
            keyPrefix: 'line-height',
            steps: kLineHeightSteps,
            value: p.lineHeight,
            onChanged: (v) => onChanged(p.copyWith(lineHeight: v)),
            label: l10n.lineHeight,
            decreaseLabel: l10n.lineHeightDecrease,
            increaseLabel: l10n.lineHeightIncrease,
          ),
          const _Line(),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              0,
            ),
            child: MergeSemantics(
              child: Wrap(
                spacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.arabicFont, style: context.typography.rowTitle),
                  // The chosen font by name; the options show how it looks.
                  Text(
                    p.arabicFont.displayName,
                    style: context.typography.supporting,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xxs),
            child: ChoiceSegments(
              minSegmentWidth: 64,
              segments: [
                for (final font in ArabicFont.values)
                  ChoiceSegment(
                    key: ValueKey('arabic-font-${font.name}'),
                    selected: p.arabicFont == font,
                    onTap: () => onChanged(p.copyWith(arabicFont: font)),
                    semanticLabel: font.displayName,
                    label: (style) => Text(
                      ArabicFont.sample,
                      textDirection: TextDirection.rtl,
                      style: context.typography
                          .forReading(font, 1)
                          .surahNameArabic
                          .copyWith(color: style.color),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) => const Divider(
    height: AppBorderWidth.hairline,
    indent: AppSpacing.md,
    endIndent: AppSpacing.md,
  );
}
