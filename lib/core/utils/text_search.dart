/// Brings [text] to a form in which the usual ways of writing a word in
/// Arabic and in Latin letters are the same: no vowel marks, one form of
/// alef, yeh and teh marbuta, no accents and no capitals.
String foldForSearch(String text) {
  final folded = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    // Tatweel and the Arabic vowel marks.
    if (rune == 0x640 || (rune >= 0x64B && rune <= 0x65F) || rune == 0x670) {
      continue;
    }
    final letter = String.fromCharCode(rune);
    folded.write(_folds[letter] ?? letter);
  }
  return folded.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Whether every word of [query] is somewhere in one of [texts].
bool matchesSearch(String query, Iterable<String> texts) {
  final words = foldForSearch(query).split(' ').where((w) => w.isNotEmpty);
  if (words.isEmpty) return true;
  final all = texts.map(foldForSearch).join('\n');
  return words.every(all.contains);
}

const Map<String, String> _folds = {
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', //
  'ة': 'ه', 'ى': 'ي', 'ؤ': 'و', 'ئ': 'ي',
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ı': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'ñ': 'n', 'ş': 's', 'ğ': 'g',
};
