import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/core/theme/app_colors.dart';
import 'package:hanuunkaquraanka/core/theme/app_theme.dart';

/// WCAG 2.1 relative luminance contrast ratio.
double contrast(Color a, Color b) {
  double channel(double c) =>
      c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color c) =>
      0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
  final la = luminance(a);
  final lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  const textAA = 4.5; // normal text
  const uiAA = 3.0; // large text, icons, control outlines

  for (final (name, c, brightness) in [
    ('light', AppColors.light, Brightness.light),
    ('dark', AppColors.dark, Brightness.dark),
  ]) {
    final scheme =
        (brightness == Brightness.light
                ? AppTheme.light(AppLanguage.en)
                : AppTheme.dark(AppLanguage.en))
            .colorScheme;

    group('$name palette meets WCAG AA', () {
      final backgrounds = {
        'background': c.background,
        'surface': c.surface,
        'surfaceMuted': c.surfaceMuted,
      };

      for (final bg in backgrounds.entries) {
        final textPairs = {
          'textPrimary': c.textPrimary,
          'textSecondary': c.textSecondary,
          'primary': scheme.primary,
          'secondary': scheme.secondary,
          'accent': c.accent,
          'error': c.error,
          'success': c.success,
          'warning': c.warning,
          'icon': c.icon,
        };
        for (final fg in textPairs.entries) {
          test('${fg.key} on ${bg.key} ≥ $textAA', () {
            expect(contrast(fg.value, bg.value), greaterThanOrEqualTo(textAA));
          });
        }
        test('border on ${bg.key} ≥ $uiAA (non-text UI)', () {
          // surfaceMuted is only used for filled inputs with no border.
          if (bg.key == 'surfaceMuted') return;
          expect(contrast(c.border, bg.value), greaterThanOrEqualTo(uiAA));
        });
        test('accentDecorative on ${bg.key} ≥ 2.5 (ornament only)', () {
          expect(
            contrast(c.accentDecorative, bg.value),
            greaterThanOrEqualTo(2.5),
          );
        });
      }

      test('onPrimary on primary ≥ $textAA', () {
        expect(
          contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(textAA),
        );
      });
      for (final (label, fg) in [
        ('onHero', c.onHero),
        ('onHeroMuted', c.onHeroMuted),
        ('heroAccent', c.heroAccent),
      ]) {
        test('$label on hero ≥ $textAA', () {
          expect(contrast(fg, c.hero), greaterThanOrEqualTo(textAA));
        });
      }
      test('accentDecorative on selected ≥ 2.5 (badge outline)', () {
        expect(
          contrast(c.accentDecorative, c.selected),
          greaterThanOrEqualTo(2.5),
        );
      });
      test('onSelected on selected ≥ $textAA', () {
        expect(
          contrast(c.onSelected, c.selected),
          greaterThanOrEqualTo(textAA),
        );
      });
      test('primary on selected ≥ $uiAA', () {
        expect(
          contrast(scheme.primary, c.selected),
          greaterThanOrEqualTo(uiAA),
        );
      });
    });
  }
}
