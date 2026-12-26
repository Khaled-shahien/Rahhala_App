import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/route_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/data/services/navigation_voice.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';

enum NavigationNoticeKind {
  locationOff,
  permissionDenied,
  permissionBlocked,
  noLocation,
  noRoute,
  updatesFailed,
  nextStopFailed,
  reachedStop,
  arrived,
  rerouted,
}

/// Something to tell the traveler once. Two notices are never equal, so the
/// same text is shown again when it happens again.
class NavigationNotice {
  NavigationNotice(this.kind);

  final NavigationNoticeKind kind;
}

class TripNavigationState extends Equatable {
  const TripNavigationState({
    required this.route,
    this.position,
    this.target = 0,
    this.step = 0,
    this.metersLeft,
    this.timeLeft,
    this.isNavigating = false,
    this.isFollowing = false,
    this.isBusy = false,
    this.isRerouting = false,
    this.isMuted = false,
    this.notice,
  });

  /// The way through all stops, or the way to the next stop while navigating.
  final TripRoute route;
  final LatLng? position;

  /// Index of the stop that the traveler is on the way to.
  final int target;

  /// Index of the instruction that comes next.
  final int step;
  final double? metersLeft;
  final Duration? timeLeft;
  final bool isNavigating;

  /// Whether the map moves along with the traveler.
  final bool isFollowing;

  /// The position or the first route is being looked up.
  final bool isBusy;
  final bool isRerouting;
  final bool isMuted;
  final NavigationNotice? notice;

  RouteStep? get currentStep => route.steps.isEmpty
      ? null
      : route.steps[step.clamp(0, route.steps.length - 1)];

  TripNavigationState copyWith({
    TripRoute? route,
    LatLng? position,
    int? target,
    int? step,
    double? metersLeft,
    Duration? timeLeft,
    bool? isNavigating,
    bool? isFollowing,
    bool? isBusy,
    bool? isRerouting,
    bool? isMuted,
    NavigationNotice? notice,
  }) =>
      TripNavigationState(
        route: route ?? this.route,
        position: position ?? this.position,
        target: target ?? this.target,
        step: step ?? this.step,
        metersLeft: metersLeft ?? this.metersLeft,
        timeLeft: timeLeft ?? this.timeLeft,
        isNavigating: isNavigating ?? this.isNavigating,
        isFollowing: isFollowing ?? this.isFollowing,
        isBusy: isBusy ?? this.isBusy,
        isRerouting: isRerouting ?? this.isRerouting,
        isMuted: isMuted ?? this.isMuted,
        notice: notice ?? this.notice,
      );

  @override
  List<Object?> get props => [
        route,
        position,
        target,
        step,
        metersLeft,
        timeLeft,
        isNavigating,
        isFollowing,
        isBusy,
        isRerouting,
        isMuted,
        notice,
      ];
}

/// Leads the traveler from stop to stop of one day.
class TripNavigationCubit extends Cubit<TripNavigationState> {
  TripNavigationCubit({
    required this.stops,
    required this.dayRoute,
    required RouteRepository routes,
    required LocationService location,
    required NavigationVoice voice,
    this.firstTarget = 0,
    DateTime Function() now = DateTime.now,
  })  : assert(stops.isNotEmpty, 'There is nowhere to go'),
        _routes = routes,
        _location = location,
        _voice = voice,
        _now = now,
        super(TripNavigationState(route: dayRoute, isMuted: voice.isMuted));

  /// Further away from the line than this is another road.
  static const double offRouteMeters = 90;
  static const double _arrivedMeters = 30;
  static const double _stepDoneMeters = 45;

  /// About 50 km/h, for a car that stands still at the moment.
  static const double _usualSpeed = 13.9;

  /// The pause after a route request that failed.
  static const Duration _retryAfter = Duration(seconds: 15);

  final List<RouteStop> stops;

  /// The way through all [stops].
  final TripRoute dayRoute;

  /// Index of the stop to begin with, such as the first that is not visited.
  final int firstTarget;
  final RouteRepository _routes;
  final LocationService _location;
  final NavigationVoice _voice;
  final DateTime Function() _now;

  StreamSubscription<LocationPoint>? _positions;
  bool _isAsking = false;
  DateTime? _failedAt;

  /// The part of the way that belongs to each instruction.
  List<List<LatLng>> _parts = const [];

  /// Rises with every start and stop, so that a late answer is not used.
  int _journey = 0;

  RouteStop get target => stops[state.target.clamp(0, stops.length - 1)];

  /// Shows where the traveler is and follows from then on.
  Future<void> locate() async {
    if (state.isBusy) return;
    final position = await _findPosition();
    if (position == null || isClosed) return;
    _watch();
    emit(state.copyWith(isBusy: false, position: position, isFollowing: true));
  }

  Future<void> start() async {
    if (state.isBusy || state.isNavigating) return;
    final position = await _findPosition();
    if (position == null || isClosed) return;
    emit(state.copyWith(position: position));

    final target = firstTarget.clamp(0, stops.length - 1);
    final route = await _routes.routeAlong([position, stops[target].point]);
    if (isClosed) return;
    if (route == null) {
      emit(state.copyWith(
        isBusy: false,
        notice: NavigationNotice(NavigationNoticeKind.noRoute),
      ));
      return;
    }
    _journey++;
    _failedAt = null;
    _watch();
    emit(state.copyWith(isBusy: false, isNavigating: true, isFollowing: true));
    _follow(route, target: target);
  }

  Future<void> stop() async {
    if (!state.isNavigating) return;
    await _end(null);
  }

  /// The traveler moved the map by hand.
  void lookAround() {
    if (state.isFollowing) emit(state.copyWith(isFollowing: false));
  }

  void toggleMute() {
    _voice.isMuted = !_voice.isMuted;
    emit(state.copyWith(isMuted: _voice.isMuted));
    if (_voice.isMuted) {
      unawaited(_voice.stop());
    } else {
      _speak();
    }
  }

  Future<LatLng?> _findPosition() async {
    emit(state.copyWith(isBusy: true));
    try {
      return _latLng(await _location.getCurrentLocation());
    } catch (error) {
      if (isClosed) return null;
      final reason = error is LocationServiceException
          ? error.reason
          : LocationFailureReason.unavailable;
      emit(state.copyWith(
        isBusy: false,
        notice: NavigationNotice(switch (reason) {
          LocationFailureReason.serviceDisabled =>
            NavigationNoticeKind.locationOff,
          LocationFailureReason.permissionDenied =>
            NavigationNoticeKind.permissionDenied,
          LocationFailureReason.permissionDeniedForever =>
            NavigationNoticeKind.permissionBlocked,
          LocationFailureReason.unavailable => NavigationNoticeKind.noLocation,
        }),
      ));
      return null;
    }
  }

  void _watch() {
    _positions ??= _location.watchLocation().listen(
      _onPosition,
      onError: (Object error) {
        AppLogger.instance.w('No live position', error: error);
        if (isClosed) return;
        emit(state.copyWith(
          notice: NavigationNotice(NavigationNoticeKind.updatesFailed),
        ));
      },
    );
  }

  void _onPosition(LocationPoint point) {
    if (isClosed) return;
    final position = _latLng(point);
    if (!state.isNavigating) {
      emit(state.copyWith(position: position));
      return;
    }
    _measure(position, speed: point.speed);
    final place = placeOnRoute(position, state.route.points);
    if (place.metersAway > offRouteMeters) {
      unawaited(_reroute(position));
    } else if (place.metersLeft <= _arrivedMeters) {
      unawaited(_reachStop(position));
    }
  }

  void _measure(LatLng position, {double speed = 0}) {
    final place = placeOnRoute(position, state.route.points);
    final before = state.step;
    final pace = speed > 1.2 ? speed : _usualSpeed;
    emit(state.copyWith(
      position: position,
      metersLeft: place.metersLeft,
      timeLeft: Duration(seconds: (place.metersLeft / pace).round()),
      step: _stepAt(position),
    ));
    if (state.step != before) _speak();
  }

  int _stepAt(LatLng position) {
    final steps = state.route.steps;
    var index = state.step;
    // The position of a corner can be missing, in a tunnel or during a call.
    // The traveler is then on the part of a later instruction.
    if (index < _parts.length && !_isOn(_parts[index], position)) {
      final later = _parts.indexWhere((part) => _isOn(part, position), index);
      if (later >= 0) index = later;
    }
    while (index < steps.length - 1) {
      final end = steps[index].end;
      if (end == null || metersBetween(position, end) > _stepDoneMeters) break;
      index++;
    }
    return index;
  }

  static bool _isOn(List<LatLng> part, LatLng position) =>
      placeOnRoute(position, part).metersAway <= _stepDoneMeters;

  Future<void> _reachStop(LatLng position) async {
    if (state.target >= stops.length - 1) {
      return _end(NavigationNotice(NavigationNoticeKind.arrived));
    }
    final next = state.target + 1;
    final route = await _ask(position, stops[next]);
    if (route == null) return;
    _follow(
      route,
      target: next,
      notice: NavigationNotice(NavigationNoticeKind.reachedStop),
    );
  }

  Future<void> _reroute(LatLng position) async {
    if (_isAsking || _mustWait) return;
    emit(state.copyWith(isRerouting: true));
    final route = await _ask(position, target);
    if (isClosed) return;
    emit(state.copyWith(isRerouting: false));
    if (route == null) return;
    _follow(
      route,
      target: state.target,
      notice: NavigationNotice(NavigationNoticeKind.rerouted),
    );
  }

  bool get _mustWait {
    final failedAt = _failedAt;
    return failedAt != null && _now().difference(failedAt) < _retryAfter;
  }

  /// The way to [stop], or null when there is none or it is not needed any
  /// more. Every new position leads here, so only one request is sent at a
  /// time and a failed one is not repeated at once.
  Future<TripRoute?> _ask(LatLng from, RouteStop stop) async {
    if (_isAsking || _mustWait) return null;
    final journey = _journey;
    _isAsking = true;
    final route = await _routes.routeAlong([from, stop.point]);
    _isAsking = false;
    if (isClosed || journey != _journey) return null;
    if (route == null) {
      _failedAt = _now();
      emit(state.copyWith(
        isRerouting: false,
        notice: NavigationNotice(NavigationNoticeKind.nextStopFailed),
      ));
      return null;
    }
    _failedAt = null;
    return route;
  }

  void _follow(TripRoute route,
      {required int target, NavigationNotice? notice}) {
    _parts = partsOfSteps(route.points, route.steps);
    emit(state.copyWith(route: route, target: target, step: 0, notice: notice));
    final position = state.position;
    if (position != null) _measure(position);
    // A first step that is done at once was already read by [_measure].
    if (state.step == 0) _speak();
  }

  Future<void> _end(NavigationNotice? notice) async {
    _journey++;
    emit(TripNavigationState(
      route: dayRoute,
      position: state.position,
      isMuted: state.isMuted,
      notice: notice ?? state.notice,
    ));
    await _release();
  }

  Future<void> _release() async {
    final positions = _positions;
    _positions = null;
    await Future.wait([
      if (positions != null) positions.cancel(),
      _voice.stop(),
    ]);
  }

  void _speak() {
    if (!state.isNavigating) return;
    unawaited(_voice.speak(state.currentStep?.instruction ?? ''));
  }

  static LatLng _latLng(LocationPoint point) =>
      LatLng(point.latitude, point.longitude);

  @override
  Future<void> close() async {
    await _release();
    return super.close();
  }
}
