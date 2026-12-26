import 'package:rahhala_app/core/utils/western_digits.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// A time such as "25 min" or "1 h 5 min" in the language of the app.
String durationText(AppLocalizations l10n, Duration duration) {
  final minutes = (duration.inSeconds / 60).ceil().clamp(1, 100000);
  final hours = minutes ~/ 60;
  return hours == 0
      ? l10n.durationMinutes(minutes)
      : l10n.durationHours(hours, minutes % 60);
}

/// Reads a time that the server wrote in English, such as `1 hour 5 mins`.
/// Null when it is written in another way.
Duration? parseDuration(String text) {
  var minutes = 0;
  var found = false;
  for (final match
      in RegExp(r'(\d+)\s*(day|hour|hr|h|min|m)', caseSensitive: false)
          .allMatches(westernDigits(text))) {
    found = true;
    final count = int.parse(match.group(1)!);
    minutes += switch (match.group(2)!.toLowerCase()) {
      'day' => count * 24 * 60,
      'hour' || 'hr' || 'h' => count * 60,
      _ => count,
    };
  }
  return found ? Duration(minutes: minutes) : null;
}
