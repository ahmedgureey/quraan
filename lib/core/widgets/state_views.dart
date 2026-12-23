import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_buttons.dart';

/// Centred loading indicator with an accessible label.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final label = message ?? AppLocalizations.of(context).loading;
    return Center(
      child: Semantics(
        label: label,
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(message!, style: context.typography.supporting),
            ],
          ],
        ),
      ),
    );
  }
}

/// Neutral message when there is nothing to show (e.g. no search results).
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.title,
    this.icon = AppIcons.empty,
  });

  final String? title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => _StateLayout(
    icon: icon,
    iconColor: Theme.of(context).colorScheme.primary,
    title: title ?? AppLocalizations.of(context).emptyTitle,
    message: message,
  );
}

/// Error message with an optional recovery action. Never shows stack traces.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
    this.retryLabel,
    this.technicalDetails,
  });

  final String? title;
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  /// Developer-only detail (pass it only in debug builds). Shown small and
  /// selectable under the message; never pass it in release builds.
  final String? technicalDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateLayout(
      icon: AppIcons.error,
      iconColor: context.colors.error,
      title: title ?? l10n.errorTitle,
      message: message,
      details: technicalDetails,
      action: onRetry == null
          ? null
          : AppPrimaryButton(
              label: retryLabel ?? l10n.retry,
              onPressed: onRetry,
            ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.action,
    this.details,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final Widget? action;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppLayout.stateIconSize,
                height: AppLayout.stateIconSize,
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  border: Border.all(color: context.colors.divider),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: AppIconSize.xl, color: iconColor),
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: type.sectionHeading,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: type.supporting,
                textAlign: TextAlign.center,
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.lg),
                action!,
              ],
              if (details != null) ...[
                const SizedBox(height: AppSpacing.lg),
                SelectableText(
                  details!,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: type.reference.copyWith(fontFamily: 'monospace'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
