import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/route_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';

import '../trips/trip_fakes.dart';

void main() {
  const luxor = LatLng(25.7, 32.64);
  const karnak = LatLng(25.72, 32.66);

  group('decodePolyline', () {
    test('reads the example of the format', () {
      expect(decodePolyline(r'_p~iF~ps|U_ulLnnqC_mqNvxq`@'), const [
        LatLng(38.5, -120.2),
        LatLng(40.7, -120.95),
        LatLng(43.252, -126.453),
      ]);
    });

    test('answers nothing for a line that is cut off or damaged', () {
      expect(decodePolyline(r'_p~iF~ps|U_ulLnnqC_mqNvxq`'), isEmpty);
      expect(decodePolyline('_p~iF'), isEmpty);
      expect(decodePolyline('not a line'), isEmpty);
      expect(decodePolyline(''), isEmpty);
    });
  });

  group('TripRoute.fromJson', () {
    test('joins the stops when the server has no line', () {
      for (final json in [
        <String, dynamic>{},
        {'canDrawRoute': false, 'polyline': r'_p~iF~ps|U_ulLnnqC'},
        {'canDrawRoute': true, 'polyline': 'x'},
      ]) {
        final route = TripRoute.fromJson(json, stops: const [luxor, karnak]);
        expect(route.points, const [luxor, karnak]);
        expect(route.steps, isEmpty);
      }
    });

    test('leaves out steps without a text and points that are none', () {
      final route = TripRoute.fromJson(const {
        'canDrawRoute': true,
        'polyline': r'_p~iF~ps|U_ulLnnqC',
        'totalDistance': '4.8 km',
        'steps': [
          {'instruction': '  ', 'distance': '1 m'},
          {
            'instruction': 'Turn right',
            'endLocation': {'lat': '25.7', 'lng': 32.6},
          },
          {
            'instruction': 'Go on',
            'endLocation': {'lat': 0, 'lng': 0},
          },
        ],
      }, stops: const [
        luxor,
        karnak
      ]);
      expect(route.points, hasLength(2));
      expect(route.points.first, const LatLng(38.5, -120.2));
      expect(route.steps.map((s) => s.instruction), ['Turn right', 'Go on']);
      expect(route.steps.first.end, const LatLng(25.7, 32.6));
      expect(route.steps.last.end, isNull);
    });
  });

  group('placeOnRoute', () {
    // Two kilometers to the north, with a corner only at both ends.
    const line = [LatLng(25.70, 32.64), LatLng(25.718, 32.64)];

    test('measures to the line and not only to its corners', () {
      final place = placeOnRoute(const LatLng(25.709, 32.6401), line);
      expect(place.metersAway, lessThan(12));
      expect(place.metersLeft, closeTo(1000, 5));
      expect(place.segment, 0);
    });

    test('knows how far the end is at the end and beyond', () {
      expect(placeOnRoute(line.last, line).metersLeft, 0);
      final beyond = placeOnRoute(const LatLng(25.72, 32.64), line);
      expect(beyond.metersLeft, 0);
      expect(beyond.metersAway, closeTo(222, 2));
    });

    test('works for a route of one point', () {
      final place = placeOnRoute(karnak, const [luxor]);
      expect(place.metersLeft, 0);
      expect(place.nearest, luxor);
    });
  });

  group('partsOfSteps', () {
    const line = [LatLng(25, 32), LatLng(25.01, 32), LatLng(25.01, 32.01)];
    const corner = RouteStep(instruction: 'Turn', end: LatLng(25.01, 32));
    const unknown = RouteStep(instruction: 'Go on');

    test('cuts the way at the corners', () {
      const last = RouteStep(instruction: 'Arrive', end: LatLng(25.01, 32.01));
      expect(partsOfSteps(line, [corner, last]), [
        [line[0], line[1]],
        [line[1], line[2]],
      ]);
    });

    test('an instruction without a known end shares the next part', () {
      final parts = partsOfSteps(line, [unknown, corner, unknown]);
      expect(parts, hasLength(3));
      expect(parts[0], parts[1]);
      expect(parts[2].last, line.last);
      const elsewhere = RouteStep(instruction: 'Turn', end: LatLng(25.5, 32));
      expect(partsOfSteps(line, [elsewhere, corner])[0], [line[0], line[1]]);
    });

    test('works for a way without instructions or with one point', () {
      expect(partsOfSteps(line, const []), isEmpty);
      expect(partsOfSteps(const [LatLng(25, 32)], [corner, unknown]),
          hasLength(2));
    });
  });

  test('zeros and numbers off the map are no place', () {
    expect(pointFrom(0, 0), isNull);
    expect(pointFrom(91, 0), isNull);
    expect(pointFrom(null, 32), isNull);
    expect(pointFrom(25.7, 32.6), const LatLng(25.7, 32.6));
  });

  group('RouteRepository', () {
    test('sends the stops in their order', () async {
      final api = FakeApi((_, __, ___) => {'totalDistance': '2 km'});
      final route =
          await RouteRepository(api: api).routeAlong(const [luxor, karnak]);
      expect(route!.distance, '2 km');
      final (_, path, data) = api.calls.single;
      expect(path, EndPoints.getActivityRoute);
      expect((data! as Map)['waypoints'], [
        {'lat': 25.7, 'lng': 32.64, 'order': 1},
        {'lat': 25.72, 'lng': 32.66, 'order': 2},
      ]);
    });

    test('answers nothing when there is no connection', () async {
      final api = FakeApi((_, __, ___) => throw const SocketException('no'));
      expect(
        await RouteRepository(api: api).routeAlong(const [luxor, karnak]),
        isNull,
      );
    });
  });
}
