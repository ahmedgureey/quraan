import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Small uppercase-free group label above a set of settings rows.
class SettingsGroupLabel extends StatelessWidget {
  const SettingsGroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.xs,
      ),
      child: Text(
        text,
        style: context.typography.label.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

/// A settings row: leading icon, title, optional current value, and either a
/// chevron (navigates) or a custom trailing widget. Values wrap under the
/// title on narrow screens or with large text instead of clipping.
///
/// A row without [onTap] is a plain information row (e.g. app version).
/// Disabled styling only appears when [enabled] is explicitly false.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.trailing,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final colors = context.colors;
    final onTap = enabled ? this.onTap : null;

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(icon, color: enabled ? colors.icon : colors.disabled),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: type.rowTitle.copyWith(
                            color: enabled
                                ? colors.textPrimary
                                : colors.disabled,
                          ),
                        ),
                        if (value != null) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(value!, style: type.supporting),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null)
                    trailing!
                  else if (onTap != null)
                    Icon(
                      AppIcons.chevron,
                      size: AppIconSize.md,
                      color: colors.icon,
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

/// A settings row with an on/off switch. The whole row is one switch for
/// touch and for screen readers.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    return MergeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: AppRadius.mdAll,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(icon, color: context.colors.icon),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: type.rowTitle),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(description, style: type.supporting),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // The row itself takes keyboard focus.
                ExcludeFocus(
                  child: Switch(value: value, onChanged: onChanged),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
