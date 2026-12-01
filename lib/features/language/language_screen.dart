import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/placeholder_scaffold.dart';

/// Language selection (first run or change from Settings). SCREEN_FLOW.md §2.2.
/// Phase 2 placeholder layout; the selection logic is final.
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
    // Preview the screen in the highlighted language before it is saved.
    return Localizations.override(
      context: context,
      locale: selected.locale,
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return PlaceholderScaffold(
            title: l10n.languageTitle,
            children: [
              for (final language in AppLanguage.values)
                Semantics(
                  inMutuallyExclusiveGroup: true,
                  selected: language == selected,
                  child: ListTile(
                    key: ValueKey('language-${language.code}'),
                    title: Text(
                      language.nativeName,
                      textDirection: language.isRtl
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                    ),
                    trailing: language == selected
                        ? const Icon(Icons.check_circle)
                        : const Icon(Icons.circle_outlined),
                    selected: language == selected,
                    onTap: () => setState(() => _selected = language),
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey('language-confirm'),
                onPressed: () => unawaited(_confirm()),
                child: Text(
                  widget.mode == LanguageScreenMode.firstRun
                      ? l10n.continueAction
                      : l10n.saveAction,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
