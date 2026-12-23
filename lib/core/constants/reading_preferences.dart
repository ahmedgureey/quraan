import 'package:flutter/foundation.dart';

/// Line-height steps for reading text, multiplied with the design's own line
/// height (which is already taller for Arabic).
const List<double> kLineHeightSteps = [0.9, 1.0, 1.15, 1.3, 1.5];

/// Bundled fonts for Arabic reading text (ARABIC_FONT_AUDIT.md). All are
/// SIL OFL 1.1 and load from assets, never from the network.
enum ArabicFont {
  naskh('NotoNaskhArabic', 'Noto Naskh Arabic'),
  amiri('Amiri', 'Amiri', sizeFactor: 1.08),
  scheherazade('ScheherazadeNew', 'Scheherazade New', sizeFactor: 1.12),
  sans('NotoSansArabic', 'Noto Sans Arabic', sizeFactor: 0.94);

  const ArabicFont(this.family, this.displayName, {this.sizeFactor = 1});

  /// Family name in pubspec.yaml.
  final String family;

  /// The font's own name; a proper noun, so never translated.
  final String displayName;

  /// Evens out how large the letters look at the same nominal size.
  final double sizeFactor;

  /// Neutral words with vowel marks that show each font's character. Not a
  /// verse: "Arabic calligraphy".
  static const String sample = 'الخَطُّ العَرَبِيُّ';
}

/// Widest line of reading content, with the page gutter that goes with it.
enum ReadingWidth { narrow, standard, wide }

/// How Surah content is shown while reading (Phase 25). The text size is
/// older and lives next to this in `AppSettings`.
@immutable
final class ReadingPreferences {
  const ReadingPreferences({
    this.arabicFont = ArabicFont.naskh,
    this.lineHeight = 1.0,
    this.width = ReadingWidth.standard,
    this.focusMode = false,
    this.keepAwake = false,
  });

  final ArabicFont arabicFont;

  /// One of [kLineHeightSteps].
  final double lineHeight;
  final ReadingWidth width;

  /// Hides everything around the Surah that is not needed to read it.
  final bool focusMode;

  /// Keeps the screen on while a Surah is open.
  final bool keepAwake;

  ReadingPreferences copyWith({
    ArabicFont? arabicFont,
    double? lineHeight,
    ReadingWidth? width,
    bool? focusMode,
    bool? keepAwake,
  }) => ReadingPreferences(
    arabicFont: arabicFont ?? this.arabicFont,
    lineHeight: lineHeight ?? this.lineHeight,
    width: width ?? this.width,
    focusMode: focusMode ?? this.focusMode,
    keepAwake: keepAwake ?? this.keepAwake,
  );

  @override
  bool operator ==(Object other) =>
      other is ReadingPreferences &&
      other.arabicFont == arabicFont &&
      other.lineHeight == lineHeight &&
      other.width == width &&
      other.focusMode == focusMode &&
      other.keepAwake == keepAwake;

  @override
  int get hashCode =>
      Object.hash(arabicFont, lineHeight, width, focusMode, keepAwake);
}
