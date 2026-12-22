/// Search normalisation for Surah names and numbers (Phase 15).
///
/// - lower-cases Latin text and folds common Latin accents (ā → a)
/// - removes Arabic diacritics (tashkeel), superscript alif and tatweel
/// - unifies alif/hamza forms (أ إ آ ٱ → ا, ؤ → و, ئ → ي, lone ء dropped),
///   tā' marbūṭa → hā', alif maqṣūra → yā'
/// - converts Eastern Arabic digits to Western digits
/// - drops spaces, hyphens, apostrophes (incl. ʼ ʿ ' ') and punctuation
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
    // Extended Arabic-Indic digits ۰–۹ (Persian/Urdu keyboards) → 0–9
    // (Phase 22, BUG-04).
    if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0);
      continue;
    }
    final mapped = switch (rune) {
      0x0623 || 0x0625 || 0x0622 || 0x0671 => 0x0627, // أ إ آ ٱ → ا
      0x0624 => 0x0648, // ؤ → و
      0x0626 => 0x064A, // ئ → ي
      0x0629 => 0x0647, // ة → ه
      0x0649 => 0x064A, // ى → ي
      _ => _latinFold[rune] ?? rune,
    };
    if (mapped == 0x0621) continue; // lone hamza ء: often omitted when typing
    final isLetterOrDigit =
        (mapped >= 0x30 && mapped <= 0x39) ||
        (mapped >= 0x61 && mapped <= 0x7A) ||
        (mapped >= 0x0620 && mapped <= 0x064A) ||
        mapped > 0x7F &&
            (mapped < 0x0600 || mapped > 0x06FF) &&
            !_ignoredMarks.contains(mapped);
    if (isLetterOrDigit) buffer.writeCharCode(mapped);
  }
  return buffer.toString();
}

/// Apostrophe-like marks used in transliterations (ʼ ʿ ʾ ' ' ´ `).
const Set<int> _ignoredMarks = {
  0x02BC,
  0x02BF,
  0x02BE,
  0x2018,
  0x2019,
  0x00B4,
  0x0060,
};

/// Lower-case Latin letters with accents found in transliterations.
const Map<int, int> _latinFold = {
  0xE0: 0x61, 0xE1: 0x61, 0xE2: 0x61, 0xE4: 0x61, 0x101: 0x61, // à á â ä ā
  0xE8: 0x65, 0xE9: 0x65, 0xEA: 0x65, 0xEB: 0x65, 0x113: 0x65, // è é ê ë ē
  0xEC: 0x69, 0xED: 0x69, 0xEE: 0x69, 0xEF: 0x69, 0x12B: 0x69, // ì í î ï ī
  0xF2: 0x6F, 0xF3: 0x6F, 0xF4: 0x6F, 0xF6: 0x6F, 0x14D: 0x6F, // ò ó ô ö ō
  0xF9: 0x75, 0xFA: 0x75, 0xFB: 0x75, 0xFC: 0x75, 0x16B: 0x75, // ù ú û ü ū
  0x1E25: 0x68,
  0x1E63: 0x73,
  0x1E0D: 0x64,
  0x1E6D: 0x74,
  0x1E93: 0x7A, // ḥ ṣ ḍ ṭ ẓ
};

/// A looser Latin key so Somali and English spellings of the same name meet:
/// doubled vowels collapse (aa → a), Somali x → h and c (ʿayn) is dropped,
/// e.g. "Aali-Cimraan" and "Ali 'Imran" both contain "imran". Input must
/// already be [normalizeForSearch]ed. Arabic text is returned unchanged.
String looseLatinKey(String normalized) {
  final b = StringBuffer();
  int? previous;
  for (final rune in normalized.runes) {
    var r = rune;
    if (r == 0x63) continue; // c
    if (r == 0x78) r = 0x68; // x → h
    final isVowel =
        r == 0x61 || r == 0x65 || r == 0x69 || r == 0x6F || r == 0x75;
    if (isVowel && r == previous) continue;
    b.writeCharCode(r);
    previous = r;
  }
  return b.toString();
}
