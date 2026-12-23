import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_card.dart';
import 'choice_segments.dart';
import 'locale_tagged.dart';

/// The app's languages, each always written in its own language and script.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AppLanguage? value;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsetsDirectional.all(AppSpacing.xxs),
    child: ChoiceSegments(
      segments: [
        for (final language in AppLanguage.values)
          ChoiceSegment(
            key: ValueKey('settings-language-${language.code}'),
            selected: value == language,
            onTap: () => onChanged(language),
            label: (style) => LocaleTagged(
              text: language.nativeName,
              locale: language.locale,
              child: Text(
                language.nativeName,
                textDirection: language.isRtl
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                textAlign: TextAlign.center,
                style: style.copyWith(
                  fontFamily: language.isRtl
                      ? AppFonts.arabicUi
                      : AppFonts.latin,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
