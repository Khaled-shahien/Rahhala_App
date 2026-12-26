import 'package:intl/intl.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// A distance such as "350 m" or "2.4 km" in the language of the app.
String distanceText(AppLocalizations l10n, double meters) {
  if (meters < 1000) return l10n.distanceMeters('${meters.round()}');
  final kilometers = meters / 1000;
  final format = NumberFormat(kilometers < 10 ? '0.#' : '0', 'en');
  return l10n.distanceKilometers(isolate(format.format(kilometers)));
}

/// A distance that the server wrote in English, such as `4.8 km` or `350 m`,
/// in the language of the app. Anything else stays as it is.
String serverDistance(AppLocalizations l10n, String text) {
  final match = RegExp(r'^\s*([\d.,]+)\s*(km|m)\s*$', caseSensitive: false)
      .firstMatch(text);
  final value = double.tryParse(match?.group(1)?.replaceAll(',', '') ?? '');
  if (match == null || value == null) return isolate(text);
  final isKilometers = match.group(2)!.toLowerCase() == 'km';
  return distanceText(l10n, isKilometers ? value * 1000 : value);
}
