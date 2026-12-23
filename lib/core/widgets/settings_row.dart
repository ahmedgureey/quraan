import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

/// Small uppercase-free group label above a set of settings rows.
class SettingsGroupLabel extends StatelessWidget {
  const SettingsGroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.xxs,
        top: AppSpacing.xs,
        bottom: AppSpacing.xxs,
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                children: [
                  IconTile(icon, enabled: enabled),
                  const SizedBox(width: AppSpacing.sm),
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
