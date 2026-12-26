import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/core/network/api_consumer.dart';
import 'package:rahhala_app/core/network/end_points.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';

/// Finds the way by car between points.
class RouteRepository {
  const RouteRepository({required ApiConsumer api}) : _api = api;

  final ApiConsumer _api;

  /// The way along [stops], in their order, or null when there is no answer.
  Future<TripRoute?> routeAlong(List<LatLng> stops) async {
    try {
      final answer = await _api.post(
        EndPoints.getActivityRoute,
        data: {
          'travelMode': 'driving',
          'waypoints': [
            for (final (index, stop) in stops.indexed)
              {
                'lat': stop.latitude,
                'lng': stop.longitude,
                'order': index + 1,
              },
          ],
        },
      );
      if (answer is! Map) return null;
      return TripRoute.fromJson(readMap(answer), stops: stops);
    } catch (error, stackTrace) {
      AppLogger.instance.w(
        'The route could not be loaded',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
