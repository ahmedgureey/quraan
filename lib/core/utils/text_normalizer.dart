/// Basic search normalisation (Phase 4). The full normaliser (REQUIREMENTS.md
/// FR-Q2) is completed in the search phase.
///
/// - lower-cases Latin text
/// - removes Arabic diacritics (tashkeel) and tatweel
/// - unifies alif/hamza forms, tā' marbūṭa → hā', alif maqṣūra → yā'
/// - converts Eastern Arabic digits to Western digits
/// - drops spaces, hyphens, apostrophes and other punctuation
String normalizeForSearch(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    // Arabic diacritics U+064B–U+065F, superscript alif U+0670, tatweel U+0640.
    if ((rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        rune == 0x0640) {
      continue;
    }
    // Eastern Arabic-Indic digits ٠–٩ → 0–9.
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660);
      continue;
    }
    final mapped = switch (rune) {
      0x0623 || 0x0625 || 0x0622 || 0x0671 => 0x0627, // أ إ آ ٱ → ا
      0x0629 => 0x0647, // ة → ه
      0x0649 => 0x064A, // ى → ي
      _ => rune,
    };
    final isLetterOrDigit =
        (mapped >= 0x30 && mapped <= 0x39) ||
        (mapped >= 0x61 && mapped <= 0x7A) ||
        (mapped >= 0x0620 && mapped <= 0x064A) ||
        mapped > 0x7F && (mapped < 0x0600 || mapped > 0x06FF);
    if (isLetterOrDigit) buffer.writeCharCode(mapped);
  }
  return buffer.toString();
}
