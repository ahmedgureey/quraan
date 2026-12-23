import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the Material 3 themes from design tokens (see DESIGN_SYSTEM.md).
/// Themes depend on the language because Arabic uses different fonts.
abstract final class AppTheme {
  // Built once per language and brightness (6 at most), then reused.
  // A new but identical ThemeData does not compare equal, so MaterialApp's
  // AnimatedTheme would animate a "change" and rebuild the whole app for
  // ~40 frames on every settings change, even a text-size step
  // (PERFORMANCE_AUDIT_REPORT.md P1).
  static final Map<(Brightness, AppLanguage), ThemeData> _cache = {};

  static ThemeData light(AppLanguage language) =>
      _cache[(Brightness.light, language)] ??= _build(
        Brightness.light,
        language,
      );

  static ThemeData dark(AppLanguage language) =>
      _cache[(Brightness.dark, language)] ??= _build(Brightness.dark, language);

  static ThemeData _build(Brightness brightness, AppLanguage language) {
    final isLight = brightness == Brightness.light;
    final colors = isLight ? AppColors.light : AppColors.dark;
    final scheme = isLight ? _lightScheme : _darkScheme;
    final type = AppTypography.build(
      language,
      colors.textPrimary,
      colors.textSecondary,
    );
    final textTheme = type.toTextTheme();

    const shapeMd = RoundedRectangleBorder(borderRadius: AppRadius.mdAll);
    const buttonPadding = EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    );
    const buttonMinSize = Size(64, AppLayout.minTouchTarget);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      textTheme: textTheme,
      fontFamily: type.body.fontFamily,
      fontFamilyFallback: type.body.fontFamilyFallback,
      extensions: [colors, type],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: AppBorderWidth.hairline,
        space: AppSpacing.lg,
      ),
      iconTheme: IconThemeData(color: colors.icon, size: AppIconSize.lg),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.none,
        centerTitle: false,
        titleTextStyle: type.pageTitle.copyWith(
          fontSize: type.pageTitle.fontSize! - 2,
        ),
        iconTheme: IconThemeData(color: colors.icon),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: shapeMd,
          textStyle: type.button,
          disabledBackgroundColor: colors.disabled.withValues(alpha: 0.24),
          disabledForegroundColor: colors.disabled,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: shapeMd,
          textStyle: type.button,
          foregroundColor: scheme.primary,
          backgroundColor: colors.surface,
          side: BorderSide(color: colors.border),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, AppLayout.minTouchTarget),
          shape: shapeMd,
          textStyle: type.button,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppLayout.minTouchTarget),
          foregroundColor: colors.icon,
        ),
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: AppSpacing.sm,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
        ),
        iconColor: colors.icon,
        textColor: colors.textPrimary,
        selectedColor: scheme.primary,
        selectedTileColor: colors.selected,
        shape: shapeMd,
        titleTextStyle: type.rowTitle,
        subtitleTextStyle: type.supporting,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: type.supporting,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: scheme.primary,
            width: AppBorderWidth.focus,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, AppLayout.minTouchTarget),
          textStyle: type.label,
          side: BorderSide(color: colors.border),
          selectedBackgroundColor: colors.selected,
          selectedForegroundColor: colors.onSelected,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: colors.divider,
        thumbColor: scheme.primary,
        valueIndicatorTextStyle: type.label.copyWith(color: scheme.onPrimary),
      ),
      // The selected tab is a filled pill: shape as well as colour.
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: colors.selected,
          borderRadius: AppRadius.pillAll,
        ),
        splashBorderRadius: AppRadius.pillAll,
        labelColor: colors.onSelected,
        unselectedLabelColor: colors.textSecondary,
        labelStyle: type.button,
        unselectedLabelStyle: type.button,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.overlay,
        textStyle: type.rowTitle,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: colors.divider),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.overlay,
        // The edge separates the sheet from the page it lies on.
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          side: BorderSide(color: colors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.overlay,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        titleTextStyle: type.sectionHeading,
        contentTextStyle: type.body.copyWith(fontSize: type.body.fontSize! - 1),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shapeMd,
        contentTextStyle: type.supporting.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: colors.divider,
      ),
      focusColor: scheme.primary.withValues(alpha: 0.12),
    );
  }

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.lightPrimary,
    onPrimary: AppPalette.lightOnPrimary,
    primaryContainer: AppPalette.lightPrimaryContainer,
    onPrimaryContainer: AppPalette.lightOnPrimaryContainer,
    secondary: AppPalette.lightSecondary,
    onSecondary: AppPalette.lightOnPrimary,
    secondaryContainer: AppPalette.lightSecondaryContainer,
    onSecondaryContainer: AppPalette.lightOnSecondaryContainer,
    tertiary: AppPalette.lightAccent,
    onTertiary: AppPalette.lightOnPrimary,
    error: AppPalette.lightError,
    onError: AppPalette.lightOnPrimary,
    surface: AppPalette.lightBackground,
    onSurface: AppPalette.lightTextPrimary,
    onSurfaceVariant: AppPalette.lightTextSecondary,
    surfaceContainerLowest: AppPalette.lightSurface,
    surfaceContainerLow: AppPalette.lightSurface,
    surfaceContainer: AppPalette.lightSurfaceMuted,
    surfaceContainerHigh: AppPalette.lightSurfaceMuted,
    surfaceContainerHighest: AppPalette.lightSurfaceMuted,
    outline: AppPalette.lightBorder,
    outlineVariant: AppPalette.lightDivider,
    inverseSurface: AppPalette.lightTextPrimary,
    onInverseSurface: AppPalette.lightBackground,
    inversePrimary: AppPalette.darkPrimary,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0x00000000),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.darkPrimary,
    onPrimary: AppPalette.darkOnPrimary,
    primaryContainer: AppPalette.darkPrimaryContainer,
    onPrimaryContainer: AppPalette.darkOnPrimaryContainer,
    secondary: AppPalette.darkSecondary,
    onSecondary: AppPalette.darkOnPrimary,
    secondaryContainer: AppPalette.darkSecondaryContainer,
    onSecondaryContainer: AppPalette.darkOnSecondaryContainer,
    tertiary: AppPalette.darkAccent,
    onTertiary: AppPalette.darkBackground,
    error: AppPalette.darkError,
    onError: AppPalette.darkBackground,
    surface: AppPalette.darkBackground,
    onSurface: AppPalette.darkTextPrimary,
    onSurfaceVariant: AppPalette.darkTextSecondary,
    surfaceContainerLowest: AppPalette.darkBackground,
    surfaceContainerLow: AppPalette.darkSurface,
    surfaceContainer: AppPalette.darkSurface,
    surfaceContainerHigh: AppPalette.darkSurfaceMuted,
    surfaceContainerHighest: AppPalette.darkSurfaceMuted,
    outline: AppPalette.darkBorder,
    outlineVariant: AppPalette.darkDivider,
    inverseSurface: AppPalette.darkTextPrimary,
    onInverseSurface: AppPalette.darkBackground,
    inversePrimary: AppPalette.lightPrimary,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0x00000000),
  );
}

/// Shorthand access to the app's theme extensions.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  /// The theme's text styles, or inside reading content the reader's version
  /// of them (line height, Arabic font).
  AppTypography get typography =>
      ReadingTypography.maybeOf(this) ??
      Theme.of(this).extension<AppTypography>()!;
}
