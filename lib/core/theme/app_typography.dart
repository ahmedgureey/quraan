import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Bundled font families (assets/fonts, SIL OFL 1.1). No runtime downloads.
abstract final class AppFonts {
  /// Somali and English UI and reading text.
  static const String latin = 'Inter';

  /// Arabic interface text (labels, titles, buttons).
  static const String arabicUi = 'NotoSansArabic';

  /// Arabic long-form reading text and Arabic Surah names.
  static const String arabicReading = 'NotoNaskhArabic';
}

/// Semantic text styles for the app. Built per language, because Arabic
/// needs different families, a slightly larger size and taller line height.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.pageTitle,
    required this.sectionHeading,
    required this.surahName,
    required this.surahNameArabic,
    required this.surahTitleArabic,
    required this.rowTitle,
    required this.body,
    required this.teaching,
    required this.teachingTitle,
    required this.supporting,
    required this.reference,
    required this.label,
    required this.button,
    required this.number,
  });

  final TextStyle pageTitle;
  final TextStyle sectionHeading;

  /// Surah name in the current UI language (list rows, headers).
  final TextStyle surahName;

  /// Arabic Surah name, always Naskh, in any UI language.
  final TextStyle surahNameArabic;

  /// Arabic Surah name under the title of the Surah Details header.
  final TextStyle surahTitleArabic;

  /// Title of a tappable row (settings rows, app-bar titles): medium weight,
  /// so it does not compete with Surah names and section headings.
  final TextStyle rowTitle;

  /// Long-form reading paragraphs (overview).
  final TextStyle body;

  /// Numbered command/prohibition text.
  final TextStyle teaching;

  /// Title line of a command or prohibition, in the reading font.
  final TextStyle teachingTitle;

  /// Secondary descriptions, metadata, hints.
  final TextStyle supporting;

  /// Verse numbers and source names.
  final TextStyle reference;

  /// Small labels (badges, counts, section tags).
  final TextStyle label;
  final TextStyle button;

  /// Tabular numerals in Surah number badges and teaching indices.
  final TextStyle number;

  factory AppTypography.build(
    AppLanguage language,
    Color primary,
    Color secondary,
  ) {
    final isArabic = language == AppLanguage.ar;
    final uiFamily = isArabic ? AppFonts.arabicUi : AppFonts.latin;
    final readingFamily = isArabic ? AppFonts.arabicReading : AppFonts.latin;
    // Arabic glyphs look smaller at the same size and need taller lines.
    final double sizeBoost = isArabic ? 1 : 0;
    final double lineBoost = isArabic ? 0.25 : 0;
    final fallback = isArabic
        ? const [AppFonts.latin]
        : const [AppFonts.arabicUi];

    TextStyle ui(
      double size,
      FontWeight weight,
      double height, {
      Color? color,
    }) => TextStyle(
      fontFamily: uiFamily,
      fontFamilyFallback: fallback,
      fontSize: size + sizeBoost,
      fontWeight: weight,
      height: height + lineBoost,
      color: color ?? primary,
    );

    TextStyle reading(double size, double height) => TextStyle(
      fontFamily: readingFamily,
      fontFamilyFallback: fallback,
      // Naskh reads best a step larger than the Latin body size.
      fontSize: size + (isArabic ? 2 : 0),
      fontWeight: FontWeight.w400,
      height: height + (isArabic ? 0.3 : 0),
      color: primary,
    );

    TextStyle arabicName(double size) => TextStyle(
      fontFamily: AppFonts.arabicReading,
      fontFamilyFallback: const [AppFonts.arabicUi],
      fontSize: size,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: primary,
    );

    final teaching = reading(17, 1.55);
    return AppTypography(
      pageTitle: ui(24, FontWeight.w600, 1.25),
      sectionHeading: ui(19, FontWeight.w600, 1.3),
      surahName: ui(17, FontWeight.w600, 1.3),
      surahNameArabic: arabicName(20),
      surahTitleArabic: arabicName(26),
      rowTitle: ui(17, FontWeight.w500, 1.3),
      body: reading(17, 1.6),
      teaching: teaching,
      teachingTitle: teaching.copyWith(fontWeight: FontWeight.w600),
      supporting: ui(14, FontWeight.w400, 1.45, color: secondary),
      reference: ui(13, FontWeight.w500, 1.35, color: secondary),
      label: ui(13, FontWeight.w500, 1.3),
      button: ui(15, FontWeight.w600, 1.2),
      number: TextStyle(
        fontFamily: AppFonts.latin,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1,
        color: primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  /// These styles with the reader's choices for reading content: [font] for
  /// Arabic text and [lineHeight] times the designed line height. Interface
  /// styles (labels, buttons, badges) stay as designed.
  AppTypography forReading(ArabicFont font, double lineHeight) {
    if (font == ArabicFont.naskh && lineHeight == 1) return this;
    TextStyle arabic(TextStyle s) => s.fontFamily != AppFonts.arabicReading
        ? s
        : s.copyWith(
            fontFamily: font.family,
            fontSize: s.fontSize! * font.sizeFactor,
            // A character missing from the chosen font comes from Naskh.
            fontFamilyFallback: [
              AppFonts.arabicReading,
              ...?s.fontFamilyFallback,
            ],
          );
    TextStyle text(TextStyle s) {
      final styled = arabic(s);
      return styled.copyWith(height: styled.height! * lineHeight);
    }

    return copyWith(
      body: text(body),
      teaching: text(teaching),
      teachingTitle: text(teachingTitle),
      surahNameArabic: arabic(surahNameArabic),
      surahTitleArabic: arabic(surahTitleArabic),
    );
  }

  /// Maps semantic styles onto Material's [TextTheme] so stock widgets match.
  TextTheme toTextTheme() => TextTheme(
    headlineSmall: pageTitle,
    titleLarge: pageTitle,
    titleMedium: sectionHeading,
    titleSmall: surahName,
    bodyLarge: body,
    bodyMedium: supporting.copyWith(color: body.color),
    bodySmall: supporting,
    labelLarge: button,
    labelMedium: label,
    labelSmall: reference,
  );

  @override
  AppTypography copyWith({
    TextStyle? pageTitle,
    TextStyle? sectionHeading,
    TextStyle? surahName,
    TextStyle? surahNameArabic,
    TextStyle? surahTitleArabic,
    TextStyle? rowTitle,
    TextStyle? body,
    TextStyle? teaching,
    TextStyle? teachingTitle,
    TextStyle? supporting,
    TextStyle? reference,
    TextStyle? label,
    TextStyle? button,
    TextStyle? number,
  }) {
    return AppTypography(
      pageTitle: pageTitle ?? this.pageTitle,
      sectionHeading: sectionHeading ?? this.sectionHeading,
      surahName: surahName ?? this.surahName,
      surahNameArabic: surahNameArabic ?? this.surahNameArabic,
      surahTitleArabic: surahTitleArabic ?? this.surahTitleArabic,
      rowTitle: rowTitle ?? this.rowTitle,
      body: body ?? this.body,
      teaching: teaching ?? this.teaching,
      teachingTitle: teachingTitle ?? this.teachingTitle,
      supporting: supporting ?? this.supporting,
      reference: reference ?? this.reference,
      label: label ?? this.label,
      button: button ?? this.button,
      number: number ?? this.number,
    );
  }

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    TextStyle s(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return AppTypography(
      pageTitle: s(pageTitle, other.pageTitle),
      sectionHeading: s(sectionHeading, other.sectionHeading),
      surahName: s(surahName, other.surahName),
      surahNameArabic: s(surahNameArabic, other.surahNameArabic),
      surahTitleArabic: s(surahTitleArabic, other.surahTitleArabic),
      rowTitle: s(rowTitle, other.rowTitle),
      body: s(body, other.body),
      teaching: s(teaching, other.teaching),
      teachingTitle: s(teachingTitle, other.teachingTitle),
      supporting: s(supporting, other.supporting),
      reference: s(reference, other.reference),
      label: s(label, other.label),
      button: s(button, other.button),
      number: s(number, other.number),
    );
  }
}

/// Replaces the theme's styles below it (`context.typography`) with the
/// reader's version, without building a second `ThemeData`.
class ReadingTypography extends InheritedWidget {
  const ReadingTypography({
    super.key,
    required this.typography,
    required super.child,
  });

  final AppTypography typography;

  static AppTypography? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ReadingTypography>()
      ?.typography;

  @override
  bool updateShouldNotify(ReadingTypography oldWidget) =>
      typography != oldWidget.typography;
}
