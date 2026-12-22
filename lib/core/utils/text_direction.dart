import 'dart:ui' show TextDirection;

import 'package:intl/intl.dart' show Bidi;

/// Direction for text the reader wrote: Arabic text runs right to left also
/// in the Somali or English app, and the other way round. Text without
/// letters follows [fallback], the direction of the app.
TextDirection directionOfText(String text, TextDirection fallback) {
  if (Bidi.startsWithRtl(text)) return TextDirection.rtl;
  if (Bidi.startsWithLtr(text)) return TextDirection.ltr;
  return fallback;
}
