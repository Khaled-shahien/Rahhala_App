import 'package:rahhala_app/core/network/api_consumer.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_store.dart';

const samplePlan = TripPlan(
  destination: 'Luxor',
  days: [
    DailyPlan(
      day: 1,
      title: 'East bank',
      estimatedDayCost: '900 EGP',
      activities: [
        Activity(
          time: 'Morning',
          place: 'Karnak',
          coordinates: 'lat: 25.7188, lng: 32.6573',
          description: 'A large temple.',
          estimatedCost: '450 EGP',
          transportation: [
            Transportation(
              from: 'Hotel',
              to: 'Karnak',
              method: 'Taxi',
              estimatedCost: '60 EGP',
            ),
          ],
        ),
      ],
    ),
  ],
  totalEstimatedCost: '900 EGP',
  budgetTips: 'Buy a pass.',
  travelTips: 'Start early.',
  emergencyContact: 'Police: 122',
);

const sampleRequest = TripRequest(
  place: 'Egypt',
  numberOfDays: 1,
  budget: '5000',
  interests: ['Nature'],
  season: 'winter',
);

const customRequest = TripRequest(
  place: 'Luxor',
  numberOfDays: 1,
  isCustom: true,
);

/// A trip as the list of the account sends it: without days.
Map<String, dynamic> serverTrip(
  String id, {
  String destination = 'Luxor',
  String cost = '900 EGP',
  String createdAt = '2026-12-01T10:00:00',
  bool withDays = false,
}) =>
    {
      'tripId': id,
      'destination': destination,
      'country': 'Egypt',
      'numberOfDays': 1,
      'budgetRange': '5000',
      'totalEstimatedCost': cost,
      'createdAt': createdAt,
      'interests': ['Nature'],
      if (withDays) 'days': samplePlan.toJson()['days'],
      if (withDays) 'season': 'winter',
    };

class MemoryTripStore implements TripStore {
  final Map<String, Trip> trips = {};
  int saves = 0;
  bool isBroken = false;

  /// Runs after a trip was written.
  void Function()? onSaved;

  void _check() {
    if (isBroken) throw const FileSystemFullException();
  }

  @override
  Future<List<Trip>> loadAll() async {
    _check();
    return trips.values.toList();
  }

  @override
  Future<Trip?> load(String id) async {
    _check();
    return trips[id];
  }

  @override
  Future<void> save(Trip trip) async {
    _check();
    saves++;
    trips[trip.id] = trip;
    onSaved?.call();
  }

  @override
  Future<Trip?> update(String id, Trip Function(Trip stored) change) async {
    _check();
    final stored = trips[id];
    if (stored == null) return null;
    return trips[id] = change(stored);
  }

  @override
  Future<void> delete(String id) async => trips.remove(id);

  @override
  Future<void> deleteAll() async => trips.clear();
}

class FileSystemFullException implements Exception {
  const FileSystemFullException();
}

/// Answers every call with [onCall] and remembers the calls.
class FakeApi implements ApiConsumer {
  FakeApi(this.onCall);

  Object? Function(String method, String path, Object? data) onCall;
  final List<(String, String, Object?)> calls = [];

  int count(String method, String path) =>
      calls.where((call) => call.$1 == method && call.$2 == path).length;

  Future<dynamic> _answer(String method, String path, Object? data) async {
    calls.add((method, path, data));
    final answer = onCall(method, path, data);
    return answer is Future ? await answer : answer;
  }

  @override
  Future<dynamic> get(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) =>
      _answer('GET', path, data);

  @override
  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) =>
      _answer('POST', path, data);

  @override
  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) =>
      _answer('DELETE', path, data);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
