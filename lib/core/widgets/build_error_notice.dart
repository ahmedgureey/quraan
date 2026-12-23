import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_spacing.dart';

/// Shown in release builds in place of a part of the screen that failed to
/// build (Flutter would show an empty grey box). The rest of the screen
/// keeps working. The error itself still goes to the device log.
///
/// It may appear anywhere, even above the app's theme and localizations, so
/// it uses only what works without them.
class BuildErrorNotice extends StatelessWidget {
  const BuildErrorNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        lookupAppLocalizations(kFallbackLanguage.locale);
    final direction = l10n.localeName == AppLanguage.ar.code
        ? TextDirection.rtl
        : TextDirection.ltr;
    return Directionality(
      textDirection: direction,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Text(
          l10n.partFailed,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
    );
  }
}
