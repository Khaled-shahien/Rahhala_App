import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/distance.dart';
import 'package:rahhala_app/core/localization/duration_text.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/widgets/map_layers.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_navigation_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/day_map.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';

/// The route of one day on a large map, with guidance from stop to stop.
class RouteMapScreen extends StatelessWidget {
  const RouteMapScreen({
    super.key,
    required this.stops,
    required this.route,
    this.firstTarget = 0,
  });

  final List<RouteStop> stops;
  final TripRoute route;
  final int firstTarget;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => TripNavigationCubit(
          stops: stops,
          dayRoute: route,
          firstTarget: firstTarget,
          routes: sl(),
          location: sl(),
          voice: sl(),
        ),
        child: const _RouteMapView(),
      );
}

class _RouteMapView extends StatefulWidget {
  const _RouteMapView();

  @override
  State<_RouteMapView> createState() => _RouteMapViewState();
}

class _RouteMapViewState extends State<_RouteMapView>
    with SingleTickerProviderStateMixin {
  static const double _streetZoom = 16;

  final MapController _map = MapController();
  late final AnimationController _camera = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..addListener(_moveCamera);

  LatLng? _from;
  LatLng? _to;
  double _fromZoom = 0;
  bool _isMapReady = false;

  @override
  void dispose() {
    _camera.dispose();
    _map.dispose();
    super.dispose();
  }

  void _moveCamera() {
    final t = Curves.easeInOut.transform(_camera.value);
    _map.move(
      LatLng(
        _from!.latitude + (_to!.latitude - _from!.latitude) * t,
        _from!.longitude + (_to!.longitude - _from!.longitude) * t,
      ),
      _fromZoom + (_streetZoom - _fromZoom) * t,
    );
  }

  void _goTo(LatLng point) {
    if (!_isMapReady) return;
    _from = _map.camera.center;
    _fromZoom = _map.camera.zoom;
    _to = point;
    MediaQuery.disableAnimationsOf(context)
        ? _camera.value = 1
        : _camera.forward(from: 0);
  }

  void _onNotice(NavigationNotice notice) {
    final l10n = context.l10n;
    final cubit = context.read<TripNavigationCubit>();
    final (text, kind) = switch (notice.kind) {
      NavigationNoticeKind.locationOff => (
          l10n.tripNavGpsDisabled,
          NoticeKind.error
        ),
      NavigationNoticeKind.permissionDenied => (
          l10n.tripNavPermissionDenied,
          NoticeKind.error
        ),
      NavigationNoticeKind.permissionBlocked => (
          l10n.tripNavPermissionDeniedForever,
          NoticeKind.error
        ),
      NavigationNoticeKind.noLocation => (
          l10n.tripNavLocationUnavailable,
          NoticeKind.error
        ),
      NavigationNoticeKind.noRoute => (l10n.tripNavNoRoute, NoticeKind.error),
      NavigationNoticeKind.updatesFailed => (
          l10n.tripNavLiveUpdatesFailed,
          NoticeKind.error
        ),
      NavigationNoticeKind.nextStopFailed => (
          l10n.tripNavNextLegFailed,
          NoticeKind.error
        ),
      NavigationNoticeKind.reachedStop => (
          l10n.tripNavNextStop(isolate(cubit.target.name)),
          NoticeKind.success
        ),
      NavigationNoticeKind.arrived => (l10n.tripNavArrived, NoticeKind.success),
      NavigationNoticeKind.rerouted => (
          l10n.tripNavRouteRecalculated,
          NoticeKind.info
        ),
    };
    showAppNotification(
      context: context,
      title: text,
      kind: kind,
      actionLabel: l10n.openSettings,
      onAction: notice.kind == NavigationNoticeKind.permissionBlocked
          ? sl<LocationService>().openSettings
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TripNavigationCubit, TripNavigationState>(
          listenWhen: (before, now) =>
              now.notice != null && now.notice != before.notice,
          listener: (_, state) => _onNotice(state.notice!),
        ),
        BlocListener<TripNavigationCubit, TripNavigationState>(
          listenWhen: (before, now) =>
              now.isFollowing &&
              now.position != null &&
              (now.position != before.position || !before.isFollowing),
          listener: (_, state) => _goTo(state.position!),
        ),
      ],
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  _buildMap(context),
                  const MapAttribution(
                    alignment: AlignmentDirectional.bottomStart,
                  ),
                  const PositionedDirectional(
                    end: 12,
                    bottom: 12,
                    child: _MapButtons(),
                  ),
                  const SafeArea(child: _TopBar()),
                ],
              ),
            ),
            const _BottomPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(BuildContext context) {
    final cubit = context.read<TripNavigationCubit>();
    return BlocBuilder<TripNavigationCubit, TripNavigationState>(
      builder: (context, state) {
        final position = state.position;
        final points = [
          ...state.route.points,
          for (final stop in cubit.stops) stop.point,
        ];
        return FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCameraFit: fitRoute(points, padding: 72),
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            onMapReady: () => _isMapReady = true,
            onPositionChanged: (_, hasGesture) {
              if (!hasGesture) return;
              _camera.stop();
              cubit.lookAround();
            },
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            const MapTiles(),
            if (state.isNavigating)
              RouteLine(points: cubit.dayRoute.points, isQuiet: true),
            RouteLine(points: _pointsAhead(state)),
            StopMarkers(
              stops: cubit.stops,
              target: state.isNavigating ? state.target : null,
            ),
            if (position != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: position,
                    width: 26,
                    height: 26,
                    child: const _Here(),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  /// The part of the way that is still to go.
  static List<LatLng> _pointsAhead(TripNavigationState state) {
    final position = state.position;
    final points = state.route.points;
    if (!state.isNavigating || position == null || points.length < 2) {
      return points;
    }
    final place = placeOnRoute(position, points);
    return [place.nearest, ...points.skip(place.segment + 1)];
  }
}

/// Where the traveler is.
class _Here extends StatelessWidget {
  const _Here();

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l10n.nearbyYouAreHere,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 6),
            ],
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Material(
          color: theme.colorScheme.surface,
          elevation: 2,
          borderRadius: BorderRadius.circular(18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const BackButtonIcon(),
              ),
              BlocBuilder<TripNavigationCubit, TripNavigationState>(
                builder: (context, state) {
                  if (!state.isNavigating) return const SizedBox.shrink();
                  final step = state.currentStep;
                  final instruction = state.isRerouting
                      ? l10n.tripNavRerouting
                      : step?.instruction ?? l10n.tripNavFollowRoute;
                  return Flexible(
                    child: Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(4, 10, 16, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              instruction,
                              textDirection: textDirectionOf(instruction),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          if (step != null &&
                              step.distance.isNotEmpty &&
                              !state.isRerouting)
                            Text(
                              l10n.tripNavContinueFor(
                                isolate(serverDistance(l10n, step.distance)),
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapButtons extends StatelessWidget {
  const _MapButtons();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final cubit = context.read<TripNavigationCubit>();
    final style = IconButton.styleFrom(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      disabledBackgroundColor: colors.surface,
      minimumSize: const Size.square(48),
      elevation: 2,
      shadowColor: Colors.black,
    );
    return BlocBuilder<TripNavigationCubit, TripNavigationState>(
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.isNavigating) ...[
            IconButton(
              onPressed: cubit.toggleMute,
              tooltip: state.isMuted ? l10n.tripNavUnmute : l10n.tripNavMute,
              style: style,
              icon: Icon(
                state.isMuted
                    ? Icons.volume_off_outlined
                    : Icons.volume_up_outlined,
              ),
            ),
            const SizedBox(height: 10),
          ],
          IconButton(
            onPressed: state.isBusy ? null : cubit.locate,
            tooltip: l10n.tripNavRecenter,
            style: style,
            icon: Icon(
              state.isFollowing
                  ? Icons.my_location_rounded
                  : Icons.location_searching_rounded,
              color: state.isFollowing ? colors.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cubit = context.read<TripNavigationCubit>();
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: BlocBuilder<TripNavigationCubit, TripNavigationState>(
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.isNavigating
                          ? cubit.target.name
                          : l10n.tripStopsCount(cubit.stops.length),
                      textDirection: state.isNavigating
                          ? textDirectionOf(cubit.target.name)
                          : null,
                      textAlign: TextAlign.start,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      _facts(context, state),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.isNavigating)
                      OutlinedButton.icon(
                        onPressed: cubit.stop,
                        icon: const Icon(Icons.stop_circle_outlined),
                        label: Text(l10n.tripNavEnd),
                      )
                    else
                      FilledButton.icon(
                        onPressed: state.isBusy ? null : cubit.start,
                        icon: state.isBusy
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Icon(Icons.navigation_outlined),
                        label: Text(l10n.tripNavStart),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Distance and time: what is left, or the whole day before the start.
  static String _facts(BuildContext context, TripNavigationState state) {
    final l10n = context.l10n;
    final meters = state.metersLeft;
    final time = state.timeLeft;
    if (state.isNavigating && meters != null && time != null) {
      return '${distanceText(l10n, meters)} · ${durationText(l10n, time)}';
    }
    final duration = parseDuration(state.route.duration);
    return [
      if (state.route.distance.isNotEmpty)
        serverDistance(l10n, state.route.distance),
      if (duration != null)
        durationText(l10n, duration)
      else if (state.route.duration.isNotEmpty)
        isolate(state.route.duration),
    ].join(' · ');
  }
}
