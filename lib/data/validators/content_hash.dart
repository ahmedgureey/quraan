import 'dart:convert';

/// Fingerprint of a Surah file's *reviewable content* (CONTENT_VERIFICATION_
/// WORKFLOW.md §6). A scholar's approval records this value; any later edit
/// to the text, verse numbers, references, classification or item list
/// changes it, and the validator then reports `APPROVAL_INVALIDATED`.
///
/// Excluded (they record the review, they are not the reviewed content):
/// the top-level `verification` object, `contentVersion`, `contentStatus`,
/// each teaching's `verification` object and each reference's `status`.
///
/// Algorithm: FNV-1a 64-bit over the UTF-8 bytes of canonical JSON (object
/// keys sorted, no whitespace). This detects accidental or unrecorded
/// changes; it is not a security signature. Pure Dart and exact on every
/// platform (two 32-bit halves, so no 64-bit integer overflow on the web).
String contentHash(Map<String, Object?> surahJson) {
  final canonical = jsonEncode(_canonical(_reviewable(surahJson)));
  return 'fnv1a64:${_fnv1a64(utf8.encode(canonical))}';
}

/// Fingerprint of the *canonical* (Arabic) content only: like [contentHash],
/// but every localized text keeps only its `ar` value. Translations record
/// it as `sourceHash` (DATA_MODEL.md §5.1); a Somali or English edit does
/// not change it, an Arabic edit or any change to verses, references,
/// classification or the item list does. The file format version
/// (`schemaVersion`) is not part of it.
String canonicalHash(Map<String, Object?> surahJson) {
  final reviewable = _reviewable(surahJson)..remove('schemaVersion');
  final canonical = jsonEncode(_canonical(_arabicOnly(reviewable)));
  return 'fnv1a64:${_fnv1a64(utf8.encode(canonical))}';
}

const _languageKeys = {'so', 'ar', 'en'};

Object? _arabicOnly(Object? node) => switch (node) {
  final Map<String, Object?> m
      when m.isNotEmpty && _languageKeys.containsAll(m.keys) =>
    {'ar': m['ar']},
  final Map<String, Object?> m => {
    for (final e in m.entries) e.key: _arabicOnly(e.value),
  },
  final List<Object?> l => [for (final v in l) _arabicOnly(v)],
  _ => node,
};

Map<String, Object?> _reviewable(Map<String, Object?> surah) {
  Object? strip(Object? node, {required bool inReference}) => switch (node) {
    final Map<String, Object?> m => {
      for (final e in m.entries)
        if (!(inReference && e.key == 'status') && e.key != 'verification')
          e.key: strip(e.value, inReference: e.key == 'references'),
    },
    final List<Object?> l => [
      for (final v in l) strip(v, inReference: inReference),
    ],
    _ => node,
  };

  final copy = {
    for (final e in surah.entries)
      if (!const {
        'verification',
        'contentVersion',
        'contentStatus',
      }.contains(e.key))
        e.key: e.value,
  };
  return strip(copy, inReference: false)! as Map<String, Object?>;
}

Object? _canonical(Object? node) => switch (node) {
  final Map<String, Object?> m => {
    for (final k in m.keys.toList()..sort()) k: _canonical(m[k]),
  },
  final List<Object?> l => [for (final v in l) _canonical(v)],
  _ => node,
};

/// Fingerprint of any text (backup files): finds damage, proves nothing
/// about who wrote it.
String textHash(String text) => 'fnv1a64:${_fnv1a64(utf8.encode(text))}';

String _fnv1a64(List<int> bytes) {
  const two32 = 0x100000000;
  // Offset basis 0xcbf29ce484222325; prime 0x100000001b3 = 2^40 + 0x1b3.
  var hi = 0xcbf29ce4;
  var lo = 0x84222325;
  for (final b in bytes) {
    lo ^= b;
    final loProduct = lo * 0x1b3; // < 2^41: exact
    final carry = loProduct ~/ two32;
    // hi * 0x1b3 + lo * 2^8 (the 2^40 term lands 8 bits into hi) + carry.
    hi = (hi * 0x1b3 + lo * 0x100 + carry) % two32;
    lo = loProduct % two32;
  }
  String hex(int v) => v.toRadixString(16).padLeft(8, '0');
  return '${hex(hi)}${hex(lo)}';
}
