import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Long-form reading paragraphs (e.g. the Surah overview). Plain text on the
/// page background, with no container, so long passages stay comfortable.
class ReadingBlock extends StatelessWidget {
  const ReadingBlock({super.key, required this.paragraphs, this.footer});

  final List<String> paragraphs;

  /// Optional widget under the text (e.g. a sources disclosure).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final style = context.typography.body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < paragraphs.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          Text(paragraphs[i], style: style),
        ],
        if (footer != null) ...[const SizedBox(height: AppSpacing.sm), footer!],
      ],
    );
  }
}
