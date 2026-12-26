import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository_impl.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

import 'trip_fakes.dart';

void main() {
  test('a plan survives numbers, nulls and odd types from the model', () {
    final plan = TripPlan.fromJson(
      jsonDecode('''
      {
        "destination": "Luxor",
        "countryImage": null,
        "totalEstimatedCost": 4500,
        "budgetTips": ["Buy a pass", "Share a taxi"],
        "travelTips": null,
        "emergencycontact": {"Police": 122, "Ambulance": "123"},
        "days": [
          "not a day",
          {
            "day": "2",
            "title": 7,
            "estimatedDayCost": 900.5,
            "activities": [
              {
                "time": null,
                "place": "Karnak",
                "coordinates": {"lat": 25.7, "lng": 32.6},
                "estimatedCost": 450,
                "transportation": "Taxi"
              }
            ]
          },
          {"title": "Rest", "activities": null}
        ]
      }
      ''') as Map<String, dynamic>,
    );

    expect(plan.totalEstimatedCost, '4500');
    expect(plan.budgetTips, 'Buy a pass\nShare a taxi');
    expect(plan.travelTips, isEmpty);
    expect(plan.emergencyContact, 'Police: 122\nAmbulance: 123');
    expect(plan.days, hasLength(2));
    expect(plan.days[0].day, 2);
    expect(plan.days[0].title, '7');
    expect(plan.days[0].estimatedDayCost, '900.5');
    expect(plan.days[0].activities.single.time, isEmpty);
    expect(plan.days[0].activities.single.estimatedCost, '450');
    expect(plan.days[0].activities.single.coordinates, 'lat: 25.7, lng: 32.6');
    expect(plan.days[0].activities.single.transportation, isEmpty);
    // A day without a number counts on from its place in the list.
    expect(plan.days[1].day, 2);
    expect(plan.days[1].activities, isEmpty);
  });

  test('a plan comes back the same after it was written as JSON', () {
    final json = jsonDecode(jsonEncode(samplePlan.toJson()));
    expect(TripPlan.fromJson(json as Map<String, dynamic>), samplePlan);
  });

  test('emergency numbers are found on one line and on several', () {
    for (final text in [
      'Police: 122, Ambulance: 123',
      'Police: 122\nAmbulance: 123'
    ]) {
      final plan = TripPlan.fromJson({'emergencycontact': text});
      expect(plan.emergencyContacts, const [
        EmergencyContact(label: 'Police', number: '122'),
        EmergencyContact(label: 'Ambulance', number: '123'),
      ]);
    }
    expect(
      TripPlan.fromJson(const {
        'emergencycontact': {'police': 122, 'ambulance': 123},
      }).emergencyContacts,
      hasLength(2),
    );
    expect(TripPlan.fromJson(const {}).emergencyContacts, isEmpty);
  });

  test('readers never throw', () {
    expect(readInt('12'), 12);
    expect(readInt('about 12', fallback: 3), 3);
    expect(readInt(double.infinity, fallback: 3), 3);
    expect(readDouble(null, fallback: 1.5), 1.5);
    expect(readBool('TRUE'), isTrue);
    expect(readBool(const [1]), isFalse);
    expect(readString(const {'a': 1}, fallback: '-'), '-');
    expect(readString(500.0), '500');
    expect(readMapList('text'), isEmpty);
    expect(
        readMapList([
          1,
          {},
          {1: 'a'}
        ]),
        [
          {'1': 'a'},
        ]);
    expect(readStringList(['a', null, 2]), ['a', '2']);
  });

  group('GeminiRepository', () {
    late FakeApi api;
    late GeminiRepositoryImpl repository;
    Object? answer;

    setUp(() {
      api = FakeApi((_, __, ___) => answer);
      repository = GeminiRepositoryImpl(apiConsumer: api);
    });

    test('asks the general endpoint with the names it expects', () async {
      answer = {'success': true, 'tripData': samplePlan.toJson()};
      final result = await repository.getTripPlan(sampleRequest);

      expect(result.getOrElse(TripPlan.empty), samplePlan);
      expect(api.calls.single.$2, EndPoints.askGemini);
      expect(api.calls.single.$3, {
        'country': 'Egypt',
        'NumberOfDays': 1,
        'Budget': '5000',
        'InterestTypes': ['Nature'],
        'Season': 'winter',
      });
    });

    test('asks the governorate endpoint for a custom trip', () async {
      answer = {
        'success': true,
        'tripData': {...samplePlan.toJson(), 'totalEstimatedCost': 900},
      };
      final result = await repository.getTripPlan(customRequest);

      expect(result.getOrElse(TripPlan.empty).totalEstimatedCost, '900');
      expect(api.calls.single.$2, EndPoints.generateSpecificPlan);
      expect(api.calls.single.$3, {'region': 'Luxor', 'numberOfDays': 1});
    });

    test('a plan without days is a failure, not an empty page', () async {
      answer = {
        'success': true,
        'tripData': {'destination': 'Luxor', 'days': <Object>[]},
      };
      final result = await repository.getTripPlan(sampleRequest);
      expect(result.isLeft(), isTrue);
    });

    test('text that is not JSON is a failure with a clear type', () async {
      answer = 'Sorry, I cannot do that';
      final result = await repository.getTripPlan(sampleRequest);
      expect(
        result.fold((failure) => failure.type, (_) => null),
        FailureType.parsing,
      );
    });

    test('saves the plan together with what was asked', () async {
      answer = {'success': true, 'tripId': 'server-1'};
      final result = await repository.saveTripPlan(
        plan: samplePlan,
        request: sampleRequest,
      );

      expect(result.getOrElse(() => ''), 'server-1');
      final body = api.calls.single.$3! as Map<String, dynamic>;
      expect(body['tripData'], {
        ...samplePlan.toJson(),
        'tripId': unsavedTripId,
      });
      expect(body['geminiRequest'], {
        'country': 'Egypt',
        'numberOfDays': 1,
        'budget': '5000',
        'interestTypes': ['Nature'],
        'season': 'winter',
      });
    });

    test('shows why the server did not save', () async {
      answer = {'success': false, 'message': 'The plan is too long.'};
      final result = await repository.saveTripPlan(
        plan: samplePlan,
        request: sampleRequest,
      );
      expect(
        result.fold((failure) => failure.message, (_) => null),
        'The plan is too long.',
      );
    });
  });

  test('a trip comes back the same after it was written as JSON', () {
    for (final request in [sampleRequest, customRequest]) {
      final trip = Trip.created(
        id: 'local-1',
        plan: samplePlan,
        request: request,
        createdAt: DateTime(2026, 12, 26, 9, 30),
      );
      final json = jsonDecode(jsonEncode(trip.toJson()));
      expect(Trip.fromJson(json as Map<String, dynamic>), trip);
    }
  });
}
