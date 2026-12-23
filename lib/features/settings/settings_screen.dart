import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/build_flags.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/language_option_tile.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/reading_options.dart';
import '../../core/widgets/settings_row.dart';
import '../../core/widgets/theme_mode_selector.dart';
import '../about/about_screen.dart';
import '../library/user_data_messages.dart';

/// Settings (SCREEN_FLOW.md §2.6): language, appearance, reading size and
/// app information. Every change applies immediately and is saved locally.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).settingsController;
    final l10n = AppLocalizations.of(context);
    void openAbout([AboutSection? section]) =>
        Navigator.of(context).pushNamed(AppRoutes.about, arguments: section);

    return Scaffold(
      appBar: AppTopBar(title: l10n.settingsTitle),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final settings = controller.settings;
            return ListView(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
              children: [
                ReadableWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!AppScope.of(context).storageAvailable)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: AppSpacing.sm,
                          ),
                          child: ContentNotice(
                            message: l10n.storageUnavailable,
                          ),
                        )
                      else if (controller.lastSaveFailed)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: AppSpacing.sm,
                          ),
                          child: Text(
                            l10n.saveFailed,
                            style: context.typography.supporting.copyWith(
                              color: context.colors.error,
                            ),
                          ),
                        ),

                      SettingsGroupLabel(l10n.settingsLanguage),
                      for (final language in AppLanguage.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            bottom: AppSpacing.xs,
                          ),
                          child: LanguageOptionTile(
                            key: ValueKey('settings-language-${language.code}'),
                            language: language,
                            selected: settings.language == language,
                            onTap: () =>
                                unawaited(controller.setLanguage(language)),
                          ),
                        ),

                      SettingsGroupLabel(l10n.settingsTheme),
                      ThemeModeSelector(
                        value: settings.themeMode,
                        onChanged: (mode) =>
                            unawaited(controller.setThemeMode(mode)),
                      ),

                      SettingsGroupLabel(l10n.settingsReading),
                      ReadingOptions(
                        textScale: settings.textScale,
                        onTextScale: (scale) =>
                            unawaited(controller.setTextScale(scale)),
                        preferences: settings.reading,
                        onChanged: (reading) =>
                            unawaited(controller.setReading(reading)),
                      ),

                      const SizedBox(height: AppSpacing.lg),
                      RowGroup(
                        children: [
                          SettingsRow(
                            key: const ValueKey('settings-reset'),
                            icon: AppIcons.reset,
                            title: l10n.settingsReset,
                            onTap: () async {
                              final confirmed = await showAppConfirmDialog(
                                context,
                                title: l10n.resetSettingsTitle,
                                message: l10n.resetSettingsMessage,
                                confirmLabel: l10n.resetAction,
                              );
                              if (confirmed) {
                                unawaited(controller.resetToDefaults());
                              }
                            },
                          ),

                          SettingsRow(
                            key: const ValueKey('settings-reset-progress'),
                            icon: AppIcons.recent,
                            title: l10n.resetProgress,
                            onTap: () async {
                              final userData = AppScope.of(context).userData;
                              final confirmed = await showAppConfirmDialog(
                                context,
                                title: l10n.resetProgress,
                                message: l10n.resetProgressMessage,
                                confirmLabel: l10n.resetAction,
                              );
                              if (!confirmed || !context.mounted) return;
                              unawaited(
                                reportIfNotSaved(
                                  context,
                                  Future.wait([
                                    controller.clearLastRead(),
                                    userData.clearPositions(),
                                  ]).then((saved) => saved.every((s) => s)),
                                ),
                              );
                            },
                          ),

                          SettingsRow(
                            key: const ValueKey('settings-backup'),
                            icon: AppIcons.backup,
                            title: l10n.backupTitle,
                            onTap: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.backup),
                          ),
                        ],
                      ),

                      SettingsGroupLabel(l10n.settingsAppInfo),
                      RowGroup(
                        children: [
                          SettingsRow(
                            key: const ValueKey('settings-about'),
                            icon: AppIcons.info,
                            title: l10n.aboutTitle,
                            onTap: openAbout,
                          ),
                          SettingsRow(
                            key: const ValueKey('settings-sources'),
                            icon: AppIcons.references,
                            title: l10n.settingsSources,
                            onTap: () => openAbout(AboutSection.sources),
                          ),
                          SettingsRow(
                            key: const ValueKey('settings-privacy'),
                            icon: AppIcons.privacy,
                            title: l10n.settingsPrivacy,
                            onTap: () => openAbout(AboutSection.privacy),
                          ),
                          SettingsRow(
                            icon: AppIcons.version,
                            title: l10n.settingsVersion,
                            value: '$kAppVersion ($kAppBuildNumber)',
                          ),
                          if (kDesignShowcaseEnabled)
                            SettingsRow(
                              key: const ValueKey('settings-design-showcase'),
                              icon: AppIcons.textSize,
                              // l10n-ignore: debug-only developer tool (kDesignShowcaseEnabled).
                              title: 'Design system (DEV ONLY)',
                              onTap: () =>
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.designShowcase),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
