import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';
import 'package:rahhala_app/features/home/domain/favourite_changes.dart';
import 'package:rahhala_app/features/home/domain/repositories/home_repository.dart';

abstract class FavouritesState {}

class FavouritesInitial extends FavouritesState {}

class FavouritesLoading extends FavouritesState {}

class FavouritesSuccess extends FavouritesState {
  final List<FavouriteModel> favourites;
  final String? message;

  /// Whether [message] tells that something did not work.
  final bool isFailure;

  /// The place that was just taken out, so that it can be put back.
  final FavouriteModel? removed;

  FavouritesSuccess(
    this.favourites, {
    this.message,
    this.isFailure = false,
    this.removed,
  });
}

class FavouritesError extends FavouritesState {
  final String message;

  /// True when the user must sign in to see favourites (guest or expired
  /// session), so the UI can offer a login action instead of "retry".
  final bool requiresLogin;

  FavouritesError(this.message, {this.requiresLogin = false});
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this.repository, {this.changes})
      : super(FavouritesInitial()) {
    _subscription = changes?.stream.listen(_onChanged);
  }

  final HomeRepository repository;
  final FavouriteChanges? changes;
  StreamSubscription<FavouriteChange>? _subscription;
  List<FavouriteModel> _cache = <FavouriteModel>[];

  /// The last load or removal. An answer to an older load is out of date.
  int _generation = 0;

  void _onChanged(FavouriteChange change) {
    if (change.isFavourite) {
      // Only the server knows the rating and the date of the new one.
      unawaited(getFavourites());
    } else if (_cache.any((item) => item.id == change.placeId)) {
      _cache = _cache.where((item) => item.id != change.placeId).toList();
      _generation++;
      _emitCache();
    }
  }

  void _emitCache({
    String? message,
    bool isFailure = false,
    FavouriteModel? removed,
  }) =>
      emit(FavouritesSuccess(
        List<FavouriteModel>.from(_cache),
        message: message,
        isFailure: isFailure,
        removed: removed,
      ));

  Future<void> getFavourites() async {
    // A list that is already shown stays on the screen while it is renewed.
    final hasList = state is FavouritesSuccess;
    final generation = ++_generation;
    if (!hasList) emit(FavouritesLoading());
    try {
      final data = await repository.getFavourites();
      if (isClosed || generation != _generation) return;
      _cache = data;
      _emitCache();
    } catch (e) {
      AppLogger.instance
          .w('FavouritesCubit: Failed to load favourites', error: e);
      if (isClosed || generation != _generation) return;
      final failure = failureFromError(e);
      if (failure.type == FailureType.unauthorized) {
        emit(FavouritesError(
          AppMessages.current.favouritesLoginRequired,
          requiresLogin: true,
        ));
      } else if (hasList) {
        _emitCache(message: failure.message, isFailure: true);
      } else {
        emit(FavouritesError(failure.message));
      }
    }
  }

  Future<void> removeFavourite(String placeId) async {
    final index = _cache.indexWhere((item) => item.id == placeId);
    if (index == -1) return;
    final removed = _cache[index];
    _cache = _cache.where((item) => item.id != placeId).toList();
    _generation++;
    _emitCache();

    try {
      await repository.removeFavourite(placeId);
      changes?.add(placeId, isFavourite: false);
      if (isClosed) return;
      _emitCache(
        message: AppMessages.current.favouritesRemoved,
        removed: removed,
      );
    } catch (e) {
      AppLogger.instance
          .w('FavouritesCubit: Failed to remove favourite', error: e);
      if (isClosed) return;
      // Only this one comes back: others may have been removed meanwhile.
      if (!_cache.any((item) => item.id == placeId)) {
        _cache = [..._cache]..insert(index.clamp(0, _cache.length), removed);
      }
      _emitCache(
        message: AppMessages.current.favouritesRemoveFailed,
        isFailure: true,
      );
    }
  }

  /// Puts a place back that was taken out by mistake.
  Future<void> restoreFavourite(FavouriteModel favourite) async {
    if (isClosed || _cache.any((item) => item.id == favourite.id)) return;
    _cache = [favourite, ..._cache];
    _generation++;
    _emitCache();
    try {
      await repository.addFavourite(favourite.id);
      changes?.add(favourite.id, isFavourite: true);
    } catch (e) {
      AppLogger.instance
          .w('FavouritesCubit: Failed to restore favourite', error: e);
      if (isClosed) return;
      _cache = _cache.where((item) => item.id != favourite.id).toList();
      _emitCache(
        message: AppMessages.current.homeFavouriteError,
        isFailure: true,
      );
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
