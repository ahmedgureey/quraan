import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/state_views.dart';
import '../../data/content_exception.dart';

/// Brand mark + app name on a clean background, with a short fade-in.
/// The first run stays for [firstRunTime] so it can be read, then continues in
/// the device's language (Settings changes it). Later runs do not wait.
/// See SCREEN_FLOW.md §2.1.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const Duration firstRunTime = Duration(seconds: 3);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _timeout = Duration(seconds: 5);
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  Future<void> _start() async {
    setState(() => _error = null);
    final scope = AppScope.of(context);
    try {
      // Only the small Surah index is read at start-up; Surah files load on
      // demand when opened.
      await scope.surahRepository.listSurahs().timeout(_timeout);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
      return;
    }
    if (!scope.settingsController.settings.hasChosenLanguage) {
      await Future<void>.delayed(SplashScreen.firstRunTime);
      if (!mounted) return;
      // Saved, so the next start is not a first run.
      await scope.settingsController.setLanguage(AppLocales.of(context));
    }
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(fadeRouteTo(AppRoutes.surahs));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _error;
    if (error != null) {
      return Scaffold(
        body: SafeArea(
          child: ErrorView(
            message: error is UnsupportedSchemaException
                ? l10n.errorContentVersion
                : l10n.contentLoadError,
            technicalDetails: kDebugMode ? '$error' : null,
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
