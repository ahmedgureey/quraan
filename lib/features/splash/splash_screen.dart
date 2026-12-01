import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/state_views.dart';

/// Brand mark + app name on a clean background, with a short fade-in.
/// Navigates as soon as start-up work is done: no artificial delay.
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
      // Proves bundled assets load offline. The data-layer phase loads the
      // content index here instead.
      await scope.assetLoader
          .loadObject(AssetPaths.setupCheck)
          .timeout(_timeout);
    } on Object {
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return;
    final hasLanguage = scope.settingsController.settings.hasChosenLanguage;
    await Navigator.of(context).pushReplacement(
      fadeRouteTo(hasLanguage ? AppRoutes.surahs : AppRoutes.language),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_failed) {
      return Scaffold(
        body: SafeArea(
          child: ErrorView(
            message: l10n.contentLoadError,
            onRetry: () => unawaited(_start()),
          ),
        ),
      );
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            builder: (context, value, child) =>
                Opacity(opacity: value, child: child),
            // Scrollable so very large text on small phones never overflows.
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandMark(),
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.appTitle,
                      style: context.typography.pageTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.splashTagline,
                    style: context.typography.supporting,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
