import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';

/// A place of the plan that can be shown on a map.
class RouteStop extends Equatable {
  const RouteStop({
    required this.number,
    required this.name,
    required this.point,
  });

  /// The number of the stop in the list of the day, counted from 1.
  final int number;
  final String name;
  final LatLng point;

  @override
  List<Object?> get props => [number, name, point];
}

/// The way along two or more points.
class TripRoute extends Equatable {
  const TripRoute({
    required this.points,
    this.distance = '',
    this.duration = '',
    this.steps = const [],
  });

  /// Reads the answer of the route endpoint for the way along [stops]. When
  /// it has no line to draw, straight lines join the stops.
  factory TripRoute.fromJson(
    Map<String, dynamic> json, {
    required List<LatLng> stops,
  }) {
    final line = readBool(json['canDrawRoute'])
        ? decodePolyline(readString(json['polyline']))
        : const <LatLng>[];
    return TripRoute(
      points: line.length < 2 ? stops : line,
      distance: readString(json['totalDistance']),
      duration: readString(json['totalDuration']),
      steps: [
        for (final step in readMapList(json['steps']))
          if (readString(step['instruction']).trim().isNotEmpty)
            RouteStep.fromJson(step),
      ],
    );
  }

  final List<LatLng> points;

  /// As the server wrote it, such as `4.8 km`. Empty when it did not say.
  final String distance;

  /// As the server wrote it, such as `16 mins`.
  final String duration;
  final List<RouteStep> steps;

  @override
  List<Object?> get props => [points, distance, duration, steps];
}

/// One instruction on the way, such as "Turn right onto Corniche Street".
class RouteStep extends Equatable {
  const RouteStep({required this.instruction, this.distance = '', this.end});

  factory RouteStep.fromJson(Map<String, dynamic> json) => RouteStep(
        instruction: readString(json['instruction']).trim(),
        distance: readString(json['distance']).trim(),
        end: _readPoint(json['endLocation']),
      );

  final String instruction;
  final String distance;
  final LatLng? end;

  static LatLng? _readPoint(Object? value) {
    if (value is! Map) return null;
    final map = readMap(value);
    return pointFrom(
      double.tryParse('${map['lat'] ?? map['latitude']}'),
      double.tryParse('${map['lng'] ?? map['longitude']}'),
    );
  }

  @override
  List<Object?> get props => [instruction, distance, end];
}

/// A point on the earth, or null for numbers that are none. The planner sends
/// zeros for a place that it cannot find.
LatLng? pointFrom(double? latitude, double? longitude) {
  if (latitude == null || longitude == null) return null;
  if (latitude.abs() > 90 || longitude.abs() > 180) return null;
  if (latitude == 0 && longitude == 0) return null;
  return LatLng(latitude, longitude);
}

/// Reads a line in the encoded polyline format of Google. The result is empty
/// when the text is cut off or damaged.
List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var latitude = 0;
  var longitude = 0;

  int? next() {
    var result = 0;
    var shift = 0;
    while (index < encoded.length) {
      final value = encoded.codeUnitAt(index++) - 63;
      if (value < 0 || shift > 30) return null;
      result |= (value & 0x1f) << shift;
      shift += 5;
      if (value < 0x20) return result.isOdd ? ~(result >> 1) : result >> 1;
    }
    return null;
  }

  while (index < encoded.length) {
    final north = next();
    final east = next();
    if (north == null || east == null) return const [];
    latitude += north;
    longitude += east;
    if (latitude.abs() > 90e5 || longitude.abs() > 180e5) return const [];
    points.add(LatLng(latitude / 1e5, longitude / 1e5));
  }
  return points;
}

/// Where a point lies in relation to a line.
class PlaceOnRoute {
  const PlaceOnRoute({
    required this.nearest,
    required this.segment,
    required this.metersAway,
    required this.metersLeft,
  });

  /// The point of the line that is closest.
  final LatLng nearest;

  /// The part of the line that holds [nearest], counted from 0.
  final int segment;
  final double metersAway;

  /// The way along the line from [nearest] to its end.
  final double metersLeft;
}

/// Finds the place on [line] that is closest to [point]. It looks at the
/// whole line and not only at its corners, which can be far apart.
PlaceOnRoute placeOnRoute(LatLng point, List<LatLng> line) {
  assert(line.isNotEmpty, 'A route has at least one point');
  var best = PlaceOnRoute(
    nearest: line.first,
    segment: 0,
    metersAway: metersBetween(point, line.first),
    metersLeft: 0,
  );
  for (var i = 0; i < line.length - 1; i++) {
    final nearest = _nearestOnSegment(point, line[i], line[i + 1]);
    final away = metersBetween(point, nearest);
    if (away < best.metersAway) {
      best = PlaceOnRoute(
        nearest: nearest,
        segment: i,
        metersAway: away,
        metersLeft: 0,
      );
    }
  }
  var left = line.length < 2
      ? 0.0
      : metersBetween(best.nearest, line[best.segment + 1]);
  for (var i = best.segment + 1; i < line.length - 1; i++) {
    left += metersBetween(line[i], line[i + 1]);
  }
  return PlaceOnRoute(
    nearest: best.nearest,
    segment: best.segment,
    metersAway: best.metersAway,
    metersLeft: left,
  );
}

/// The part of [line] that belongs to each of [steps]. Steps share a part when
/// it is not known where the first of them ends.
List<List<LatLng>> partsOfSteps(List<LatLng> line, List<RouteStep> steps) {
  final parts = <List<LatLng>>[];
  var rest = line;
  for (final (index, step) in steps.indexed) {
    final end = step.end;
    final place = end == null ? null : placeOnRoute(end, rest);
    // A line that only joins the stops does not pass the corners.
    final isKnown = place != null && place.metersAway < 45;
    if (!isKnown && index < steps.length - 1) continue;
    final part =
        isKnown ? [...rest.take(place.segment + 1), place.nearest] : rest;
    while (parts.length <= index) {
      parts.add(part);
    }
    if (isKnown) {
      rest = [
        place.nearest,
        ...rest.skip(place.segment + 1).skipWhile((p) => p == place.nearest),
      ];
    }
  }
  return parts;
}

LatLng _nearestOnSegment(LatLng point, LatLng a, LatLng b) {
  // On this scale the earth is flat once the degrees of longitude are
  // shortened.
  final shrink = math.cos(point.latitudeInRad);
  final dx = (b.longitude - a.longitude) * shrink;
  final dy = b.latitude - a.latitude;
  final length = dx * dx + dy * dy;
  if (length == 0) return a;
  final along = ((point.longitude - a.longitude) * shrink * dx +
          (point.latitude - a.latitude) * dy) /
      length;
  final t = along.clamp(0.0, 1.0);
  return LatLng(
    a.latitude + (b.latitude - a.latitude) * t,
    a.longitude + (b.longitude - a.longitude) * t,
  );
}

double metersBetween(LatLng a, LatLng b) => const Haversine().distance(a, b);
