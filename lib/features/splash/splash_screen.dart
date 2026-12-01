import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';

/// Initialises the app and routes to first-run language selection or home.
/// See SCREEN_FLOW.md §2.1.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _timeout = Duration(seconds: 5);
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  Future<void> _start() async {
    setState(() => _failed = false);
    final scope = AppScope.of(context);
    try {
      // Phase 2: proves bundled assets load offline. Phase 3 loads the content index here.
      await scope.assetLoader
          .loadObject(AssetPaths.setupCheck)
          .timeout(_timeout);
    } on Object {
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return;
    final hasLanguage = scope.settingsController.settings.hasChosenLanguage;
    await Navigator.of(context).pushReplacementNamed(
      hasLanguage ? AppRoutes.surahs : AppRoutes.language,
      arguments: hasLanguage ? null : LanguageScreenMode.firstRun,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(24),
          child: _failed
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.contentLoadError, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => unawaited(_start()),
                      child: Text(l10n.retry),
                    ),
                  ],
                )
              : Semantics(
                  label: l10n.loading,
                  child: const CircularProgressIndicator(),
                ),
        ),
      ),
    );
  }
}
