import 'package:flutter/material.dart';

import '../constants/reading_preferences.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';
import 'choice_row.dart';
import 'settings_row.dart';
import 'stepped_slider.dart';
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
    final colors = context.colors;
    final p = preferences;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Group(
          children: [
            SettingsRow(
              icon: AppIcons.textSize,
              title: l10n.settingsTextSize,
              value: SteppedSlider.percent(textScale),
            ),
            TextSizeControl(
              value: textScale,
              onChanged: onTextScale,
              showPreview: showPreview,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _Group(
          children: [
            SettingsRow(
              key: const ValueKey('line-height-value'),
              icon: AppIcons.lineHeight,
              title: l10n.lineHeight,
              value: SteppedSlider.percent(p.lineHeight),
            ),
            SteppedSlider(
              keyPrefix: 'line-height',
              steps: kLineHeightSteps,
              value: p.lineHeight,
              onChanged: (v) => onChanged(p.copyWith(lineHeight: v)),
              label: l10n.lineHeight,
              decreaseIcon: AppIcons.less,
              decreaseLabel: l10n.lineHeightDecrease,
              increaseIcon: AppIcons.plus,
              increaseLabel: l10n.lineHeightIncrease,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _Group(
          children: [
            SettingsRow(icon: AppIcons.readingWidth, title: l10n.readingWidth),
            for (final (width, label) in [
              (ReadingWidth.narrow, l10n.readingWidthNarrow),
              (ReadingWidth.standard, l10n.readingWidthStandard),
              (ReadingWidth.wide, l10n.readingWidthWide),
            ])
              ChoiceRow(
                key: ValueKey('reading-width-${width.name}'),
                label: label,
                selected: p.width == width,
                onTap: () => onChanged(p.copyWith(width: width)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _Group(
          children: [
            SettingsRow(
              icon: AppIcons.font,
              title: l10n.arabicFont,
              value: l10n.arabicFontInfo,
            ),
            for (final font in ArabicFont.values)
              ChoiceRow(
                key: ValueKey('arabic-font-${font.name}'),
                label: font.displayName,
                selected: p.arabicFont == font,
                onTap: () => onChanged(p.copyWith(arabicFont: font)),
                // Only a picture of the font; the name above identifies it.
                detail: ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: AppSpacing.xs,
                    ),
                    child: Text(
                      ArabicFont.sample,
                      textDirection: TextDirection.rtl,
                      style: context.typography
                          .forReading(font, 1)
                          .surahNameArabic
                          .copyWith(
                            color: p.arabicFont == font
                                ? colors.onSelected
                                : null,
                          ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        RowGroup(
          children: [
            SettingsSwitchRow(
              key: const ValueKey('focus-mode'),
              icon: AppIcons.focusMode,
              title: l10n.focusMode,
              description: l10n.focusModeInfo,
              value: p.focusMode,
              onChanged: (on) => onChanged(p.copyWith(focusMode: on)),
            ),
            SettingsSwitchRow(
              key: const ValueKey('keep-awake'),
              icon: AppIcons.keepAwake,
              title: l10n.keepAwake,
              description: l10n.keepAwakeInfo,
              value: p.keepAwake,
              onChanged: (on) => onChanged(p.copyWith(keepAwake: on)),
            ),
          ],
        ),
      ],
    );
  }
}

/// One setting with its control, on a card.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The row's own padding meets the card edge; the control below it
        // keeps a little distance.
        children.first,
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xxs,
            0,
            AppSpacing.xxs,
            AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children.sublist(1),
          ),
        ),
      ],
    ),
  );
}
