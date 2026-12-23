import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// The text shown for a [category] name sent by the API. A name the app does
/// not know is shown as it came.
String nearbyCategoryLabel(AppLocalizations l10n, String category) {
  return switch (category) {
    'All' => l10n.nearbyCategoryAll,
    'Restaurant' => l10n.nearbyCategoryRestaurant,
    'Cafe' => l10n.nearbyCategoryCafe,
    'Shopping' => l10n.nearbyCategoryShopping,
    'Emergency' => l10n.nearbyCategoryEmergency,
    'Supermarket' => l10n.nearbyCategorySupermarket,
    _ => category,
  };
}
