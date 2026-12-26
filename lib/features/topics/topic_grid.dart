import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/readable_width.dart';
import '../../data/models/topic.dart';

/// The topics under the empty search field, as many side by side as fit at
/// the reader's text size. A tap opens the teachings of a topic.
class TopicGrid extends StatelessWidget {
  const TopicGrid({super.key, required this.topics});

  final List<Topic> topics;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
    child: ReadableWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                AppLocalizations.of(context).topicsHeading,
                style: context.typography.rowTitle,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final least = MediaQuery.textScalerOf(context)
                  .scale(AppLayout.topicTileMinWidth);
              final columns =
                  ((constraints.maxWidth + AppSpacing.xs) /
                          (least + AppSpacing.xs))
                      .floor()
                      .clamp(1, topics.length);
              return Column(
                children: [
                  for (var i = 0; i < topics.length; i += columns)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: AppSpacing.xs,
                      ),
                      // Tiles of one row are equally high.
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.xs,
                          children: [
                            for (var j = i; j < i + columns; j++)
                              Expanded(
                                child: j < topics.length
                                    ? _TopicTile(topics[j])
                                    : const SizedBox.shrink(),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _TopicTile extends StatelessWidget {
  const _TopicTile(this.topic);

  final Topic topic;

  @override
  Widget build(BuildContext context) => AppCard(
    child: MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          key: ValueKey('topic-${topic.id}'),
          onTap: () => openTopic(context, topic.id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    AppIcons.topics[topic.id] ?? AppIcons.themes,
                    size: AppIconSize.sm,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      topic.name.of(AppLocales.of(context))!,
                      style: context.typography.button,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
