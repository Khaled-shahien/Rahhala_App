import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/map_layers.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/route_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/route_map_screen.dart';

/// Shows the whole of [points] on a map that is opened.
CameraFit fitRoute(List<LatLng> points, {double padding = 36}) =>
    CameraFit.coordinates(
      coordinates: points,
      padding: EdgeInsets.all(padding),
      maxZoom: 15,
    );

/// The stops of a day with their numbers.
class StopMarkers extends StatelessWidget {
  const StopMarkers({super.key, required this.stops, this.target});

  final List<RouteStop> stops;

  /// Index of the stop that stands out.
  final int? target;

  @override
  Widget build(BuildContext context) => MarkerLayer(
        markers: [
          for (final (index, stop) in stops.indexed)
            Marker(
              point: stop.point,
              width: 34,
              height: 34,
              child: Semantics(
                label: '${stop.number}. ${stop.name}',
                excludeSemantics: true,
                child: MapPin(
                  isSelected: target == null || target == index,
                  child: Text('${stop.number}'),
                ),
              ),
            ),
        ],
      );
}

/// The line of a route, readable on a light and a dark map.
class RouteLine extends StatelessWidget {
  const RouteLine({super.key, required this.points, this.isQuiet = false});

  final List<LatLng> points;

  /// For the part that is not driven at the moment.
  final bool isQuiet;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (points.length < 2) return const SizedBox.shrink();
    return PolylineLayer(
      polylines: [
        Polyline(
          points: points,
          strokeWidth: isQuiet ? 4 : 5,
          borderStrokeWidth: isQuiet ? 0 : 2,
          borderColor: colors.surface,
          color:
              isQuiet ? colors.primary.withValues(alpha: 0.45) : colors.primary,
        ),
      ],
    );
  }
}

/// A small map of the stops of a day. It opens the large one.
class DayMap extends StatefulWidget {
  const DayMap({super.key, required this.stops, this.firstTarget = 0});

  final List<RouteStop> stops;

  /// Index of the stop to go to first.
  final int firstTarget;

  @override
  State<DayMap> createState() => _DayMapState();
}

class _DayMapState extends State<DayMap> {
  late TripRoute _route =
      TripRoute(points: [for (final stop in widget.stops) stop.point]);

  @override
  void initState() {
    super.initState();
    if (widget.stops.length > 1) _loadRoute();
  }

  Future<void> _loadRoute() async {
    final route = await sl<RouteRepository>().routeAlong(_route.points);
    if (route != null && mounted) setState(() => _route = route);
  }

  void _open() => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RouteMapScreen(
            stops: widget.stops,
            route: _route,
            firstTarget: widget.firstTarget,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final points = [for (final stop in widget.stops) stop.point];
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 190,
        child: Stack(
          children: [
            // Moving this map would get in the way of scrolling the page.
            IgnorePointer(
              child: ExcludeSemantics(
                child: FlutterMap(
                  options: MapOptions(
                    initialCameraFit: fitRoute(points),
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    const MapTiles(),
                    RouteLine(points: _route.points),
                    StopMarkers(stops: widget.stops),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: Semantics(
                button: true,
                label: context.l10n.tripOpenRouteMap,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: _open),
                ),
              ),
            ),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Material(
                    color: Theme.of(context).colorScheme.surface,
                    shape: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.open_in_full_rounded, size: 18),
                    ),
                  ),
                ),
              ),
            ),
            const MapAttribution(),
          ],
        ),
      ),
    );
  }
}
