import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/utils/external_links.dart';
import 'package:rahhala_app/core/widgets/picture_app_bar.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';
import 'package:rahhala_app/features/home/presentation/details_cubit/place_details_cubit.dart';
import 'package:rahhala_app/features/home/presentation/details_cubit/place_details_state.dart';
import 'package:rahhala_app/features/home/presentation/details_cubit/review_cubit.dart';
import 'package:rahhala_app/features/home/presentation/widgets/edit_review_sheet.dart';
import 'package:rahhala_app/features/home/presentation/widgets/horizontal_section.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_summary_charts.dart';
import 'package:rahhala_app/features/home/presentation/widgets/review_card.dart';
import 'package:rahhala_app/features/home/presentation/widgets/submit_review.dart';

class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => sl<PlaceDetailsCubit>()..getPlaceDetails(placeId),
          ),
          BlocProvider(create: (_) => sl<ReviewCubit>()),
        ],
        child: BlocListener<ReviewCubit, ReviewState>(
          listener: _onReviewChanged,
          child: BlocBuilder<PlaceDetailsCubit, PlaceDetailsState>(
            builder: (context, state) => switch (state) {
              PlaceDetailsSuccess(:final placeDetails) =>
                Scaffold(body: _PlaceBody(place: placeDetails)),
              PlaceDetailsError(:final message) => Scaffold(
                  appBar: AppBar(),
                  body: MessageView(
                    icon: Icons.cloud_off_rounded,
                    title: message,
                    actionLabel: context.l10n.commonTryAgain,
                    onAction: () => context
                        .read<PlaceDetailsCubit>()
                        .getPlaceDetails(placeId),
                  ),
                ),
              _ => Scaffold(
                  appBar: AppBar(),
                  body: const Center(child: CircularProgressIndicator()),
                ),
            },
          ),
        ),
      );

  void _onReviewChanged(BuildContext context, ReviewState state) {
    if (state is ReviewSuccess) {
      showAppNotification(context: context, title: state.message);
      context.read<PlaceDetailsCubit>().getPlaceDetails(placeId);
    } else if (state is ReviewError) {
      showAppNotification(
        context: context,
        title: state.message,
        kind: NoticeKind.error,
      );
    }
  }
}

class _PlaceBody extends StatelessWidget {
  const _PlaceBody({required this.place});

  final PlaceDetailsModel place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final where = countryName(context, place.country);

    void openOnMap(String name) =>
        openExternal(context, mapsSearchUri('$name, ${place.name}'));

    return CustomScrollView(
      slivers: [
        PictureAppBar(imageUrl: place.imageUrl, expandedHeight: 280),
        SliverToBoxAdapter(
          child: PageWidth(
            maxWidth: 760,
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            place.name,
                            style: theme.textTheme.headlineMedium,
                          ),
                        ),
                        if (where.isNotEmpty)
                          Text(
                            where,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => openExternal(
                            context,
                            mapsSearchUri('${place.name}, ${place.country}'),
                          ),
                          icon: const Icon(Icons.map_outlined),
                          label: Text(l10n.openInMaps),
                        ),
                        if (place.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              place.description,
                              textDirection: textDirectionOf(place.description),
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(height: 1.65),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  HorizontalSection(
                    title: l10n.placeActivities,
                    items: place.activities,
                    fallbackIcon: Icons.hiking_rounded,
                    onItemTap: (item) => openOnMap(item.name),
                  ),
                  HorizontalSection(
                    title: l10n.placeHotels,
                    items: place.hotels,
                    fallbackIcon: Icons.hotel_outlined,
                    onItemTap: (item) => openOnMap(item.name),
                  ),
                  HorizontalSection(
                    title: l10n.placeRestaurants,
                    items: place.restaurants,
                    fallbackIcon: Icons.restaurant_rounded,
                    onItemTap: (item) => openOnMap(item.name),
                  ),
                  SectionTitle(l10n.placeReviews),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    child: _Reviews(place: place),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.place});

  final PlaceDetailsModel place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = _signedInNames();
    final hasReviews =
        place.ratingSummary.totalReviews > 0 || place.reviews.isNotEmpty;

    return BlocBuilder<ReviewCubit, ReviewState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasReviews)
            RatingSummaryCard(
              averageRating: place.ratingSummary.average,
              totalReviews: place.ratingSummary.totalReviews,
              stats: place.ratingSummary.distribution,
            )
          else
            Text(
              l10n.placeNoReviews,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          for (final review in place.reviews)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ReviewCard(
                review: review,
                isBusy: state is ReviewActionLoading,
                onEdit: _isMine(review, mine)
                    ? () => _openEditSheet(context, review)
                    : null,
                onDelete: _isMine(review, mine)
                    ? () => _confirmDelete(context, review)
                    : null,
              ),
            ),
          const SizedBox(height: 16),
          SubmitReview(placeId: place.id),
        ],
      ),
    );
  }

  /// The API gives only the display data of a reviewer, so a review belongs
  /// to the person who is signed in when it carries one of their names. The
  /// server still decides whether a change is allowed.
  Set<String> _signedInNames() {
    final session = sl<AuthSessionService>();
    if (!session.hasToken) return const {};
    return {
      for (final name in [
        session.email,
        session.username,
        session.fullName,
        session.displayName,
      ])
        if (name != null && name.trim().isNotEmpty) name.trim().toLowerCase(),
    };
  }

  bool _isMine(ReviewModel review, Set<String> names) =>
      names.contains(review.userName.trim().toLowerCase());

  Future<void> _openEditSheet(BuildContext context, ReviewModel review) {
    final cubit = context.read<ReviewCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => EditReviewSheet(
        initialComment: review.comment,
        initialRating: review.rating,
        onSubmit: (comment, rating) {
          Navigator.of(sheetContext).pop();
          cubit.updateReview(review.id, comment, rating);
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ReviewModel review) async {
    final cubit = context.read<ReviewCubit>();
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.reviewDeleteTitle),
        content: Text(dialogContext.l10n.reviewDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (approved == true && !cubit.isClosed) {
      await cubit.deleteReview(review.id);
    }
  }
}
