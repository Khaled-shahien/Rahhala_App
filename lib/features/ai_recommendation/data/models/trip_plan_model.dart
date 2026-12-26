import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';

/// The id the backend gives a plan that it has not stored yet.
const String unsavedTripId = '00000000-0000-0000-0000-000000000000';

/// The answer of the endpoints that create or save a plan.
class TripPlanResponse extends Equatable {
  const TripPlanResponse({
    required this.success,
    required this.response,
    required this.savedId,
    this.tripId,
    this.message,
    this.geminiRequest,
  });

  final bool success;
  final TripPlan response;
  final int savedId;

  /// Id of the stored trip, or [unsavedTripId].
  final String? tripId;
  final String? message;

  /// What was asked for, as the backend sends it back.
  final Map<String, dynamic>? geminiRequest;

  factory TripPlanResponse.fromJson(Map<String, dynamic> json) {
    final tripData = readMap(json['tripData']);
    return TripPlanResponse(
      success: readBool(json['success']),
      response: TripPlan.fromJson(tripData),
      savedId: readInt(json['savedId']),
      tripId: readOptionalString(tripData['tripId']) ??
          readOptionalString(json['tripId']),
      message: readOptionalString(json['message']),
      geminiRequest:
          json['geminiRequest'] is Map ? readMap(json['geminiRequest']) : null,
    );
  }

  /// Reads the answer of `Save_Trip`, which holds no plan.
  factory TripPlanResponse.fromSaveTripResponse(Map<String, dynamic> json) {
    return TripPlanResponse(
      success: readBool(json['success']),
      response: const TripPlan.empty(),
      savedId: 0,
      tripId: readOptionalString(json['tripId']),
      message: readOptionalString(json['message']),
    );
  }

  @override
  List<Object?> get props =>
      [success, response, savedId, tripId, message, geminiRequest];
}

/// A day by day travel plan. Empty texts mean that the plan does not say.
class TripPlan extends Equatable {
  const TripPlan({
    required this.destination,
    this.countryImage,
    required this.days,
    required this.totalEstimatedCost,
    required this.budgetTips,
    required this.travelTips,
    required this.emergencyContact,
  });

  const TripPlan.empty()
      : destination = '',
        countryImage = null,
        days = const [],
        totalEstimatedCost = '',
        budgetTips = '',
        travelTips = '',
        emergencyContact = '';

  final String destination;
  final String? countryImage;
  final List<DailyPlan> days;
  final String totalEstimatedCost;
  final String budgetTips;
  final String travelTips;
  final String emergencyContact;

  factory TripPlan.fromJson(Map<String, dynamic> json) {
    final days = readMapList(json['days']);
    return TripPlan(
      destination: readString(json['destination']),
      countryImage: readOptionalString(json['countryImage']),
      days: [
        for (final (index, day) in days.indexed)
          DailyPlan.fromJson(day, fallbackDay: index + 1),
      ],
      totalEstimatedCost: readString(json['totalEstimatedCost']),
      budgetTips: readText(json['budgetTips']),
      travelTips: readText(json['travelTips']),
      emergencyContact:
          readText(json['emergencycontact'] ?? json['emergencyContact']),
    );
  }

  /// [emergencyContact] in parts. The model writes the contacts on one line
  /// or one below the other, and sometimes only a number.
  List<EmergencyContact> get emergencyContacts => [
        for (final part in emergencyContact.split(RegExp(r'[,،;؛\n]')))
          if (part.trim().isNotEmpty) EmergencyContact.parse(part),
      ];

  /// The shape the backend expects back when a plan is saved.
  Map<String, dynamic> toJson() => {
        'destination': destination,
        'countryImage': countryImage,
        'days': [for (final day in days) day.toJson()],
        'totalEstimatedCost': totalEstimatedCost,
        'budgetTips': budgetTips,
        'travelTips': travelTips,
        'emergencycontact': emergencyContact,
      };

  @override
  List<Object?> get props => [
        destination,
        countryImage,
        days,
        totalEstimatedCost,
        budgetTips,
        travelTips,
        emergencyContact,
      ];
}

class EmergencyContact extends Equatable {
  const EmergencyContact({required this.label, required this.number});

  /// Reads "Police: 122". Without a colon all of it is the label.
  factory EmergencyContact.parse(String text) {
    final colon = text.indexOf(':');
    return colon < 0
        ? EmergencyContact(label: text.trim(), number: '')
        : EmergencyContact(
            label: text.substring(0, colon).trim(),
            number: text.substring(colon + 1).trim(),
          );
  }

  final String label;
  final String number;

  @override
  List<Object?> get props => [label, number];
}

class DailyPlan extends Equatable {
  const DailyPlan({
    required this.day,
    required this.title,
    required this.estimatedDayCost,
    required this.activities,
  });

  final int day;
  final String title;
  final String estimatedDayCost;
  final List<Activity> activities;

  factory DailyPlan.fromJson(Map<String, dynamic> json, {int fallbackDay = 0}) {
    return DailyPlan(
      day: readInt(json['day'], fallback: fallbackDay),
      title: readString(json['title']),
      estimatedDayCost: readString(json['estimatedDayCost']),
      activities:
          readMapList(json['activities']).map(Activity.fromJson).toList(),
    );
  }

  /// The activities that can be shown on a map.
  List<RouteStop> get stops => [
        for (final (index, activity) in activities.indexed)
          if (activity.point case final point?)
            RouteStop(number: index + 1, name: activity.place, point: point),
      ];

  Map<String, dynamic> toJson() => {
        'day': day,
        'title': title,
        'estimatedDayCost': estimatedDayCost,
        'activities': [for (final activity in activities) activity.toJson()],
      };

  @override
  List<Object?> get props => [day, title, estimatedDayCost, activities];
}

class Activity extends Equatable {
  const Activity({
    required this.time,
    required this.place,
    this.coordinates,
    required this.description,
    required this.estimatedCost,
    this.image,
    required this.transportation,
  });

  final String time;
  final String place;

  /// `lat: 25.7188, lng: 32.6573`, as the backend sends it.
  final String? coordinates;
  final String description;
  final String estimatedCost;
  final String? image;
  final List<Transportation> transportation;

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      time: readString(json['time']),
      place: readString(json['place']),
      coordinates: _readCoordinates(json['coordinates']),
      description: readText(json['description']),
      estimatedCost: readString(json['estimatedCost']),
      image: readOptionalString(json['image']),
      transportation: readMapList(json['transportation'])
          .map(Transportation.fromJson)
          .toList(),
    );
  }

  static final RegExp _coordinates = RegExp(
    r'lat\s*:\s*([-+]?\d+(?:\.\d+)?)\s*,\s*lng\s*:\s*([-+]?\d+(?:\.\d+)?)',
    caseSensitive: false,
  );

  /// Where [place] is, or null when the plan does not say.
  LatLng? get point {
    final match = _coordinates.firstMatch(coordinates ?? '');
    if (match == null) return null;
    return pointFrom(
      double.tryParse(match.group(1)!),
      double.tryParse(match.group(2)!),
    );
  }

  /// Coordinates usually come as text, but an object or a pair of numbers
  /// means the same.
  static String? _readCoordinates(Object? value) {
    if (value is Map) {
      final map = readMap(value);
      final lat = map['lat'] ?? map['latitude'];
      final lng = map['lng'] ?? map['lon'] ?? map['longitude'];
      return lat == null || lng == null ? null : 'lat: $lat, lng: $lng';
    }
    if (value is List) {
      return value.length == 2 ? 'lat: ${value[0]}, lng: ${value[1]}' : null;
    }
    return readOptionalString(value);
  }

  Map<String, dynamic> toJson() => {
        'time': time,
        'place': place,
        'coordinates': coordinates,
        'description': description,
        'estimatedCost': estimatedCost,
        'transportation': [for (final part in transportation) part.toJson()],
        'image': image,
      };

  @override
  List<Object?> get props => [
        time,
        place,
        coordinates,
        description,
        estimatedCost,
        image,
        transportation,
      ];
}

class Transportation extends Equatable {
  const Transportation({
    required this.from,
    required this.to,
    required this.method,
    required this.estimatedCost,
  });

  final String from;
  final String to;
  final String method;
  final String estimatedCost;

  factory Transportation.fromJson(Map<String, dynamic> json) {
    return Transportation(
      from: readString(json['from']),
      to: readString(json['to']),
      method: readString(json['method']),
      estimatedCost: readString(json['estimatedCost']),
    );
  }

  Map<String, dynamic> toJson() => {
        'from': from,
        'to': to,
        'method': method,
        'estimatedCost': estimatedCost,
      };

  @override
  List<Object?> get props => [from, to, method, estimatedCost];
}
