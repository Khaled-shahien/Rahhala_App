import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/features/image_search/data/models/image_search_model.dart';
import 'package:rahhala_app/features/nearby/domain/entities/nearby_entities.dart';

void main() {
  test('nearby places survive missing fields and other types', () {
    final response = NearbyResponseModel.fromJson({
      'center': {'lat': '25.7', 'lng': 32},
      'results': [
        {'id': 7, 'name': 'Karnak', 'rating': '4.7', 'openNow': 'true'},
        null,
        {'name': null, 'location': null, 'categories': 'museum'},
      ],
      'sections': {
        'Museums': [
          {'id': 1, 'name': 'Luxor Museum'},
        ],
        'Broken': null,
      },
      'availableCategories': null,
    });

    expect(response.centerLat, 25.7);
    expect(response.count, 2);
    expect(response.results.first.id, '7');
    expect(response.results.first.rating, 4.7);
    expect(response.results.first.openNow, isTrue);
    expect(response.results.last.rating, isNull);
    expect(response.results.last.openNow, isNull);
    expect(response.sections['Museums']!.single.name, 'Luxor Museum');
    expect(response.sections['Broken'], isEmpty);
    expect(response.availableCategories, isEmpty);
  });

  test('photo search results survive missing fields', () {
    final response = ImageSearchResponse.fromJson({
      'success': 'true',
      'labels': null,
      'places': [
        {'name': 'Karnak', 'rating': null, 'photoUrl': null, 'address': 5},
      ],
    });
    expect(response.success, isTrue);
    expect(response.places.single.rating, 0);
    expect(response.places.single.photoUrl, isEmpty);
    expect(response.places.single.address, '5');
  });
}
