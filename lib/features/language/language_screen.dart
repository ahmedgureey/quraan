import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/language_option_tile.dart';
import '../../core/widgets/readable_width.dart';

/// Language selection (first run or change from Settings). SCREEN_FLOW.md §2.2.
/// Built from design-system components; the selection logic is final.
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key, required this.mode});

  final LanguageScreenMode mode;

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
    final language = _selected!;
    final controller = AppScope.of(context).settingsController;
    final navigator = Navigator.of(context);
    await controller.setLanguage(language);
    if (widget.mode == LanguageScreenMode.firstRun) {
      await navigator.pushReplacementNamed(AppRoutes.surahs);
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Preview the screen (strings, direction and fonts) in the highlighted
    // language before it is saved.
    return Theme(
      data: isDark ? AppTheme.dark(selected) : AppTheme.light(selected),
      child: Localizations.override(
        context: context,
        locale: selected.locale,
        child: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Scaffold(
              appBar: AppTopBar(title: l10n.languageTitle),
              body: SafeArea(
                child: ListView(
                  padding: const EdgeInsetsDirectional.symmetric(
                    vertical: AppSpacing.md,
                  ),
                  children: [
                    ReadableWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                            label: widget.mode == LanguageScreenMode.firstRun
                                ? l10n.continueAction
                                : l10n.saveAction,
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
