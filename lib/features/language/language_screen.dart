import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/language_option_tile.dart';
import '../../core/widgets/readable_width.dart';

/// First-run language selection (SCREEN_FLOW.md §2.2). Later changes happen
/// inline in Settings, so this screen has a single purpose.
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  AppLanguage? _selected;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Preselect the saved language, else the resolved app locale (FR-L2).
    _selected ??=
        AppScope.of(context).settingsController.settings.language ??
        AppLanguage.fromCode(Localizations.localeOf(context).languageCode) ??
        kFallbackLanguage;
  }

  Future<void> _confirm() async {
    final controller = AppScope.of(context).settingsController;
    final navigator = Navigator.of(context);
    await controller.setLanguage(_selected!);
    await navigator.pushReplacementNamed(AppRoutes.surahs);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Preview strings, direction and fonts in the highlighted language
    // before it is saved.
    return Theme(
      data: isDark ? AppTheme.dark(selected) : AppTheme.light(selected),
      child: Localizations.override(
        context: context,
        locale: selected.locale,
        child: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            final type = context.typography;
            return Scaffold(
              body: SafeArea(
                child: ListView(
                  padding: const EdgeInsetsDirectional.symmetric(
                    vertical: AppSpacing.xl,
                  ),
                  children: [
                    ReadableWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: BrandMark(size: 72)),
                          const SizedBox(height: AppSpacing.lg),
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.languageWelcome,
                              style: type.pageTitle,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.languageDescription,
                            style: type.supporting,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          for (final language in AppLanguage.values)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: LanguageOptionTile(
                                key: ValueKey('language-${language.code}'),
                                language: language,
                                selected: language == selected,
                                onTap: () =>
                                    setState(() => _selected = language),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          AppPrimaryButton(
                            key: const ValueKey('language-confirm'),
                            expand: true,
                            label: l10n.continueAction,
                            onPressed: () => unawaited(_confirm()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
