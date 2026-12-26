import 'dart:async';

/// A place that was added to the favourites or taken out of them.
typedef FavouriteChange = ({String placeId, bool isFavourite});

/// Tells the open pages about changed favourites. The tabs stay alive in the
/// background, so without this one of them would show an old heart.
class FavouriteChanges {
  final StreamController<FavouriteChange> _changes =
      StreamController<FavouriteChange>.broadcast();

  Stream<FavouriteChange> get stream => _changes.stream;

  void add(String placeId, {required bool isFavourite}) =>
      _changes.add((placeId: placeId, isFavourite: isFavourite));
}
