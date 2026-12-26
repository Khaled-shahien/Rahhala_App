import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_cubit.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_state.dart';
import 'package:rahhala_app/features/image_search/presentation/image_search_flow.dart';
import 'package:rahhala_app/features/image_search/presentation/widgets/place_card.dart';

/// Shows the photo and the places that look like it.
class ImageSearchResultsScreen extends StatelessWidget {
  const ImageSearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ImageSearchCubit>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.imageSearchMatchingPlaces),
        actions: [
          IconButton(
            tooltip: context.l10n.imageSearchTryAnotherImage,
            icon: const Icon(Icons.add_a_photo_outlined),
            onPressed: () => unawaited(pickPhotoAndSearch(context, cubit)),
          ),
        ],
      ),
      body: BlocBuilder<ImageSearchCubit, ImageSearchState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (cubit.photoPath case final path?) ...[
              _SearchedPhoto(path: path),
              const SizedBox(height: 24),
            ],
            ...switch (state) {
              ImageSearchInitial() => const [],
              ImageSearchLoading() => [
                  const Center(child: CircularProgressIndicator()),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.imageSearchSearching,
                    textAlign: TextAlign.center,
                  ),
                ],
              ImageSearchFailure(:final message) => [
                  _Message(
                    icon: Icons.cloud_off_outlined,
                    text: message,
                    action: cubit.photoPath == null
                        ? context.l10n.imageSearchTryAnotherImage
                        : context.l10n.commonTryAgain,
                    onAction: () => unawaited(
                      cubit.photoPath == null
                          ? pickPhotoAndSearch(context, cubit)
                          : cubit.searchByPath(cubit.photoPath!),
                    ),
                  ),
                ],
              ImageSearchSuccess(:final result) when result.places.isEmpty => [
                  _Message(
                    icon: Icons.image_search_outlined,
                    text: context.l10n.imageSearchNoMatches,
                    action: context.l10n.imageSearchTryAnotherImage,
                    onAction: () =>
                        unawaited(pickPhotoAndSearch(context, cubit)),
                  ),
                ],
              ImageSearchSuccess(:final result) => [
                  for (final place in result.places) PlaceCard(place: place),
                ],
            },
          ],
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
      borderRadius: BorderRadius.circular(16),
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

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 56, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(height: 16),
        Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }
}
