import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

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
    return Column(
      children: [
        for (final (mode, icon, label) in options)
          _ThemeOption(
            key: ValueKey('theme-${mode.name}'),
            icon: icon,
            label: label,
            selected: value == mode,
            onTap: () => onChanged(mode),
          ),
      ],
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      // Same selected fill as the language options above it, so every
      // "pick one" control in Settings shows its choice the same way.
      child: Material(
        color: selected ? colors.selected : Colors.transparent,
        borderRadius: AppRadius.mdAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Icon(icon, color: selected ? colors.onSelected : colors.icon),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      label,
                      style: selected
                          ? context.typography.surahName.copyWith(
                              color: colors.onSelected,
                            )
                          : context.typography.rowTitle,
                    ),
                  ),
                  Icon(
                    selected ? AppIcons.selected : AppIcons.unselected,
                    color: selected ? scheme.primary : colors.border,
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
