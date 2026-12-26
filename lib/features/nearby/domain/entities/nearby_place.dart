import 'package:rahhala_app/core/utils/json_readers.dart';

class NearbyPlaceModel {
  final String id;
  final String name;
  final String primaryCategory;
  final List<String> categories;
  final String vicinity;
  final double latitude;
  final double longitude;
  final double distanceMeters;
  final String distanceText;
  final double? rating;
  final bool? openNow;
  final String? photoUrl;

  const NearbyPlaceModel({
    required this.id,
    required this.name,
    required this.primaryCategory,
    required this.categories,
    required this.vicinity,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    required this.distanceText,
    this.rating,
    this.openNow,
    this.photoUrl,
  });

  factory NearbyPlaceModel.fromJson(Map<String, dynamic> json) {
    final location = readMap(json['location']);
    return NearbyPlaceModel(
      id: readString(json['id']),
      name: readString(json['name']),
      primaryCategory: readString(json['primaryCategory'], fallback: 'Other'),
      categories: readStringList(json['categories']),
      vicinity: readString(json['vicinity']),
      latitude: readDouble(location['lat']),
      longitude: readDouble(location['lng']),
      distanceMeters: readDouble(json['distanceMeters']),
      distanceText: readString(json['distanceText']),
      rating: json['rating'] == null ? null : readDouble(json['rating']),
      openNow: json['openNow'] == null ? null : readBool(json['openNow']),
      photoUrl: readOptionalString(json['photoUrl']),
    );
  }

  String get formattedDistance => distanceText.isNotEmpty
      ? distanceText
      : distanceMeters >= 1000
          ? '${(distanceMeters / 1000).toStringAsFixed(1)} Km away'
          : '${distanceMeters.toInt()} m away';
}
