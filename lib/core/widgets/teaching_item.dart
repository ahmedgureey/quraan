import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'reference_label.dart';

/// Whether a teaching is stated in the verses or derived by Tafsir
/// (DATA_MODEL.md §5.2). Presentation-level mirror of the data enum.
enum TeachingKind { explicit, derived }

/// One numbered command or prohibition: index, text, kind badge, verse
/// references and an optional sources disclosure. No card: items are
/// separated by spacing so a list of ten stays calm to read.
class TeachingItem extends StatelessWidget {
  const TeachingItem({
    super.key,
    required this.index,
    required this.text,
    required this.kind,
    required this.verses,
    this.title,
    this.sources = const [],
    this.highlighted = false,
    this.textIsNotice = false,
  });

  /// 1-based position in its section.
  final int index;

  /// Optional short heading shown above [text].
  final String? title;

  /// Explanation text (or a notice such as "not yet available in this
  /// language" when [textIsNotice] is true).
  final String text;

  /// Renders [text] as a muted notice instead of reading text.
  final bool textIsNotice;
  final TeachingKind kind;
  final List<VerseRange> verses;
  final List<String> sources;

  /// Briefly emphasised (e.g. when opened from a search result).
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final colors = context.colors;

    // One screen-reader node per teaching (number, title, text, kind and
    // verses), with "Show references" as its own button inside it.
    return Semantics(
      container: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: highlighted ? colors.selected : null,
          borderRadius: AppRadius.mdAll,
        ),
        // Baseline alignment keeps the index on the first line of the title
        // in every script; Arabic Naskh lines are much taller than Latin ones,
        // so a fixed top offset left the number floating above the text.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: AppLayout.teachingIndexWidth,
              child: Text(
                '$index.',
                // Keep "3." from rendering as ".3" in RTL.
                textDirection: TextDirection.ltr,
                style: type.number.copyWith(color: colors.accent),
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.5),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(title!, style: type.teachingTitle),
                    const SizedBox(height: AppSpacing.xxs),
                  ],
                  Text(
                    text,
                    style: textIsNotice
                        ? type.supporting.copyWith(fontStyle: FontStyle.italic)
                        : type.teaching,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TeachingKindBadge(kind: kind),
                      if (verses.isNotEmpty)
                        VerseReferenceLabel(ranges: verses),
                    ],
                  ),
                  if (sources.isNotEmpty) SourcesDisclosure(sources: sources),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small label with icon + text. Explicit and derived differ by icon,
/// wording and fill style, so colour is never the only signal.
class TeachingKindBadge extends StatelessWidget {
  const TeachingKindBadge({super.key, required this.kind});

  final TeachingKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final scheme = Theme.of(context).colorScheme;
    final isExplicit = kind == TeachingKind.explicit;
    final foreground = isExplicit ? colors.onSelected : colors.textSecondary;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: isExplicit ? colors.selected : null,
        border: isExplicit ? null : Border.all(color: scheme.outline),
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExplicit ? AppIcons.explicit : AppIcons.derived,
            size: AppIconSize.sm,
            color: foreground,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              isExplicit ? l10n.teachingExplicit : l10n.teachingDerived,
              style: context.typography.label.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
