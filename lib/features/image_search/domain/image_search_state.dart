import 'package:rahhala_app/features/image_search/data/models/image_search_model.dart';

sealed class ImageSearchState {
  const ImageSearchState();
}

class ImageSearchInitial extends ImageSearchState {
  const ImageSearchInitial();
}

class ImageSearchLoading extends ImageSearchState {
  const ImageSearchLoading();
}

class ImageSearchSuccess extends ImageSearchState {
  const ImageSearchSuccess(this.result);

  final ImageSearchResponse result;
}

class ImageSearchFailure extends ImageSearchState {
  const ImageSearchFailure(this.message);

  final String message;
}
