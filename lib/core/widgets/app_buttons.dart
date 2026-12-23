import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Main call to action (one per screen at most). Disabled when [onPressed] is null.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Stretch to the available width (e.g. bottom of a form).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? FilledButton(onPressed: onPressed, child: _Label(label))
        : FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: AppIconSize.md),
            label: _Label(label),
          );
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// Secondary action: outlined, same size as the primary button.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAtEnd = false,
    this.compact = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Puts the icon after the label (e.g. a "Next" arrow on the end side).
  final bool iconAtEnd;

  /// Less space at the sides, for two buttons next to each other: the label
  /// gets the room and wraps less.
  final bool compact;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? OutlinedButton(onPressed: onPressed, child: _Label(label))
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: compact
                ? OutlinedButton.styleFrom(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.sm,
                    ),
                  )
                : null,
            icon: Icon(icon, size: AppIconSize.md),
            iconAlignment: iconAtEnd ? IconAlignment.end : IconAlignment.start,
            label: _Label(label),
          );
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// Icon-only button. A [tooltip] is required: it is also the screen-reader label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isSelected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon),
    color: isSelected ? Theme.of(context).colorScheme.primary : null,
    tooltip: tooltip,
    isSelected: isSelected,
    onPressed: onPressed,
  );
}

/// Button label that wraps instead of clipping long translations.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, textAlign: TextAlign.center, softWrap: true);
}
