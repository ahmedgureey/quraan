import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/placeholder_scaffold.dart';

/// Phase 2 placeholder layout with working preference controls, used to verify
/// persistence, locale/RTL switching, theme and text scaling. Final UI: Phase 4.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).settingsController;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final settings = controller.settings;
        return PlaceholderScaffold(
          title: l10n.settingsTitle,
          children: [
            if (controller.lastSaveFailed)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 12),
                child: Text(
                  l10n.saveFailed,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ListTile(
              key: const ValueKey('settings-language'),
              title: Text(l10n.settingsLanguage),
              subtitle: Text(settings.language?.nativeName ?? ''),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.language,
                arguments: LanguageScreenMode.change,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.settingsTheme),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) =>
                  unawaited(controller.setThemeMode(selection.first)),
            ),
            const SizedBox(height: 16),
            Text(l10n.settingsTextSize),
            Slider(
              value: kTextScaleSteps
                  .indexOf(settings.textScale)
                  .clamp(0, kTextScaleSteps.length - 1)
                  .toDouble(),
              max: (kTextScaleSteps.length - 1).toDouble(),
              divisions: kTextScaleSteps.length - 1,
              label: '${(settings.textScale * 100).round()}%',
              onChanged: (value) => unawaited(
                controller.setTextScale(kTextScaleSteps[value.round()]),
              ),
            ),
            ListTile(
              title: Text(l10n.aboutTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
            ),
          ],
        );
      },
    );
  }
}
