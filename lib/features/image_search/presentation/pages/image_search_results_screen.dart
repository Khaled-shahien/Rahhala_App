import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_cubit.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_state.dart';
import 'package:rahhala_app/features/image_search/presentation/image_search_flow.dart';
import 'package:rahhala_app/features/image_search/presentation/widgets/match_card.dart';

/// Shows the photo and the places that look like it.
class ImageSearchResultsScreen extends StatelessWidget {
  const ImageSearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ImageSearchCubit>();
    void takeAnother() => unawaited(pickPhotoAndSearch(context, cubit));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.imageSearchMatchingPlaces),
        actions: [
          IconButton(
            tooltip: l10n.imageSearchTryAnotherImage,
            icon: const Icon(Icons.add_a_photo_outlined),
            onPressed: takeAnother,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: PageWidth(
          child: BlocBuilder<ImageSearchCubit, ImageSearchState>(
            builder: (context, state) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (cubit.photoPath case final path?) ...[
                  _SearchedPhoto(path: path),
                  const SizedBox(height: 20),
                ],
                ...switch (state) {
                  ImageSearchInitial() => const [],
                  ImageSearchLoading() => [
                      const SizedBox(height: 24),
                      const Center(child: CircularProgressIndicator()),
                      const SizedBox(height: 16),
                      Text(
                        l10n.imageSearchSearching,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ImageSearchFailure(:final message) => [
                      MessageView(
                        icon: Icons.cloud_off_rounded,
                        title: message,
                        actionLabel: cubit.photoPath == null
                            ? l10n.imageSearchTryAnotherImage
                            : l10n.commonTryAgain,
                        onAction: cubit.photoPath == null
                            ? takeAnother
                            : () => unawaited(
                                  cubit.searchByPath(cubit.photoPath!),
                                ),
                      ),
                    ],
                  ImageSearchSuccess(:final result)
                      when result.places.isEmpty =>
                    [
                      MessageView(
                        icon: Icons.image_search_rounded,
                        title: l10n.imageSearchNoMatches,
                        actionLabel: l10n.imageSearchTryAnotherImage,
                        onAction: takeAnother,
                      ),
                    ],
                  ImageSearchSuccess(:final result) => [
                      for (final place in result.places)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: MatchCard(place: place),
                        ),
                    ],
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchedPhoto extends StatelessWidget {
  const _SearchedPhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.file(
        File(path),
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 1080,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}
