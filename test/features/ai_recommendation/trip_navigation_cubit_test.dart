import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/route_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/data/services/navigation_voice.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_navigation_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_route.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';

/// Answers with a straight line and remembers what was asked.
class _Routes implements RouteRepository {
  final List<List<LatLng>> asked = [];
  bool isOffline = false;

  /// Answered instead of a straight line.
  TripRoute? route;
  Completer<void>? wait;

  @override
  Future<TripRoute?> routeAlong(List<LatLng> stops) async {
    asked.add(stops);
    final offline = isOffline;
    await wait?.future;
    if (offline) return null;
    if (route case final route?) return route;
    return TripRoute(
      points: stops,
      steps: [RouteStep(instruction: 'Go to ${stops.last.latitude}')],
    );
  }
}

class _Location implements LocationService {
  LocationPoint start = const LocationPoint(latitude: 25.70, longitude: 32.64);
  LocationFailureReason? failure;
  final StreamController<LocationPoint> positions =
      StreamController.broadcast(sync: true);

  @override
  Future<bool> isAllowed() async => failure == null;

  @override
  Future<LocationPoint> getCurrentLocation() async {
    if (failure case final reason?) {
      throw LocationServiceException(reason: reason, message: '');
    }
    return start;
  }

  @override
  Stream<LocationPoint> watchLocation() => positions.stream;

  @override
  Future<void> openSettings() async {}

  void moveTo(double latitude, [double longitude = 32.64]) =>
      positions.add(LocationPoint(latitude: latitude, longitude: longitude));
}

class _Voice implements NavigationVoice {
  @override
  bool isMuted = false;
  final List<String> spoken = [];

  @override
  Future<void> speak(String text) async {
    if (!isMuted) spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  const stops = [
    RouteStop(number: 1, name: 'Karnak', point: LatLng(25.72, 32.64)),
    RouteStop(number: 3, name: 'Museum', point: LatLng(25.74, 32.64)),
  ];
  final dayRoute = TripRoute(points: [for (final stop in stops) stop.point]);
  late _Routes routes;
  late _Location location;
  late _Voice voice;
  late DateTime now;
  late TripNavigationCubit cubit;
  late List<NavigationNoticeKind> notices;

  TripNavigationCubit create({int firstTarget = 0}) {
    final cubit = TripNavigationCubit(
      stops: stops,
      dayRoute: dayRoute,
      routes: routes,
      location: location,
      voice: voice,
      firstTarget: firstTarget,
      now: () => now,
    );
    notices = [];
    NavigationNotice? last;
    cubit.stream.listen((state) {
      if (state.notice == null || state.notice == last) return;
      last = state.notice;
      notices.add(last!.kind);
    });
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() {
    routes = _Routes();
    location = _Location();
    voice = _Voice();
    now = DateTime(2026, 12, 26, 9);
    cubit = create();
  });

  Future<void> answers() => Future<void>.delayed(Duration.zero);

  test('leads from where the traveler is to the first stop', () async {
    await cubit.start();
    expect(cubit.state.isNavigating, isTrue);
    expect(cubit.state.isFollowing, isTrue);
    expect(cubit.target.name, 'Karnak');
    expect(routes.asked.single, [const LatLng(25.70, 32.64), stops[0].point]);
    expect(cubit.state.metersLeft, closeTo(2222, 10));
    expect(cubit.state.timeLeft!.inSeconds, greaterThan(0));
    expect(voice.spoken, ['Go to 25.72']);
  });

  test('begins with the first stop that is not visited', () async {
    cubit = create(firstTarget: 1);
    await cubit.start();
    expect(cubit.target.name, 'Museum');
  });

  test('goes on to the next stop and ends at the last one', () async {
    await cubit.start();
    location.moveTo(25.7199);
    await answers();
    expect(cubit.target.name, 'Museum');
    expect(routes.asked.last.last, stops[1].point);
    expect(notices, [NavigationNoticeKind.reachedStop]);

    location.moveTo(25.7399);
    await answers();
    expect(cubit.state.isNavigating, isFalse);
    expect(cubit.state.route, dayRoute);
    expect(notices.last, NavigationNoticeKind.arrived);
  });

  test('finds a new way to the same stop after a wrong turn', () async {
    await cubit.start();
    // 60 meters beside the line is still the same road.
    location.moveTo(25.71, 32.6406);
    await answers();
    expect(routes.asked, hasLength(1));

    location.moveTo(25.71, 32.65);
    await answers();
    expect(routes.asked.last, [const LatLng(25.71, 32.65), stops[0].point]);
    expect(cubit.target.name, 'Karnak');
    expect(cubit.state.isRerouting, isFalse);
    expect(notices, [NavigationNoticeKind.rerouted]);
  });

  test('goes on when the position of a corner was missing', () async {
    // North for a kilometre, then east, then north to the stop.
    routes.route = const TripRoute(
      points: [
        LatLng(25.70, 32.64),
        LatLng(25.71, 32.64),
        LatLng(25.71, 32.65),
        LatLng(25.72, 32.65),
      ],
      steps: [
        RouteStep(instruction: 'North', end: LatLng(25.71, 32.64)),
        RouteStep(instruction: 'East', end: LatLng(25.71, 32.65)),
        RouteStep(instruction: 'North again', end: LatLng(25.72, 32.65)),
      ],
    );
    await cubit.start();
    expect(voice.spoken, ['North']);
    location.moveTo(25.705);
    expect(cubit.state.step, 0);

    // A tunnel: the next position is well past the corner.
    location.moveTo(25.71, 32.645);
    expect(cubit.state.currentStep!.instruction, 'East');
    expect(voice.spoken, ['North', 'East']);

    // Two corners at once.
    await cubit.stop();
    await cubit.start();
    location.moveTo(25.715, 32.65);
    expect(cubit.state.currentStep!.instruction, 'North again');
    expect(routes.asked, hasLength(2));
  });

  test('asks once and not for every position', () async {
    await cubit.start();
    routes.wait = Completer();
    for (var i = 0; i < 5; i++) {
      location.moveTo(25.71 + i / 10000, 32.65);
      await answers();
    }
    expect(routes.asked, hasLength(2));
    expect(cubit.state.isRerouting, isTrue);
    routes.wait!.complete();
    await answers();
    expect(cubit.state.isRerouting, isFalse);
  });

  test('waits a while after a request that failed', () async {
    await cubit.start();
    routes.isOffline = true;
    location.moveTo(25.7199);
    await answers();
    location.moveTo(25.7199);
    await answers();
    expect(routes.asked, hasLength(2));
    expect(notices, [NavigationNoticeKind.nextStopFailed]);
    expect(cubit.target.name, 'Karnak');

    routes.isOffline = false;
    now = now.add(const Duration(seconds: 16));
    location.moveTo(25.7199);
    await answers();
    expect(cubit.target.name, 'Museum');
  });

  test('an answer that comes after stopping changes nothing', () async {
    await cubit.start();
    routes.wait = Completer();
    location.moveTo(25.71, 32.65);
    await answers();
    await cubit.stop();
    routes.wait!.complete();
    await answers();
    expect(cubit.state.isNavigating, isFalse);
    expect(cubit.state.isRerouting, isFalse);
    expect(cubit.state.route, dayRoute);
  });

  test('says why it cannot start', () async {
    for (final (reason, kind) in [
      (LocationFailureReason.serviceDisabled, NavigationNoticeKind.locationOff),
      (
        LocationFailureReason.permissionDenied,
        NavigationNoticeKind.permissionDenied
      ),
      (
        LocationFailureReason.permissionDeniedForever,
        NavigationNoticeKind.permissionBlocked
      ),
    ]) {
      location.failure = reason;
      await cubit.start();
      expect(cubit.state.notice!.kind, kind);
      expect(cubit.state.isBusy, isFalse);
    }
    location.failure = null;
    routes.isOffline = true;
    await cubit.start();
    expect(cubit.state.notice!.kind, NavigationNoticeKind.noRoute);
    expect(cubit.state.isNavigating, isFalse);
  });

  test('says an instruction again when the voice comes back', () async {
    await cubit.start();
    cubit.toggleMute();
    expect(cubit.state.isMuted, isTrue);
    cubit.toggleMute();
    expect(voice.spoken, ['Go to 25.72', 'Go to 25.72']);
  });

  test('nothing happens after the page was closed', () async {
    await cubit.start();
    routes.wait = Completer();
    location.moveTo(25.71, 32.65);
    await answers();
    await cubit.close();
    routes.wait!.complete();
    await answers();
    expect(location.positions.hasListener, isFalse);
  });
}
