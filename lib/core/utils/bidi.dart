import 'dart:ui';

/// Keeps [value] (such as `12.4 km`) in its own reading order inside text of
/// the other direction.
String isolate(String value) => '\u2068$value\u2069';

/// The direction in which [text] is written, taken from its first letter, or
/// null when it has none. For what people and the server wrote, which may be
/// in another language than the app.
TextDirection? textDirectionOf(String text) {
  for (final rune in text.runes) {
    if ((rune >= 0x590 && rune <= 0x8FF && !_isArabicDigitOrMark(rune)) ||
        (rune >= 0xFB1D && rune <= 0xFEFC)) {
      return TextDirection.rtl;
    }
    if ((rune >= 0x41 && rune <= 0x5A) ||
        (rune >= 0x61 && rune <= 0x7A) ||
        (rune >= 0xC0 && rune <= 0x24F)) {
      return TextDirection.ltr;
    }
  }
  return null;
}

bool _isArabicDigitOrMark(int rune) =>
    (rune >= 0x660 && rune <= 0x66C) ||
    (rune >= 0x6F0 && rune <= 0x6F9) ||
    rune == 0x60C ||
    rune == 0x61B ||
    rune == 0x61F;
