import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/features/home/domain/repositories/home_repository.dart';
import 'package:rahhala_app/features/home/presentation/details_cubit/place_details_state.dart';

class PlaceDetailsCubit extends Cubit<PlaceDetailsState> {
  PlaceDetailsCubit(this.repository) : super(PlaceDetailsInitial());

  final HomeRepository repository;

  /// Loads the place. When it is already shown it stays on the screen while a
  /// newer copy is on its way, and also when that copy cannot be loaded.
  Future<void> getPlaceDetails(String id) async {
    final shown = state;
    if (shown is! PlaceDetailsSuccess) emit(PlaceDetailsLoading());
    try {
      final result = await repository.getPlaceDetails(id);
      if (isClosed) return;
      emit(PlaceDetailsSuccess(result));
    } catch (e) {
      if (isClosed || shown is PlaceDetailsSuccess) return;
      final failure = failureFromError(e);
      emit(PlaceDetailsError(
        failure.isConnectivity
            ? failure.message
            : AppMessages.current.errorPlaceDetailsLoadFailed,
      ));
    }
  }
}
