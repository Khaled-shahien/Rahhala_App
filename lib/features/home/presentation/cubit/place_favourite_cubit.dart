import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/features/home/domain/favourite_changes.dart';
import 'package:rahhala_app/features/home/domain/repositories/home_repository.dart';

/// The heart of one place, on the page of that place.
class PlaceFavouriteCubit extends Cubit<bool> {
  PlaceFavouriteCubit(
    this._repository,
    this._changes, {
    required this.placeId,
    required bool isFavourite,
  }) : super(isFavourite);

  final HomeRepository _repository;
  final FavouriteChanges _changes;
  final String placeId;
  bool _isBusy = false;

  /// Shows the new heart at once and takes it back when the server refuses.
  /// Returns whether the change was kept.
  Future<bool> toggle() async {
    if (_isBusy) return true;
    _isBusy = true;
    final wasFavourite = state;
    emit(!wasFavourite);
    try {
      if (wasFavourite) {
        await _repository.removeFavourite(placeId);
      } else {
        await _repository.addFavourite(placeId);
      }
      _changes.add(placeId, isFavourite: !wasFavourite);
      return true;
    } catch (e) {
      AppLogger.instance.w('Failed to change a favourite', error: e);
      if (!isClosed) emit(wasFavourite);
      return false;
    } finally {
      _isBusy = false;
    }
  }
}
