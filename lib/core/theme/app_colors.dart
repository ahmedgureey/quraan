import 'package:flutter/material.dart';

/// Raw palette values. Screens must never use these directly: use
/// `Theme.of(context).colorScheme` or `context.colors` (semantic tokens).
/// Contrast ratios are verified by test/unit/color_contrast_test.dart.
abstract final class AppPalette {
  // Light
  static const Color lightBackground = Color(0xFFF8F6F0); // warm off-white
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFEFECE3);
  static const Color lightPrimary = Color(0xFF0E5A48); // deep emerald
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFD6E9E0);
  static const Color lightOnPrimaryContainer = Color(0xFF073D30);
  static const Color lightSecondary = Color(0xFF55705F); // muted sage
  static const Color lightSecondaryContainer = Color(0xFFE2EAE4);
  static const Color lightOnSecondaryContainer = Color(0xFF203329);
  static const Color lightAccent = Color(0xFF7F5F18); // warm gold, text-safe
  static const Color lightAccentDecorative = Color(0xFFA3802F);
  static const Color lightTextPrimary = Color(0xFF1B2420);
  static const Color lightTextSecondary = Color(0xFF4F5B55);
  static const Color lightBorder = Color(0xFF7F8A83);
  static const Color lightDivider = Color(0xFFE3DED2);
  static const Color lightIcon = Color(0xFF3A4741);
  static const Color lightDisabled = Color(0xFF8C948F);
  static const Color lightSuccess = Color(0xFF26703F);
  static const Color lightWarning = Color(0xFF8A5A00);
  static const Color lightError = Color(0xFFB3261E);
  static const Color lightHero = Color(0xFF0E5A48);
  static const Color lightOnHero = Color(0xFFFFFFFF);
  static const Color lightOnHeroMuted = Color(0xFFCFE5DC);
  static const Color lightHeroAccent = Color(0xFFE3C67C);

  // Dark
  static const Color darkBackground = Color(0xFF0E1512); // deep charcoal green
  static const Color darkSurface = Color(0xFF141D19);
  static const Color darkSurfaceMuted = Color(0xFF1B2621);
  static const Color darkPrimary = Color(0xFF7DD3B4);
  static const Color darkOnPrimary = Color(0xFF00382A);
  static const Color darkPrimaryContainer = Color(0xFF134A3C);
  static const Color darkOnPrimaryContainer = Color(0xFFC2ECDC);
  static const Color darkSecondary = Color(0xFFA3BEAE);
  static const Color darkSecondaryContainer = Color(0xFF26372E);
  static const Color darkOnSecondaryContainer = Color(0xFFD3E5DA);
  static const Color darkAccent = Color(0xFFD8B565);
  static const Color darkAccentDecorative = Color(0xFFC9A653);
  static const Color darkTextPrimary = Color(0xFFE6EBE8);
  static const Color darkTextSecondary = Color(0xFFA9B4AE);
  static const Color darkBorder = Color(0xFF6E7C75);
  static const Color darkDivider = Color(0xFF26322C);
  static const Color darkIcon = Color(0xFFC3CCC7);
  static const Color darkDisabled = Color(0xFF68736D);
  static const Color darkSuccess = Color(0xFF7FD4A0);
  static const Color darkWarning = Color(0xFFE6B85C);
  static const Color darkError = Color(0xFFF2B8B5);
  // Deep, not bright: a large panel must not glare at night.
  static const Color darkHero = Color(0xFF143C31);
  static const Color darkOnHero = Color(0xFFE9F3EE);
  static const Color darkOnHeroMuted = Color(0xFFB4CDC2);
  static const Color darkHeroAccent = Color(0xFFD8B565);
}

/// Semantic colour tokens not covered by [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentDecorative,
    required this.border,
    required this.divider,
    required this.icon,
    required this.selected,
    required this.onSelected,
    required this.disabled,
    required this.success,
    required this.warning,
    required this.error,
    required this.hero,
    required this.onHero,
    required this.onHeroMuted,
    required this.heroAccent,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;

  /// Warm gold for small text/icons (meets 4.5:1 on background and surface).
  final Color accent;

  /// Gold for non-text ornament only (e.g. Surah number frame).
  final Color accentDecorative;

  /// Outlines of interactive controls (≥ 3:1 against background).
  final Color border;

  /// Decorative separators (no contrast requirement).
  final Color divider;
  final Color icon;
  final Color selected;
  final Color onSelected;
  final Color disabled;
  final Color success;
  final Color warning;
  final Color error;

  /// Emerald panel behind the one main item of a screen (HeroPanel).
  final Color hero;
  final Color onHero;

  /// Secondary text on [hero] (meets 4.5:1).
  final Color onHeroMuted;

  /// Gold for the star ornament on [hero].
  final Color heroAccent;

  static const AppColors light = AppColors(
    background: AppPalette.lightBackground,
    surface: AppPalette.lightSurface,
    surfaceMuted: AppPalette.lightSurfaceMuted,
    textPrimary: AppPalette.lightTextPrimary,
    textSecondary: AppPalette.lightTextSecondary,
    accent: AppPalette.lightAccent,
    accentDecorative: AppPalette.lightAccentDecorative,
    border: AppPalette.lightBorder,
    divider: AppPalette.lightDivider,
    icon: AppPalette.lightIcon,
    selected: AppPalette.lightPrimaryContainer,
    onSelected: AppPalette.lightOnPrimaryContainer,
    disabled: AppPalette.lightDisabled,
    success: AppPalette.lightSuccess,
    warning: AppPalette.lightWarning,
    error: AppPalette.lightError,
    hero: AppPalette.lightHero,
    onHero: AppPalette.lightOnHero,
    onHeroMuted: AppPalette.lightOnHeroMuted,
    heroAccent: AppPalette.lightHeroAccent,
  );

  static const AppColors dark = AppColors(
    background: AppPalette.darkBackground,
    surface: AppPalette.darkSurface,
    surfaceMuted: AppPalette.darkSurfaceMuted,
    textPrimary: AppPalette.darkTextPrimary,
    textSecondary: AppPalette.darkTextSecondary,
    accent: AppPalette.darkAccent,
    accentDecorative: AppPalette.darkAccentDecorative,
    border: AppPalette.darkBorder,
    divider: AppPalette.darkDivider,
    icon: AppPalette.darkIcon,
    selected: AppPalette.darkPrimaryContainer,
    onSelected: AppPalette.darkOnPrimaryContainer,
    disabled: AppPalette.darkDisabled,
    success: AppPalette.darkSuccess,
    warning: AppPalette.darkWarning,
    error: AppPalette.darkError,
    hero: AppPalette.darkHero,
    onHero: AppPalette.darkOnHero,
    onHeroMuted: AppPalette.darkOnHeroMuted,
    heroAccent: AppPalette.darkHeroAccent,
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? accentDecorative,
    Color? border,
    Color? divider,
    Color? icon,
    Color? selected,
    Color? onSelected,
    Color? disabled,
    Color? success,
    Color? warning,
    Color? error,
    Color? hero,
    Color? onHero,
    Color? onHeroMuted,
    Color? heroAccent,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      accentDecorative: accentDecorative ?? this.accentDecorative,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      icon: icon ?? this.icon,
      selected: selected ?? this.selected,
      onSelected: onSelected ?? this.onSelected,
      disabled: disabled ?? this.disabled,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      hero: hero ?? this.hero,
      onHero: onHero ?? this.onHero,
      onHeroMuted: onHeroMuted ?? this.onHeroMuted,
      heroAccent: heroAccent ?? this.heroAccent,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceMuted: c(surfaceMuted, other.surfaceMuted),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      accent: c(accent, other.accent),
      accentDecorative: c(accentDecorative, other.accentDecorative),
      border: c(border, other.border),
      divider: c(divider, other.divider),
      icon: c(icon, other.icon),
      selected: c(selected, other.selected),
      onSelected: c(onSelected, other.onSelected),
      disabled: c(disabled, other.disabled),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      error: c(error, other.error),
      hero: c(hero, other.hero),
      onHero: c(onHero, other.onHero),
      onHeroMuted: c(onHeroMuted, other.onHeroMuted),
      heroAccent: c(heroAccent, other.heroAccent),
    );
  }
}
