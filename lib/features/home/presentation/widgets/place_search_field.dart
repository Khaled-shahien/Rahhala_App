import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_cubit.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_state.dart';
import 'package:rahhala_app/features/image_search/presentation/image_search_flow.dart';
import 'package:rahhala_app/features/image_search/presentation/pages/image_search_results_screen.dart';

/// Search by words in the list below, or by photo on a page of its own.
class PlaceSearchField extends StatelessWidget {
  const PlaceSearchField({super.key, required this.controller});

  final TextEditingController controller;

  Future<void> _showResults(BuildContext context) async {
    final cubit = context.read<ImageSearchCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const ImageSearchResultsScreen(),
        ),
      ),
    );
    if (!cubit.isClosed) cubit.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<ImageSearchCubit>(),
      child: BlocListener<ImageSearchCubit, ImageSearchState>(
        listenWhen: (previous, state) =>
            previous is ImageSearchInitial && state is! ImageSearchInitial,
        listener: (context, _) => unawaited(_showResults(context)),
        child: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.homeSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (value.text.isNotEmpty)
                    IconButton(
                      tooltip: l10n.homeClearSearch,
                      onPressed: controller.clear,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  IconButton(
                    tooltip: l10n.imageSearchHint,
                    onPressed: () => unawaited(
                      pickPhotoAndSearch(
                        context,
                        context.read<ImageSearchCubit>(),
                      ),
                    ),
                    icon: const Icon(Icons.photo_camera_outlined),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
