import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'locale_tagged.dart';

/// A selectable language, always written in its own language and script.
class LanguageOptionTile extends StatelessWidget {
  const LanguageOptionTile({
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = Theme.of(context).colorScheme;
    final type = context.typography;
    final isUiRtl = Directionality.of(context) == TextDirection.rtl;

    // Radio semantics ("checked" / "not checked" in a group), the same as
    // the theme options; no extra "Selected" hint, which was read twice.
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: selected ? colors.selected : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(
            color: selected ? scheme.primary : colors.divider,
            width: selected ? AppBorderWidth.focus : AppBorderWidth.hairline,
          ),
        ),
        child: InkWell(
          borderRadius: AppRadius.mdAll,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: LocaleTagged(
                      text: language.nativeName,
                      locale: language.locale,
                      child: Text(
                        language.nativeName,
                        // Each name renders in its own script and direction.
                        textDirection: language.isRtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        // …but all names line up on the interface's start
                        // side, so "العربية" doesn't hug the radio icon in LTR.
                        textAlign: isUiRtl ? TextAlign.right : TextAlign.left,
                        style: type.surahName.copyWith(
                          fontFamily: language.isRtl
                              ? AppFonts.arabicUi
                              : AppFonts.latin,
                          color: selected
                              ? colors.onSelected
                              : colors.textPrimary,
                        ),
                      ),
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
