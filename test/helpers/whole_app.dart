import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/network/api_consumer.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/trips/trip_fakes.dart';

class FakeLocation implements LocationService {
  LocationFailureReason? failure;
  int settingsOpened = 0;
  bool wasAllowedBefore = false;

  @override
  Future<bool> isAllowed() async => wasAllowedBefore;

  @override
  Future<LocationPoint> getCurrentLocation() async {
    if (failure case final reason?) {
      throw LocationServiceException(reason: reason, message: '');
    }
    return const LocationPoint(latitude: 25.6872, longitude: 32.6396);
  }

  @override
  Stream<LocationPoint> watchLocation() => const Stream.empty();

  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// Sets up the real app on top of a sample backend, without a network, a
/// position or files.
Future<({FakeApi api, FakeLocation location})> setUpWholeApp({
  bool isSignedIn = true,
}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/package_info'),
    (_) async => {
      'appName': 'Rahhala',
      'packageName': 'com.rahhala.app',
      'version': '1.0.0',
      'buildNumber': '1',
    },
  );
  await sl.reset();
  await setupServiceLocator();
  final api = FakeApi(sampleAnswer);
  final location = FakeLocation();
  sl
    ..allowReassignment = true
    ..registerSingleton<ApiConsumer>(api)
    ..registerSingleton<TripStore>(MemoryTripStore())
    ..registerSingleton<LocationService>(location)
    ..allowReassignment = false;
  if (isSignedIn) {
    await sl<AuthSessionService>().saveSession(
      token: 'sample',
      username: 'Mona Adel',
      email: 'mona@example.com',
      fullName: 'Mona Adel',
    );
  }
  return (api: api, location: location);
}

Map<String, dynamic> _place(String id, String name, String country) => {
      'id': id,
      'name': name,
      'country': country,
      'imageUrl': '',
      'isFavourite': id == 'luxor',
    };

final List<Map<String, dynamic>> samplePlaces = [
  _place('luxor', 'Luxor', 'Egypt'),
  _place('hvar', 'Hvar', 'Croatia'),
  _place('madrid', 'Madrid', 'Spain'),
];

Map<String, dynamic> _item(String name) =>
    {'id': name, 'name': name, 'imageUrl': '', 'rating': 4.6};

Map<String, dynamic> _near(String name, String category, double shift) => {
      'id': name,
      'name': name,
      'primaryCategory': category,
      'categories': [category],
      'vicinity': 'Corniche Street',
      'location': {'lat': 25.6872 + shift, 'lng': 32.6396 + shift},
      'distanceMeters': 610,
      'distanceText': '610 m',
      'rating': 4.2,
      'openNow': true,
      'photoUrl': '',
    };

/// What the backend answers, in short.
Object? sampleAnswer(String method, String path, Object? data) {
  final answer = switch (path) {
    EndPoints.getHome => {
        'page': 1,
        'pageSize': 50,
        'youMightAlsoLike': samplePlaces,
      },
    EndPoints.favourites => {
        'favourites': [
          {...samplePlaces.first, 'rating': 4.6, 'createdAt': '2026-12-01'},
        ],
      },
    EndPoints.userDetails => {
        'data': {
          'id': 'u1',
          'firstName': 'Mona',
          'lastName': 'Adel',
          'email': 'mona@example.com',
          'phoneNumber': '+201000000000',
          'country': 'Egypt',
          'gender': 'Female',
          'birthofdate': '1996-04-12T00:00:00',
          'createdAt': '2026-03-02T10:00:00',
        },
      },
    EndPoints.nearbyPlaces => {
        'center': {'lat': 25.6872, 'lng': 32.6396},
        'count': 2,
        'results': [
          _near('Riverside Café', 'Cafes', .002),
          _near('Old Market', 'Attractions', -.004),
        ],
        'sections': {
          'Cafes': [_near('Riverside Café', 'Cafes', .002)],
          'Attractions': [_near('Old Market', 'Attractions', -.004)],
        },
        'availableCategories': ['All', 'Cafes', 'Attractions'],
      },
    EndPoints.myTrips => {
        'totalTrips': 1,
        'trips': [serverTrip('trip-1')],
      },
    EndPoints.getActivityRoute => {
        'totalDistance': '4.8 km',
        'totalDuration': '16 mins',
      },
    '/api/gemini/My_Trips/trip-1' => {
        'trip': serverTrip('trip-1', withDays: true),
      },
    '/api/Home/Places/luxor' => {
        'place': {
          ...samplePlaces.first,
          'description': 'A city on the Nile built over ancient Thebes.',
          'hotels': [_item('Nile view hotel')],
          'restaurants': [_item('Corniche restaurant')],
          'activities': [_item('Balloon ride')],
          'reviews': [
            {
              'id': 'r1',
              'userName': 'Mona Adel',
              'userId': 'u1',
              'comment': 'Two days were enough for both banks.',
              'rating': 4,
              'createdAt': '2026-12-20T10:00:00',
            },
          ],
          'ratingSummary': {
            'average': 4,
            'totalReviews': 1,
            'distribution': [
              for (var star = 5; star > 0; star--)
                {'star': star, 'percentage': star == 4 ? 100 : 0},
            ],
          },
        },
      },
    _ => throw StateError('No sample answer for $method $path'),
  };
  return {'success': true, ...answer};
}
