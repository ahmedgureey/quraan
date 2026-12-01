import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'surah_number_badge.dart';

/// TEMPORARY brand mark (final logo not yet approved, D-01): the app's
/// eight-pointed star outline around an open-book icon. Decorative, so it is
/// excluded from the semantics tree; the app name next to it is read instead.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: EightPointStarPainter(color: context.colors.accentDecorative),
        child: Center(
          child: Icon(
            AppIcons.surahList,
            size: size * 0.38,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
  );
}
