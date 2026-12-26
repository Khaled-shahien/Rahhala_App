import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/features/nearby/domain/cubit/nearby_state.dart';
import 'package:rahhala_app/features/nearby/domain/repositories/nearby_repository.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';

class NearbyCubit extends Cubit<NearbyState> {
  final NearbyRepository repository;
  final LocationService locationService;

  NearbyCubit({
    required this.repository,
    required this.locationService,
  }) : super(NearbyInitial());

  /// Shows the places at once to someone who allowed the location before.
  /// Everybody else first reads what it is for.
  Future<void> loadIfAllowed() async {
    final bool isAllowed;
    try {
      isAllowed = await locationService.isAllowed();
    } catch (error) {
      AppLogger.instance.w('Cannot read the location permission', error: error);
      return;
    }
    if (isAllowed && !isClosed && state is NearbyInitial) {
      await requestLocationAndLoad();
    }
  }

  Future<void> requestLocationAndLoad() async {
    emit(NearbyLocationLoading());
    try {
      final position = await locationService.getCurrentLocation();
      if (isClosed) return;

      emit(NearbyPlacesLoading(
        latitude: position.latitude,
        longitude: position.longitude,
      ));

      final response = await repository.getNearbyPlaces(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (isClosed) return;

      emit(NearbyPlacesLoaded(
        response: response,
        latitude: position.latitude,
        longitude: position.longitude,
      ));
    } on LocationServiceException catch (e) {
      if (isClosed) return;
      switch (e.reason) {
        case LocationFailureReason.permissionDenied:
          emit(NearbyLocationDenied());
          break;
        case LocationFailureReason.permissionDeniedForever:
          emit(NearbyLocationPermanentlyDenied());
          break;
        case LocationFailureReason.serviceDisabled:
        case LocationFailureReason.unavailable:
          emit(NearbyError(message: e.message));
          break;
      }
    } catch (e) {
      if (isClosed) return;
      emit(NearbyError(message: failureFromError(e).message));
    }
  }

  void filterByCategory(String category) {
    final current = state;
    if (current is NearbyPlacesLoaded) {
      emit(current.copyWith(selectedCategory: category));
    }
  }
}
