import 'package:rahhala_app/core/utils/json_readers.dart';
import 'nearby_place.dart';

class NearbyResponseModel {
  final double centerLat;
  final double centerLng;
  final int count;
  final List<NearbyPlaceModel> results;
  final Map<String, List<NearbyPlaceModel>> sections;
  final List<String> availableCategories;

  NearbyResponseModel({
    required this.centerLat,
    required this.centerLng,
    required this.count,
    required this.results,
    required this.sections,
    required this.availableCategories,
  });

  factory NearbyResponseModel.fromJson(Map<String, dynamic> json) {
    final center = readMap(json['center']);
    final results =
        readMapList(json['results']).map(NearbyPlaceModel.fromJson).toList();
    return NearbyResponseModel(
      centerLat: readDouble(center['lat']),
      centerLng: readDouble(center['lng']),
      count: readInt(json['count'], fallback: results.length),
      results: results,
      sections: {
        for (final MapEntry(:key, :value) in readMap(json['sections']).entries)
          key: readMapList(value).map(NearbyPlaceModel.fromJson).toList(),
      },
      availableCategories: readStringList(json['availableCategories']),
    );
  }
}
