import 'package:equatable/equatable.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';

/// What the traveler asked for. It is needed to save a plan or to ask for
/// another one.
class TripRequest extends Equatable {
  const TripRequest({
    required this.place,
    required this.numberOfDays,
    this.isCustom = false,
    this.budget = '',
    this.interests = const [],
    this.season = '',
  });

  /// The country, or the governorate of a custom trip.
  final String place;
  final int numberOfDays;

  /// Custom trips are made by another endpoint, which knows only a
  /// governorate and a number of days.
  final bool isCustom;
  final String budget;
  final List<String> interests;
  final String season;

  factory TripRequest.fromJson(Map<String, dynamic> json) => TripRequest(
        place: readString(json['country'] ?? json['region']),
        numberOfDays: readInt(json['numberOfDays'], fallback: 1),
        isCustom: json['region'] != null,
        budget: readString(json['budget']),
        interests: readStringList(json['interestTypes']),
        season: readString(json['season']),
      );

  Map<String, dynamic> toJson() => isCustom
      ? {'region': place, 'numberOfDays': numberOfDays}
      : {
          'country': place,
          'numberOfDays': numberOfDays,
          'budget': budget,
          'interestTypes': interests,
          'season': season,
        };

  @override
  List<Object?> get props =>
      [place, numberOfDays, isCustom, budget, interests, season];
}

/// A trip as the app keeps it: the plan, where it is stored and what was
/// asked for.
class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.plan,
    required this.createdAt,
    this.serverId,
    this.request,
    this.country = '',
    this.numberOfDays = 0,
    this.saveInterrupted = false,
    this.previousPlan,
    this.companion = const TripCompanion(),
  });

  /// Id on this phone. It never changes, also not when the trip is saved to
  /// the account.
  final String id;

  /// Id in the account, or null while the trip is only on this phone.
  final String? serverId;
  final TripPlan plan;
  final DateTime createdAt;
  final TripRequest? request;
  final String country;
  final int numberOfDays;

  /// True from the moment a save is sent until the server has answered. The
  /// server may have stored the trip, so the next attempt has to look first.
  final bool saveInterrupted;

  /// The plan that the last new version replaced.
  final TripPlan? previousPlan;

  /// What the traveler added: when it starts, what is done and what to pack.
  /// It is only on this phone, because the account has no place for it.
  final TripCompanion companion;

  bool get isInAccount => serverId != null;

  /// The list of the account holds no days. They are loaded with the trip.
  bool get hasDays => plan.days.isNotEmpty;

  /// Whether the trip can be stored in the account. The backend offers this
  /// only for plans that were made from a country and interests.
  bool get canBeSavedToAccount =>
      !isInAccount && request != null && !request!.isCustom;

  /// A new plan, not stored anywhere yet.
  factory Trip.created({
    required String id,
    required TripPlan plan,
    required TripRequest request,
    required DateTime createdAt,
    TripCompanion companion = const TripCompanion(),
  }) {
    return Trip(
      id: id,
      plan: plan,
      createdAt: createdAt,
      request: request,
      country: request.isCustom ? 'Egypt' : request.place,
      numberOfDays: plan.days.isEmpty ? request.numberOfDays : plan.days.length,
      companion: companion,
    );
  }

  /// Reads a trip of the account, from the list or with all its days.
  factory Trip.fromServer(Map<String, dynamic> json) {
    final serverId = readString(json['tripId']);
    final plan = TripPlan.fromJson(json);
    final country = readString(json['country']);
    final days = readInt(json['numberOfDays'], fallback: plan.days.length);
    return Trip(
      id: serverId,
      serverId: serverId,
      plan: plan,
      createdAt: DateTime.tryParse(readString(json['createdAt'])) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      request: TripRequest(
        place: country,
        numberOfDays: days,
        budget: readString(json['budgetRange'] ?? json['budget']),
        interests: readStringList(json['interests']),
        season: readString(json['season']),
      ),
      country: country,
      numberOfDays: days,
    );
  }

  /// Takes over what the account knows about this trip. Days that are already
  /// on the phone stay when [server] comes from the list, which has none.
  Trip updatedFrom(Trip server) => Trip(
        id: id,
        serverId: server.serverId,
        plan: server.hasDays ? server.plan : (hasDays ? plan : server.plan),
        createdAt: server.createdAt,
        request: _merged(request, server.request),
        country: server.country.isEmpty ? country : server.country,
        numberOfDays:
            server.numberOfDays == 0 ? numberOfDays : server.numberOfDays,
        companion: companion,
      );

  /// This trip with another [plan]. The current one can be brought back.
  Trip withNewPlan(TripPlan plan) => copyWith(
        plan: plan,
        previousPlan: () => this.plan,
        numberOfDays: plan.days.length,
        saveInterrupted: false,
        companion: companion.forNewPlan(),
      );

  /// This trip with the plan it had before [withNewPlan].
  Trip withPreviousPlan() {
    final previous = previousPlan;
    if (previous == null) return this;
    return copyWith(
      plan: previous,
      previousPlan: () => null,
      numberOfDays: previous.days.length,
      // A save of that plan may have been under way.
      saveInterrupted: true,
      companion: companion.forPreviousPlan(),
    );
  }

  static TripRequest? _merged(TripRequest? mine, TripRequest? theirs) {
    if (mine == null || theirs == null) return theirs ?? mine;
    return TripRequest(
      place: theirs.place.isEmpty ? mine.place : theirs.place,
      numberOfDays: theirs.numberOfDays,
      budget: theirs.budget.isEmpty ? mine.budget : theirs.budget,
      interests: theirs.interests.isEmpty ? mine.interests : theirs.interests,
      season: theirs.season.isEmpty ? mine.season : theirs.season,
    );
  }

  Trip copyWith({
    TripPlan? plan,
    String? Function()? serverId,
    int? numberOfDays,
    bool? saveInterrupted,
    TripPlan? Function()? previousPlan,
    TripCompanion? companion,
  }) =>
      Trip(
        id: id,
        serverId: serverId == null ? this.serverId : serverId(),
        plan: plan ?? this.plan,
        createdAt: createdAt,
        request: request,
        country: country,
        numberOfDays: numberOfDays ?? this.numberOfDays,
        saveInterrupted: saveInterrupted ?? this.saveInterrupted,
        previousPlan: previousPlan == null ? this.previousPlan : previousPlan(),
        companion: companion ?? this.companion,
      );

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: readString(json['id']),
        serverId: readOptionalString(json['serverId']),
        plan: TripPlan.fromJson(readMap(json['plan'])),
        createdAt: DateTime.tryParse(readString(json['createdAt'])) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        request: json['request'] is Map
            ? TripRequest.fromJson(readMap(json['request']))
            : null,
        country: readString(json['country']),
        numberOfDays: readInt(json['numberOfDays']),
        saveInterrupted: readBool(json['saveInterrupted']),
        previousPlan: json['previousPlan'] is Map
            ? TripPlan.fromJson(readMap(json['previousPlan']))
            : null,
        companion: TripCompanion.fromJson(readMap(json['companion'])),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'serverId': serverId,
        'plan': plan.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'request': request?.toJson(),
        'country': country,
        'numberOfDays': numberOfDays,
        'saveInterrupted': saveInterrupted,
        'previousPlan': previousPlan?.toJson(),
        'companion': companion.toJson(),
      };

  @override
  List<Object?> get props => [
        id,
        serverId,
        plan,
        createdAt,
        request,
        country,
        numberOfDays,
        saveInterrupted,
        previousPlan,
        companion,
      ];
}
