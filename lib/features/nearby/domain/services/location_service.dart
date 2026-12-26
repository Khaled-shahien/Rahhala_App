enum LocationFailureReason {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

class LocationPoint {
  const LocationPoint({
    required this.latitude,
    required this.longitude,
    this.speed = 0,
  });

  final double latitude;
  final double longitude;

  /// In meters per second, 0 when it is not known.
  final double speed;
}

class LocationServiceException implements Exception {
  const LocationServiceException({
    required this.reason,
    required this.message,
  });

  final LocationFailureReason reason;
  final String message;

  @override
  String toString() => message;
}

abstract class LocationService {
  /// Whether the position can be read without a question to the traveler.
  Future<bool> isAllowed();

  /// Throws a [LocationServiceException] that says why there is no answer.
  Future<LocationPoint> getCurrentLocation();

  /// The position on the way, again and again. Ask for
  /// [getCurrentLocation] first, which also asks for the permission.
  Stream<LocationPoint> watchLocation();

  /// Opens the settings of the app, where the permission can be given back.
  Future<void> openSettings();
}
