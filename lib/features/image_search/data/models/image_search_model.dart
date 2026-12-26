import 'package:rahhala_app/core/utils/json_readers.dart';

class ImageSearchResponse {
  const ImageSearchResponse({
    required this.success,
    required this.labels,
    required this.places,
  });

  factory ImageSearchResponse.fromJson(Map<String, dynamic> json) =>
      ImageSearchResponse(
        success: readBool(json['success']),
        labels: readStringList(json['labels']),
        places: readMapList(json['places']).map(PlaceResult.fromJson).toList(),
      );

  final bool success;
  final List<String> labels;
  final List<PlaceResult> places;
}

class PlaceResult {
  const PlaceResult({
    required this.name,
    required this.rating,
    required this.photoUrl,
    required this.address,
  });

  factory PlaceResult.fromJson(Map<String, dynamic> json) => PlaceResult(
        name: readString(json['name']),
        rating: readDouble(json['rating']),
        photoUrl: readString(json['photoUrl']),
        address: readString(json['address']),
      );

  final String name;

  /// Zero when nobody rated the place.
  final double rating;
  final String photoUrl;
  final String address;
}
