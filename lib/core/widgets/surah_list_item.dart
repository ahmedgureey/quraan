import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'surah_number_badge.dart';

/// One row of the Surah list: number badge, localized name, metadata and the
/// Arabic name. No card container: rows are separated by whitespace and a
/// hairline divider supplied by the list.
class SurahListItem extends StatelessWidget {
  const SurahListItem({
    super.key,
    required this.number,
    required this.name,
    required this.arabicName,
    required this.onTap,
    this.metadata,
    this.trailingNote,
  });

  final int number;

  /// Name in the current UI language.
  final String name;
  final String arabicName;

  /// e.g. "Makki · 7 āyāt".
  final String? metadata;

  /// Optional status note (e.g. "In preparation" in dev builds).
  final String? trailingNote;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final colors = context.colors;
    // Hide the Arabic duplicate when the UI is already Arabic.
    final showArabic = name != arabicName;

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.pageGutter,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                SurahNumberBadge(number: number),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: type.surahName),
                      if (metadata != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(metadata!, style: type.supporting),
                      ],
                      if (trailingNote != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          trailingNote!,
                          style: type.label.copyWith(color: colors.warning),
                        ),
                      ],
                    ],
                  ),
                ),
                if (showArabic) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      arabicName,
                      style: type.surahNameArabic,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
                const SizedBox(width: AppSpacing.xs),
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
    );
  }
}
