import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The app's logo, chosen by the owner on 2026-12-23: a straight path rising
/// from an open book to a star, inside a mihrab arch. The same drawing as the
/// launcher icons (`docs/branding/logos/logo-kitaabka.svg`), so its colours are
/// the same in both themes. Decorative, so it is excluded from the semantics
/// tree; the app name next to it is read instead.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  /// The side of the original drawing; every number below is in its units.
  static const double _side = 1024;

  @override
  void paint(Canvas canvas, Size size) {
    final green = Paint()..color = AppPalette.lightHero;
    final cream = Paint()..color = AppPalette.lightBackground;
    final gold = Paint()..color = AppPalette.lightAccentDecorative;

    canvas
      ..save()
      ..scale(size.shortestSide / _side)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, _side, _side),
          const Radius.circular(_side * 0.23),
        ),
        green,
      )
      ..drawPath(
        Path()
          ..moveTo(242, 880)
          ..lineTo(242, 470)
          ..cubicTo(242, 320, 400, 250, 512, 130)
          ..cubicTo(624, 250, 782, 320, 782, 470)
          ..lineTo(782, 880)
          ..close(),
        cream,
      )
      ..drawPath(
        Path()..addPolygon(const [
          Offset(505, 430),
          Offset(519, 430),
          Offset(556, 706),
          Offset(468, 706),
        ], true),
        gold,
      )
      ..drawPath(_star(const Offset(512, 325), 76), gold)
      ..drawPath(_page(-1), green)
      ..drawPath(_page(1), green)
      ..restore();
  }

  static Path _star(Offset center, double radius) {
    final inner = radius * math.cos(math.pi / 4) / math.cos(math.pi / 8);
    return Path()..addPolygon([
      for (var i = 0; i < 16; i++)
        center +
            Offset.fromDirection(
              i * math.pi / 8 - math.pi / 2,
              i.isEven ? radius : inner,
            ),
    ], true);
  }

  /// One page of the book; [side] is -1 or 1. A logo is never mirrored.
  static Path _page(int side) {
    double x(double fromSpine) => 512 + side * fromSpine;
    return Path()
      ..moveTo(x(8), 701)
      ..cubicTo(x(61.75), 641.2, x(147.75), 636.6, x(223), 655)
      ..lineTo(x(223), 795)
      ..cubicTo(x(147.75), 776.6, x(61.75), 781.2, x(8), 841)
      ..close();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
