import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// The planner writes times of day and ways to travel in English. The usual
/// ones follow the language of the app; anything else stays as it was written.
String planWord(AppLocalizations l10n, String word) =>
    switch (word.trim().toLowerCase()) {
      'morning' => l10n.timeMorning,
      'noon' || 'midday' => l10n.timeNoon,
      'afternoon' => l10n.timeAfternoon,
      'evening' => l10n.timeEvening,
      'night' => l10n.timeNight,
      'walk' || 'walking' || 'on foot' => l10n.wayWalk,
      'taxi' => l10n.wayTaxi,
      'car' || 'private car' => l10n.wayCar,
      'bus' => l10n.wayBus,
      'metro' || 'subway' => l10n.wayMetro,
      'train' => l10n.wayTrain,
      'boat' || 'ferry' || 'felucca' => l10n.wayBoat,
      'flight' || 'plane' => l10n.wayFlight,
      _ => word.trim(),
    };

/// Whether a cost says something: not empty, and not a bare zero.
bool isRealCost(String cost) {
  final digits = cost.replaceAll(RegExp('[^0-9]'), '');
  return cost.trim().isNotEmpty &&
      (digits.isEmpty || digits.contains(RegExp('[1-9]')));
}
