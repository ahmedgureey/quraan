import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Surah number inside a thin eight-pointed star outline: the app's single,
/// restrained Islamic motif. The outline is decorative gold; the number uses
/// a text colour that meets contrast requirements on the fill.
class SurahNumberBadge extends StatelessWidget {
  const SurahNumberBadge({
    super.key,
    required this.number,
    this.size = AppLayout.surahBadgeSize,
    this.onHero = false,
  });

  final int number;
  final double size;

  /// Colours for the emerald panel.
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = context.typography.number.copyWith(
      color: onHero ? colors.onHero : colors.onSelected,
    );
    return Semantics(
      label: AppLocalizations.of(context).surahNumberLabel(number),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: EightPointStarPainter(
            color: onHero ? colors.heroAccent : colors.accentDecorative,
            fill: onHero ? null : colors.selected,
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(size * 0.2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                // The badge scales with its own size, not the text scaler, so
                // three-digit numbers never overflow the frame.
                child: Text(
                  '$number',
                  style: style,
                  textScaler: TextScaler.noScaling,
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two overlapping squares rotated 45° (rub el hizb outline). Shared by the
/// Surah number badge and the brand mark.
class EightPointStarPainter extends CustomPainter {
  const EightPointStarPainter({required this.color, this.fill});

  final Color color;

  /// Inside of the star; the outline is always drawn.
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppBorderWidth.hairline * 1.25
      ..strokeJoin = StrokeJoin.round;
    final center = size.center(Offset.zero);
    final half = size.shortestSide / 2 - paint.strokeWidth;
    // Side length that keeps the rotated square's corners inside the box.
    final side = half * math.sqrt2;
    final square = Rect.fromCenter(center: center, width: side, height: side);

    void squares(Paint paint) {
      canvas.drawRect(square, paint);
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(math.pi / 4)
        ..translate(-center.dx, -center.dy)
        ..drawRect(square, paint)
        ..restore();
    }

    if (fill case final fill?) squares(Paint()..color = fill);
    squares(paint);
  }

  @override
  bool shouldRepaint(EightPointStarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.fill != fill;
}
