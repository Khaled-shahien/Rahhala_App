import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/relative_day.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/skeleton.dart';
import 'package:rahhala_app/core/widgets/tab_header.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';
import 'package:rahhala_app/features/home/presentation/cubit/favourites_cubit.dart';
import 'package:rahhala_app/features/home/presentation/pages/place_details_screen.dart';
import 'package:rahhala_app/features/home/presentation/widgets/place_card.dart';
import 'package:rahhala_app/features/home/presentation/widgets/place_grid.dart';

/// The places the traveller kept.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key, this.isGuest = false, this.onExplore});

  final bool isGuest;

  /// Leads from the empty page to the places that can be kept.
  final VoidCallback? onExplore;

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  late final FavouritesCubit _cubit = sl<FavouritesCubit>();

  @override
  void initState() {
    super.initState();
    if (!widget.isGuest) _cubit.getFavourites();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabHeader(
          title: l10n.favouritesTitle,
          subtitle: l10n.favouritesSubtitle,
        ),
        Expanded(
          child: widget.isGuest
              ? LoginPrompt(
                  icon: Icons.favorite_border_rounded,
                  title: l10n.favouritesGuestTitle,
                  message: l10n.favouritesGuestMessage,
                )
              : BlocConsumer<FavouritesCubit, FavouritesState>(
                  bloc: _cubit,
                  listener: (context, state) {
                    if (state is FavouritesSuccess && state.message != null) {
                      final removed = state.removed;
                      showAppNotification(
                        context: context,
                        title: state.message!,
                        kind: state.isFailure
                            ? NoticeKind.error
                            : NoticeKind.success,
                        actionLabel: l10n.commonUndo,
                        onAction: removed == null
                            ? null
                            : () => _cubit.restoreFavourite(removed),
                      );
                    }
                  },
                  builder: _content,
                ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context, FavouritesState state) {
    final l10n = context.l10n;
    return switch (state) {
      FavouritesError(requiresLogin: true, :final message) => LoginPrompt(
          title: l10n.favouritesGuestTitle,
          message: message,
        ),
      FavouritesError(:final message) => MessageView(
          icon: Icons.cloud_off_rounded,
          title: message,
          actionLabel: l10n.commonTryAgain,
          onAction: _cubit.getFavourites,
        ),
      FavouritesSuccess(:final favourites) => RefreshIndicator(
          onRefresh: _cubit.getFavourites,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (favourites.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MessageView(
                    icon: Icons.favorite_border_rounded,
                    title: l10n.favouritesEmpty,
                    message: l10n.favouritesEmptyHint,
                    actionLabel: l10n.favouritesExplore,
                    onAction: widget.onExplore,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: PlaceGrid(
                    itemCount: favourites.length,
                    itemBuilder: (context, index) =>
                        _card(context, favourites[index]),
                  ),
                ),
            ],
          ),
        ),
      _ => const SkeletonList(itemHeight: 208, itemCount: 4),
    };
  }

  Widget _card(BuildContext context, FavouriteModel item) {
    final saved = DateTime.tryParse(item.createdAt);
    return PlaceCard(
      key: ValueKey(item.id),
      name: item.name,
      country: item.country,
      imageUrl: item.imageUrl,
      isFavourite: true,
      footer: saved == null
          ? null
          : Text(
              context.l10n
                  .favouritesSavedOn(shortDate(context, saved.toLocal())),
            ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              PlaceDetailsScreen(placeId: item.id, isFavourite: true),
        ),
      ),
      onFavouriteTap: () => _cubit.removeFavourite(item.id),
    );
  }
}
