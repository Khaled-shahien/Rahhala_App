import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/crash/app_error_reporter.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_repository.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_state.dart';
import 'package:rahhala_app/features/image_search/domain/services/image_acquisition_service.dart';

class ImageSearchCubit extends Cubit<ImageSearchState> {
  ImageSearchCubit({
    required this.repository,
    required this.imageAcquisitionService,
  }) : super(const ImageSearchInitial());

  final ImageSearchRepository repository;
  final ImageAcquisitionService imageAcquisitionService;

  /// The photo of the last search, for the preview and for a new attempt.
  String? get photoPath => _photoPath;
  String? _photoPath;

  /// Grows with every search. An answer to an older one is dropped.
  int _search = 0;

  Future<void> searchByPath(String path) async {
    final search = ++_search;
    _photoPath = path;
    emit(const ImageSearchLoading());
    final result = await repository.searchByImage(path);
    if (isClosed || search != _search) return;
    emit(
      result.fold(
        (failure) => ImageSearchFailure(failure.message),
        ImageSearchSuccess.new,
      ),
    );
  }

  /// Takes a photo and searches with it. Nothing happens when the camera is
  /// closed without a photo.
  Future<void> pickFromCameraAndSearch() => _pickAndSearch(
        imageAcquisitionService.captureFromCamera,
        AppMessages.current.errorCameraUnavailable,
      );

  /// Chooses a photo and searches with it.
  Future<void> pickFromGalleryAndSearch() => _pickAndSearch(
        imageAcquisitionService.pickFromGallery,
        AppMessages.current.errorGalleryUnavailable,
      );

  Future<void> _pickAndSearch(
    Future<File?> Function() pick,
    String unavailable,
  ) async {
    final File? photo;
    try {
      photo = await pick();
    } catch (e, stackTrace) {
      AppErrorReporter.record(
        'Photo pick failed',
        error: e,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(ImageSearchFailure(unavailable));
      return;
    }
    if (photo == null || isClosed) return;
    await searchByPath(photo.path);
  }

  void reset() {
    _search++;
    _photoPath = null;
    emit(const ImageSearchInitial());
  }
}
