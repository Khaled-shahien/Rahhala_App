import 'package:rahhala_app/core/utils/json_readers.dart';

class HomeResponse {
  final bool success;
  final int page;
  final int pageSize;
  final List<PlaceModel> places;

  HomeResponse({
    required this.success,
    required this.page,
    required this.pageSize,
    required this.places,
  });

  factory HomeResponse.fromJson(Map<String, dynamic> json) {
    return HomeResponse(
      success: readBool(json['success']),
      page: readInt(json['page'], fallback: 1),
      pageSize: readInt(json['pageSize'], fallback: 8),
      places: readMapList(json['youMightAlsoLike'])
          .map(PlaceModel.fromJson)
          .toList(),
    );
  }
}

class PlaceModel {
  final String id;
  final String name;
  final String country;
  final String imageUrl;
  final bool isFavourite;

  PlaceModel({
    required this.id,
    required this.name,
    required this.country,
    required this.imageUrl,
    required this.isFavourite,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    return PlaceModel(
      id: readString(json['id']),
      name: readString(json['name'], fallback: 'Unknown place'),
      country: readString(json['country']),
      imageUrl: readString(json['imageUrl']),
      isFavourite: readBool(json['isFavourite']),
    );
  }

  PlaceModel copyWith({
    String? id,
    String? name,
    String? country,
    String? imageUrl,
    bool? isFavourite,
  }) {
    return PlaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }
}

class FavouritesResponse {
  final bool success;
  final int total;
  final List<FavouriteModel> favourites;

  FavouritesResponse({
    required this.success,
    required this.total,
    required this.favourites,
  });

  factory FavouritesResponse.fromJson(Map<String, dynamic> json) {
    return FavouritesResponse(
      success: readBool(json['success']),
      total: readInt(json['total']),
      favourites:
          readMapList(json['favourites']).map(FavouriteModel.fromJson).toList(),
    );
  }
}

class FavouriteModel {
  final String id;
  final String name;
  final String country;
  final String imageUrl;
  final double rating;
  final String createdAt;

  FavouriteModel({
    required this.id,
    required this.name,
    required this.country,
    required this.imageUrl,
    required this.rating,
    required this.createdAt,
  });

  factory FavouriteModel.fromJson(Map<String, dynamic> json) {
    return FavouriteModel(
      id: readString(json['id']),
      name: readString(json['name'], fallback: 'Unknown place'),
      country: readString(json['country']),
      imageUrl: readString(json['imageUrl']),
      rating: readDouble(json['rating']),
      createdAt: readString(json['createdAt']),
    );
  }
}

class PlaceDetailsResponse {
  final bool success;
  final PlaceDetailsModel place;

  PlaceDetailsResponse({required this.success, required this.place});

  factory PlaceDetailsResponse.fromJson(Map<String, dynamic> json) =>
      PlaceDetailsResponse(
        success: readBool(json["success"]),
        place: PlaceDetailsModel.fromJson(readMap(json["place"])),
      );
}

class PlaceDetailsModel {
  final String id, name, country, description, imageUrl;
  final List<SubItemModel> hotels;
  final List<SubItemModel> restaurants;
  final List<SubItemModel> activities;
  final List<ReviewModel> reviews;
  final RatingSummaryModel ratingSummary;

  PlaceDetailsModel({
    required this.id,
    required this.name,
    required this.country,
    required this.description,
    required this.imageUrl,
    required this.hotels,
    required this.restaurants,
    required this.activities,
    required this.reviews,
    required this.ratingSummary,
  });

  factory PlaceDetailsModel.fromJson(Map<String, dynamic> json) =>
      PlaceDetailsModel(
        id: readString(json["id"]),
        name: readString(json["name"], fallback: 'Unknown place'),
        country: readString(json["country"]),
        description: readString(json["description"]),
        imageUrl: readString(json["imageUrl"]),
        hotels: readMapList(json["hotels"]).map(SubItemModel.fromJson).toList(),
        restaurants: readMapList(json["restaurants"])
            .map(SubItemModel.fromJson)
            .toList(),
        activities:
            readMapList(json["activities"]).map(SubItemModel.fromJson).toList(),
        reviews:
            readMapList(json["reviews"]).map(ReviewModel.fromJson).toList(),
        ratingSummary:
            RatingSummaryModel.fromJson(readMap(json["ratingSummary"])),
      );
}

class SubItemModel {
  final String id, name, imageUrl;
  final double rating;

  SubItemModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
  });

  factory SubItemModel.fromJson(Map<String, dynamic> json) => SubItemModel(
        id: readString(json["id"]),
        name: readString(json["name"], fallback: 'Unknown item'),
        imageUrl: readString(json["imageUrl"]),
        rating: readDouble(json["rating"]),
      );
}

class ReviewModel {
  final String id;
  final String userName;
  final String comment;
  final String createdAt;
  final double rating;
  final String? userImageUrl;
  final String? userId;

  ReviewModel({
    required this.id,
    required this.userName,
    required this.comment,
    required this.createdAt,
    required this.rating,
    this.userImageUrl,
    this.userId,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        id: readString(json["id"]),
        userName: readString(json["userName"], fallback: 'User'),
        comment: readString(json["comment"]),
        createdAt: readString(json["createdAt"]),
        rating: readDouble(json["rating"]),
        userImageUrl: readString(json["userImageUrl"]).isEmpty
            ? null
            : readString(json["userImageUrl"]),
        userId: readString(
          json["userId"] ?? json["userID"] ?? readMap(json["user"])["id"],
        ).isEmpty
            ? null
            : readString(
                json["userId"] ?? json["userID"] ?? readMap(json["user"])["id"],
              ),
      );
}

class RatingSummaryModel {
  final double average;
  final int totalReviews;
  final Map<int, double> distribution;

  RatingSummaryModel({
    required this.average,
    required this.totalReviews,
    required this.distribution,
  });

  factory RatingSummaryModel.fromJson(Map<String, dynamic> json) {
    Map<int, double> dist = {};
    final rawDistribution = json["distribution"];
    if (rawDistribution is Map) {
      rawDistribution.forEach((key, value) {
        final star = readInt(key);
        if (star > 0) {
          final percentage = readDouble(value);
          dist[star] = percentage > 1 ? percentage / 100 : percentage;
        }
      });
    } else {
      for (final map in readMapList(rawDistribution)) {
        final star = readInt(map["star"]);
        if (star > 0) {
          dist[star] = readDouble(map["percentage"]) / 100;
        }
      }
    }
    return RatingSummaryModel(
      average: readDouble(json["average"]),
      totalReviews: readInt(json["totalReviews"]),
      distribution: dist,
    );
  }
}

class ReviewRequest {
  final String comment;
  final int rating;

  ReviewRequest({required this.comment, required this.rating});

  Map<String, dynamic> toJson() => {
        "comment": comment,
        "rating": rating,
      };
}
