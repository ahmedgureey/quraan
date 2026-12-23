import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

/// Heading for a reading section (Overview / Commands / Prohibitions).
/// Meaning is carried by icon + text, never colour alone. Marked as a
/// header for screen-reader heading navigation.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.countLabel,
  });

  final IconData icon;
  final String title;

  /// Localized count, e.g. "6 items". Shown after the title.
  final String? countLabel;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final colors = context.colors;

    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
        child: Row(
          children: [
            IconTile(icon),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: title,
                  children: [
                    if (countLabel != null)
                      TextSpan(
                        text: '  ·  $countLabel',
                        style: type.label.copyWith(color: colors.textSecondary),
                      ),
                  ],
                ),
                style: type.sectionHeading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
