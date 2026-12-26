import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';
import 'package:rahhala_app/features/home/domain/place_filter.dart';

PlaceModel _place(String name, String country) => PlaceModel(
      id: name,
      name: name,
      country: country,
      imageUrl: '',
      isFavourite: false,
    );

void main() {
  final places = [
    _place('Madrid', 'Spain'),
    _place('Luxor', 'Egypt'),
    _place('Aswan', 'Egypt'),
    _place('Somewhere', ' '),
  ];

  List<String> find(String query, {String? country}) => filterPlaces(
        places,
        query: query,
        country: country,
        countryNames: (country) => [
          country,
          if (country == 'Egypt') 'مصر',
          if (country == 'Spain') 'إسبانيا'
        ],
      ).map((place) => place.name).toList();

  test('no filter keeps every place in its order', () {
    expect(find(' '), ['Madrid', 'Luxor', 'Aswan', 'Somewhere']);
  });

  test('words match the place and its country in both languages', () {
    expect(find('ASW'), ['Aswan']);
    expect(find('egypt'), ['Luxor', 'Aswan']);
    expect(find('مصر'), ['Luxor', 'Aswan']);
    expect(find('اسبانيا'), ['Madrid']);
  });

  test('a country and words work together', () {
    expect(find('lux', country: 'Egypt'), ['Luxor']);
    expect(find('lux', country: 'Spain'), isEmpty);
  });

  test('the country with the most places comes first, one without a name not',
      () {
    expect(countriesOf(places), ['Egypt', 'Spain']);
  });
}
