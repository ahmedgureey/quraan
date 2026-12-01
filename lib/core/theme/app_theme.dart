import 'package:flutter/material.dart';

/// PLACEHOLDER theme for Phase 2 setup only.
///
/// The real design system (colour tokens, Arabic/Latin typography, bundled
/// fonts per D-13) is defined in Phase 4. Do not build on these values.
abstract final class AppTheme {
  static const Color _placeholderSeed = Color(0xFF2E6B5A);

  static ThemeData light() =>
      ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _placeholderSeed));

  static ThemeData dark() => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _placeholderSeed,
      brightness: Brightness.dark,
    ),
  );
}
