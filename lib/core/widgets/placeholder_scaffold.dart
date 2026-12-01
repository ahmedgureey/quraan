import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_top_bar.dart';
import 'readable_width.dart';

/// Temporary scaffold for screens not yet built (Phase 4+). Uses the design
/// system so placeholders look consistent, and is clearly labelled.
class PlaceholderScaffold extends StatelessWidget {
  const PlaceholderScaffold({
    super.key,
    required this.title,
    this.actions = const [],
    this.children = const [],
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Scaffold(
      appBar: AppTopBar(title: title, actions: actions),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.only(
            top: AppSpacing.xs,
            bottom: AppSpacing.xl,
          ),
          children: [
            ReadableWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        AppIcons.info,
                        size: AppIconSize.md,
                        color: colors.warning,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.placeholderNotice,
                          style: context.typography.supporting,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
