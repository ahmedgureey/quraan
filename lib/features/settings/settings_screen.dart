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
import '../../core/widgets/language_selector.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/reading_options.dart';
import '../../core/widgets/settings_row.dart';
import '../../core/widgets/theme_mode_selector.dart';
import '../../data/services/contact_service.dart';
import '../library/user_data_messages.dart';

/// Settings (SCREEN_FLOW.md §2.6): language, appearance, reading size and
/// app information. Every change applies immediately and is saved locally.
/// Compact on purpose: at normal text size it is one page on a phone.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).settingsController;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(title: l10n.settingsTitle),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final settings = controller.settings;
            return ListView(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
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
                      LanguageSelector(
                        value: settings.language,
                        onChanged: (language) =>
                            unawaited(controller.setLanguage(language)),
                      ),

                      SettingsGroupLabel(l10n.settingsTheme),
                      ThemeModeSelector(
                        value: settings.themeMode,
                        onChanged: (mode) =>
                            unawaited(controller.setThemeMode(mode)),
                      ),

                      const SizedBox(height: AppSpacing.xs),
                      ReadingOptions(
                        textScale: settings.textScale,
                        onTextScale: (scale) =>
                            unawaited(controller.setTextScale(scale)),
                        preferences: settings.reading,
                        onChanged: (reading) =>
                            unawaited(controller.setReading(reading)),
                      ),

                      SettingsGroupLabel(l10n.contactTitle),
                      const _Contact(),

                      const SizedBox(height: AppSpacing.xs),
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
                            key: const ValueKey('settings-about'),
                            icon: AppIcons.info,
                            title: l10n.aboutTitle,
                            value:
                                '${l10n.settingsVersion} '
                                '$kAppVersion ($kAppBuildNumber)',
                            onTap: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.about),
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

/// The owner's WhatsApp number and email. A tap opens WhatsApp or the email
/// app; where there is none, the number or address is copied.
class _Contact extends StatelessWidget {
  const _Contact();

  static const _service = ContactService();

  Future<void> _report(
    BuildContext context,
    Future<ContactOutcome> opening,
  ) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await opening;
    if (!context.mounted) return;
    switch (outcome) {
      case ContactOutcome.opened:
        break;
      case ContactOutcome.copied:
        showAppMessage(context, l10n.contactCopied);
      case ContactOutcome.failed:
        showAppMessage(context, l10n.copyFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RowGroup(
      children: [
        SettingsRow(
          key: const ValueKey('contact-whatsapp'),
          icon: AppIcons.chat,
          title: l10n.contactWhatsApp,
          value: kContactWhatsApp,
          onTap: () => unawaited(
            _report(
              context,
              _service.whatsApp(
                kContactWhatsAppInternational,
                shown: kContactWhatsApp,
              ),
            ),
          ),
        ),
        SettingsRow(
          key: const ValueKey('contact-email'),
          icon: AppIcons.email,
          title: l10n.contactEmail,
          value: kContactEmail,
          onTap: () =>
              unawaited(_report(context, _service.email(kContactEmail))),
        ),
      ],
    );
  }
}
