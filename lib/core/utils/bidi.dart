/// Keeps [value] (such as `12.4 km`) in its own reading order inside text of
/// the other direction.
String isolate(String value) => '\u2068$value\u2069';
