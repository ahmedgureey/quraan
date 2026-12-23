import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/reading_options.dart';

/// Opens the reading controls over the lower part of the Surah. The text
/// above stays visible and undimmed, so every change is seen at once.
Future<void> showReadingOptions(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: AppLayout.maxContentWidth,
        // On a phone held sideways 60% would leave no room for a control.
        maxHeight: math.max(MediaQuery.sizeOf(context).height * 0.6, 360),
      ),
      builder: (_) => const _ReadingOptionsSheet(),
    );

class _ReadingOptionsSheet extends StatelessWidget {
  const _ReadingOptionsSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context).settingsController;
    return SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: controller,
        // The title and Close stay in place while the controls scroll.
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.xs,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.readingOptions,
                        style: context.typography.sectionHeading,
                      ),
                    ),
                  ),
                  AppIconButton(
                    key: const ValueKey('close-reading-options'),
                    icon: AppIcons.clear,
                    tooltip: l10n.closeAction,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                key: const ValueKey('reading-options'),
                shrinkWrap: true,
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.md,
                  end: AppSpacing.md,
                  bottom: AppSpacing.lg,
                ),
                children: [
                  if (controller.lastSaveFailed)
                    Text(
                      l10n.saveFailed,
                      style: context.typography.supporting.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ReadingOptions(
                    textScale: controller.settings.textScale,
                    onTextScale: (v) => unawaited(controller.setTextScale(v)),
                    preferences: controller.settings.reading,
                    onChanged: (v) => unawaited(controller.setReading(v)),
                    showPreview: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
