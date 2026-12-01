import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/state_views.dart';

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
      body: SafeArea(
        child: _failed
            ? ErrorView(
                message: l10n.contentLoadError,
                onRetry: () => unawaited(_start()),
              )
            : const LoadingView(),
      ),
    );
  }
}
