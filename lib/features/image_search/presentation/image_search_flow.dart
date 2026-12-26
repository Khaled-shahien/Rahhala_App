import 'package:flutter/material.dart';
import 'package:rahhala_app/core/services/image_picker_service.dart';
import 'package:rahhala_app/core/widgets/photo_source_sheet.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_cubit.dart';

/// Asks for a photo with the camera or the photo picker of the system, so the
/// app needs no permission for the camera or for all photos.
Future<void> pickPhotoAndSearch(
  BuildContext context,
  ImageSearchCubit cubit,
) async {
  final source = await showPhotoSourceSheet(context);
  switch (source) {
    case AppImageSource.camera:
      await cubit.pickFromCameraAndSearch();
    case AppImageSource.gallery:
      await cubit.pickFromGalleryAndSearch();
    case null:
      break;
  }
}
