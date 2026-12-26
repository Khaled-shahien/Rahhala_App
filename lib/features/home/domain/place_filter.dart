import 'package:rahhala_app/core/utils/text_search.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';

/// The places that are in [country] (all when null) and match [query] by
/// their name or by one of the names of their country.
List<PlaceModel> filterPlaces(
  List<PlaceModel> places, {
  required String query,
  required String? country,
  required List<String> Function(String country) countryNames,
}) =>
    places
        .where((place) => country == null || place.country == country)
        .where(
          (place) => matchesSearch(
            query,
            [place.name, ...countryNames(place.country)],
          ),
        )
        .toList();

/// The countries of [places], the one with the most places first.
List<String> countriesOf(List<PlaceModel> places) {
  final counts = <String, int>{};
  for (final place in places) {
    if (place.country.trim().isEmpty) continue;
    counts.update(place.country, (count) => count + 1, ifAbsent: () => 1);
  }
  return counts.keys.toList()
    ..sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
}
