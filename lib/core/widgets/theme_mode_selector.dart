import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import 'app_card.dart';
import 'choice_row.dart';

/// System / Light / Dark choice. Each option is a full-width radio row
/// (icon + label) rather than a segmented control, so long Somali labels and
/// large text never truncate.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = [
      (ThemeMode.system, AppIcons.themeSystem, l10n.themeSystem),
      (ThemeMode.light, AppIcons.themeLight, l10n.themeLight),
      (ThemeMode.dark, AppIcons.themeDark, l10n.themeDark),
    ];
    return AppCard(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xxs),
      child: Column(
        children: [
          for (final (mode, icon, label) in options)
            ChoiceRow(
              key: ValueKey('theme-${mode.name}'),
              icon: icon,
              label: label,
              selected: value == mode,
              onTap: () => onChanged(mode),
            ),
        ],
      ),
    );
  }
}
