import 'package:flutter/material.dart';

import '../../data/models/reference.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

export '../../data/models/reference.dart' show VerseRange;

/// Localized label for a verse-number reference (numbers only, never verse
/// text). [VerseRange] is the pure data value type shared with the models.
extension VerseRangeLabel on VerseRange {
  String label(AppLocalizations l10n) =>
      isSingle ? l10n.ayahSingle(from) : l10n.ayahRange(from, to);
}

/// Inline, low-emphasis verse references ("Āyah 4 · Āyāt 10–12").
class VerseReferenceLabel extends StatelessWidget {
  const VerseReferenceLabel({super.key, required this.ranges});

  final List<VerseRange> ranges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(
      ranges.map((r) => r.label(l10n)).join('  ·  '),
      style: context.typography.reference,
    );
  }
}

/// Collapsed-by-default list of Tafsir source names, so references stay
/// reachable without interrupting reading.
class SourcesDisclosure extends StatefulWidget {
  const SourcesDisclosure({
    super.key,
    required this.sources,
    this.initiallyExpanded = false,
  });

  /// Display names (e.g. "Tafsir al-Sa'di, vol. 1, p. 34").
  final List<String> sources;
  final bool initiallyExpanded;

  @override
  State<SourcesDisclosure> createState() => _SourcesDisclosureState();
}

class _SourcesDisclosureState extends State<SourcesDisclosure> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.typography;
    final colors = context.colors;
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // container: its own button node; otherwise it merges into the
        // paragraph or teaching above and turns that text into a button.
        Semantics(
          container: true,
          button: true,
          expanded: _expanded,
          child: InkWell(
            borderRadius: AppRadius.smAll,
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppLayout.minTouchTarget,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.references,
                    size: AppIconSize.sm,
                    color: primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      _expanded ? l10n.hideSources : l10n.showSources,
                      style: type.reference.copyWith(color: primary),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: Icon(
                      AppIcons.expand,
                      size: AppIconSize.md,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              bottom: AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final source in widget.sources)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: AppSpacing.xxs,
                    ),
                    child: Text(
                      source,
                      style: type.reference.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
