import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';
import 'locale_tagged.dart';
import 'surah_number_badge.dart';

/// One row of the Surah list: number badge, localized name, metadata and the
/// Arabic name, on its own card. The gutter and the gap between rows belong
/// to the item, so a list needs no separators.
class SurahListItem extends StatelessWidget {
  const SurahListItem({
    super.key,
    required this.number,
    required this.name,
    required this.arabicName,
    required this.onTap,
    this.metadata,
    this.trailingNote,
    this.trailing,
    this.overline,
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

  /// A button after the row (e.g. "Remove"), separate from the row's own tap.
  final Widget? trailing;

  /// Label above the row. With it the row is drawn on the emerald panel, as
  /// the main item of the screen ("Continue reading").
  final String? overline;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final colors = context.colors;
    // Hide the Arabic duplicate when the UI is already Arabic.
    final showArabic = name != arabicName;
    final isUiRtl = Directionality.of(context) == TextDirection.rtl;
    final onHero = overline != null;
    final nameStyle = onHero
        ? type.surahName.copyWith(color: colors.onHero)
        : type.surahName;
    final arabicStyle = onHero
        ? type.surahNameArabic.copyWith(color: colors.onHero)
        : type.surahNameArabic;
    final supporting = onHero
        ? type.supporting.copyWith(color: colors.onHeroMuted)
        : type.supporting;

    final row = MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: onHero ? AppSpacing.md : AppSpacing.sm,
                vertical: onHero ? AppSpacing.md : AppSpacing.sm,
              ),
              child: _withOverline(
                context,
                Row(
                  children: [
                    SurahNumberBadge(number: number, onHero: onHero),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Arabic name shares the title line when both fit, so
                          // metadata gets the full width and chevrons stay
                          // aligned. On narrow screens or large text it moves to
                          // its own line: an Arabic word must never be broken
                          // between lines (the letters would lose their joins).
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final nameText = Text(name, style: nameStyle);
                              if (!showArabic) return nameText;
                              final arabic = LocaleTagged(
                                text: arabicName,
                                locale: const Locale('ar'),
                                child: Text(
                                  arabicName,
                                  style: arabicStyle,
                                  textDirection: TextDirection.rtl,
                                  textAlign: isUiRtl
                                      ? TextAlign.left
                                      : TextAlign.right,
                                ),
                              );
                              final oneLine =
                                  _width(context, name, type.surahName, null) +
                                      AppSpacing.sm +
                                      _width(
                                        context,
                                        arabicName,
                                        type.surahNameArabic,
                                        TextDirection.rtl,
                                      ) <=
                                  constraints.maxWidth;
                              if (!oneLine) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [nameText, arabic],
                                );
                              }
                              return Row(
                                // Name at the start, Arabic name at the end.
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Flexible(child: nameText),
                                  const SizedBox(width: AppSpacing.sm),
                                  // Measured to fit above, so it keeps its full width.
                                  arabic,
                                ],
                              );
                            },
                          ),
                          if (metadata != null) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(metadata!, style: supporting),
                          ],
                          if (trailingNote != null) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              trailingNote!,
                              style: type.label.copyWith(
                                color: onHero
                                    ? colors.heroAccent
                                    : colors.warning,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // The button after the row takes the chevron's place.
                    if (trailing == null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        AppIcons.chevron,
                        size: AppIconSize.md,
                        color: onHero ? colors.onHero : colors.icon,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final item = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.pageGutter,
        vertical: AppSpacing.xxs,
      ),
      child: onHero
          ? HeroPanel(child: row)
          : AppCard(
              child: trailing == null
                  ? row
                  : Row(
                      children: [
                        Expanded(child: row),
                        trailing!,
                      ],
                    ),
            ),
    );
    // One node for the whole item, unless it holds a second button.
    return trailing == null ? MergeSemantics(child: item) : item;
  }

  Widget _withOverline(BuildContext context, Widget row) => overline == null
      ? row
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              overline!,
              style: context.typography.label.copyWith(
                color: context.colors.onHeroMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            row,
          ],
        );

  /// Single-line width of [text] as it would be painted here.
  static double _width(
    BuildContext context,
    String text,
    TextStyle style,
    TextDirection? direction,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: direction ?? Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
