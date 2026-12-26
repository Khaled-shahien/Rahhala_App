/// Readers for values that come from a server or a language model.
///
/// The field types are not guaranteed: a price can arrive as `500` or as
/// `"500 EGP"`, a list as `null`. One odd value must not lose a whole answer,
/// so these readers convert what they can and fall back otherwise.
library;

/// Reads text. Numbers and booleans are written out, everything else that is
/// not text gives [fallback].
String readString(Object? value, {String fallback = ''}) {
  final text = switch (value) {
    String() => value.trim(),
    double() when value == value.roundToDouble() => value.toStringAsFixed(0),
    num() || bool() => value.toString(),
    _ => '',
  };
  return text.isEmpty ? fallback : text;
}

/// Reads text, or null when there is none.
String? readOptionalString(Object? value) {
  final text = readString(value);
  return text.isEmpty ? null : text;
}

/// Reads text that may also come as a list or a map, one line per entry.
/// Useful for free text answers such as tips and phone numbers.
String readText(Object? value) {
  if (value is List) {
    return value.map(readText).where((line) => line.isNotEmpty).join('\n');
  }
  if (value is Map) {
    return value.entries
        .map((entry) => (entry.key.toString(), readText(entry.value)))
        .where((entry) => entry.$2.isNotEmpty)
        .map((entry) => '${entry.$1}: ${entry.$2}')
        .join('\n');
  }
  return readString(value);
}

int readInt(Object? value, {int fallback = 0}) =>
    readDouble(value, fallback: fallback.toDouble()).round();

double readDouble(Object? value, {double fallback = 0}) {
  final number = switch (value) {
    num() => value.toDouble(),
    String() => double.tryParse(value.trim()),
    _ => null,
  };
  return number == null || !number.isFinite ? fallback : number;
}

bool readBool(Object? value, {bool fallback = false}) => switch (value) {
      bool() => value,
      num() => value != 0,
      String() => const {'true', '1', 'yes', 'success'}
          .contains(value.trim().toLowerCase()),
      _ => fallback,
    };

/// Reads an object. Anything else gives an empty map.
Map<String, dynamic> readMap(Object? value) => switch (value) {
      Map<String, dynamic>() => value,
      Map() => value.map((key, value) => MapEntry(key.toString(), value)),
      _ => const {},
    };

/// Reads the objects of a list and skips every other entry.
List<Map<String, dynamic>> readMapList(Object? value) => value is List
    ? value
        .whereType<Map<dynamic, dynamic>>()
        .where((item) => item.isNotEmpty)
        .map(readMap)
        .toList()
    : const [];

List<String> readStringList(Object? value) => value is List
    ? value.map(readString).where((text) => text.isNotEmpty).toList()
    : const [];
