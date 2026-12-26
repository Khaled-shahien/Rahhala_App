import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/features/home/domain/favourite_changes.dart';
import 'package:rahhala_app/features/home/domain/repositories/home_repository.dart';
import '../../data/models/home_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

enum HomeUserMessage { paginationFailed, favouriteFailed }

class HomeSuccess extends HomeState {
  final List<PlaceModel> places;
  final bool hasMore;
  final bool isLoadingMore;
  final HomeUserMessage? userMessage;

  HomeSuccess({
    required this.places,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.userMessage,
  });
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository repository;

  List<PlaceModel> _places = [];
  int _currentPage = 1;

  /// The server sends the places in a new order for every request, so small
  /// pages repeat some places and leave others out. One large page has them
  /// all; more are asked for only if the catalogue outgrows it.
  final int pageSize;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  /// Incremented on every full reload. A page response that arrives after a
  /// newer reload started is stale and gets discarded.
  int _generation = 0;

  /// Place ids with a favourite request in flight, so rapid taps don't send
  /// conflicting add/remove calls.
  final Set<String> _pendingFavourites = <String>{};

  /// Changes of favourites on the other tabs.
  final FavouriteChanges? changes;
  StreamSubscription<FavouriteChange>? _subscription;

  HomeCubit(this.repository, {this.pageSize = 50, this.changes})
      : super(HomeInitial()) {
    _subscription = changes?.stream.listen(_onFavouriteChanged);
  }

  void _onFavouriteChanged(FavouriteChange change) {
    final isOutdated = _places.any((place) =>
        place.id == change.placeId && place.isFavourite != change.isFavourite);
    if (!isOutdated || _pendingFavourites.contains(change.placeId)) return;
    _setFavourite(change.placeId, change.isFavourite);
    emit(HomeSuccess(
      places: List.from(_places),
      hasMore: _hasMore,
      isLoadingMore: _isLoadingMore,
    ));
  }

  void _setFavourite(String placeId, bool isFavourite) => _places = _places
      .map((place) => place.id == placeId
          ? place.copyWith(isFavourite: isFavourite)
          : place)
      .toList();

  Future<void> getHomeData() async {
    final generation = ++_generation;
    _places = [];
    _currentPage = 1;
    _hasMore = true;
    _isLoadingMore = false;

    emit(HomeLoading());
    try {
      final response = await repository.getHomePlaces(
        page: _currentPage,
        pageSize: pageSize,
      );
      if (isClosed || generation != _generation) return;
      _places = response.places;
      _hasMore = _isFull(response);

      emit(HomeSuccess(places: List.from(_places), hasMore: _hasMore));
    } catch (e) {
      if (isClosed || generation != _generation) return;
      AppLogger.instance.w('HomeCubit: Failed to load home data', error: e);
      emit(HomeError(failureFromError(e).message));
    }
  }

  /// Whether more places can follow. The server may send smaller pages than
  /// it was asked for, and then says so.
  bool _isFull(HomeResponse response) {
    final size = response.pageSize > 0 && response.pageSize < pageSize
        ? response.pageSize
        : pageSize;
    return response.places.length >= size;
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    if (state is! HomeSuccess) return;

    final generation = _generation;
    final nextPage = _currentPage + 1;
    _isLoadingMore = true;
    emit(HomeSuccess(
      places: List.from(_places),
      hasMore: _hasMore,
      isLoadingMore: true,
    ));

    try {
      final response = await repository.getHomePlaces(
        page: nextPage,
        pageSize: pageSize,
      );
      if (isClosed || generation != _generation) return;

      _currentPage = nextPage;
      if (response.places.isEmpty) {
        _hasMore = false;
      } else {
        final knownIds = _places.map((place) => place.id).toSet();
        final added = response.places
            .where((place) => !knownIds.contains(place.id))
            .toList();
        _places.addAll(added);
        _hasMore = added.isNotEmpty && _isFull(response);
      }

      _isLoadingMore = false;
      emit(HomeSuccess(places: List.from(_places), hasMore: _hasMore));
    } catch (e) {
      if (isClosed || generation != _generation) return;
      _isLoadingMore = false;
      emit(HomeSuccess(
        places: List.from(_places),
        hasMore: _hasMore,
        userMessage: HomeUserMessage.paginationFailed,
      ));
    }
  }

  Future<void> toggleFavourite(
      String placeId, bool isCurrentlyFavourite) async {
    if (!_pendingFavourites.add(placeId)) return;

    _setFavourite(placeId, !isCurrentlyFavourite);

    emit(HomeSuccess(places: List.from(_places), hasMore: _hasMore));

    try {
      if (isCurrentlyFavourite) {
        await repository.removeFavourite(placeId);
      } else {
        await repository.addFavourite(placeId);
      }
      changes?.add(placeId, isFavourite: !isCurrentlyFavourite);
    } catch (e) {
      AppLogger.instance.w('HomeCubit: Failed to toggle favourite', error: e);
      if (isClosed) return;
      _setFavourite(placeId, isCurrentlyFavourite);
      emit(HomeSuccess(
        places: List.from(_places),
        hasMore: _hasMore,
        userMessage: HomeUserMessage.favouriteFailed,
      ));
    } finally {
      _pendingFavourites.remove(placeId);
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
