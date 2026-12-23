import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'surah_number_badge.dart';

/// A separate item or a group of rows on its own surface: one rounded shape
/// with a hairline edge and no shadow. Long reading paragraphs stay on the
/// page background, outside cards (DESIGN_SYSTEM.md §4).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = EdgeInsetsDirectional.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.lgAll,
      side: BorderSide(color: context.colors.divider),
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// Settings-style rows on one card, with a hairline between them.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          // Starts under the row titles, after the icon tile.
          if (i > 0)
            const Divider(
              height: AppBorderWidth.hairline,
              indent: AppSpacing.sm + AppLayout.iconTileSize + AppSpacing.sm,
            ),
          child,
        ],
      ],
    ),
  );
}

/// The emerald panel behind a screen's one main item (the Surah being read,
/// "Continue reading"), with part of the app's star as a faint ornament.
/// At most one per screen.
class HeroPanel extends StatelessWidget {
  const HeroPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.hero,
      clipBehavior: Clip.antiAlias,
      borderRadius: AppRadius.xlAll,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -48,
            top: -48,
            child: ExcludeSemantics(
              child: CustomPaint(
                size: const Size.square(176),
                painter: EightPointStarPainter(
                  color: colors.heroAccent.withValues(alpha: 0.18),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// An icon on a small tinted square. Decorative: the text beside it says
/// the same.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.enabled = true});

  final IconData icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: AppLayout.iconTileSize,
      height: AppLayout.iconTileSize,
      decoration: BoxDecoration(
        color: enabled ? colors.selected : colors.surfaceMuted,
        borderRadius: AppRadius.smAll,
      ),
      child: Icon(
        icon,
        size: AppIconSize.md,
        color: enabled ? colors.onSelected : colors.disabled,
      ),
    );
  }
}
