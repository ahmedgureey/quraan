import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// One option of a "pick one" list: a full-width radio row, so long labels
/// and large text wrap instead of truncating. Every such list in the app
/// shows its choice the same way (DESIGN_SYSTEM.md §4).
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    this.icon,
    required this.label,
    this.detail,
    required this.selected,
    required this.onTap,
  });

  final IconData? icon;
  final String label;

  /// Extra line under the label (e.g. a font sample).
  final Widget? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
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
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: selected ? colors.onSelected : colors.icon,
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: selected
                              ? context.typography.surahName.copyWith(
                                  color: colors.onSelected,
                                )
                              : context.typography.rowTitle,
                        ),
                        ?detail,
                      ],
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
