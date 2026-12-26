import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/widgets/anis_avatar.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/profile_picture.dart';
import 'package:rahhala_app/core/widgets/skeleton.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';
import 'package:rahhala_app/features/home/domain/place_filter.dart';
import 'package:rahhala_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:rahhala_app/features/home/presentation/pages/place_details_screen.dart';
import 'package:rahhala_app/features/home/presentation/widgets/place_card.dart';
import 'package:rahhala_app/features/home/presentation/widgets/place_grid.dart';
import 'package:rahhala_app/features/home/presentation/widgets/place_search_field.dart';

/// The first tab: every place, with search by words, by country and by photo.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.name, this.photoUrl, this.onProfileTap});

  /// The name to greet, or null for a guest.
  final String? name;
  final String? photoUrl;
  final VoidCallback? onProfileTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _search = TextEditingController();
  late final HomeCubit _homeCubit;
  String? _country;

  @override
  void initState() {
    super.initState();
    _homeCubit = sl<HomeCubit>()..getHomeData();
    _scrollController.addListener(_onScroll);
    _search.addListener(_onFilterChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _search.dispose();
    _homeCubit.close();
    super.dispose();
  }

  bool get _isFiltering => _country != null || _search.text.trim().isNotEmpty;

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent * 0.85) {
      _homeCubit.loadMore();
    }
  }

  void _onFilterChanged() {
    setState(() {});
    _loadRestForFilter();
  }

  /// A filter has to look at every place, not only at the pages scrolled to.
  void _loadRestForFilter() {
    if (_isFiltering) _homeCubit.loadMore();
  }

  void _clearFilter() {
    _country = null;
    if (_search.text.isEmpty) {
      setState(() {});
    } else {
      _search.clear();
    }
  }

  void _onStateChanged(BuildContext context, HomeState state) {
    if (state is! HomeSuccess) return;
    if (state.userMessage case final message?) {
      showAppNotification(
        context: context,
        title: switch (message) {
          HomeUserMessage.paginationFailed => context.l10n.homeLoadMoreError,
          HomeUserMessage.favouriteFailed => context.l10n.homeFavouriteError,
        },
        kind: NoticeKind.error,
      );
    } else if (state.hasMore && !state.isLoadingMore) {
      _loadRestForFilter();
    }
  }

  void _toggleFavourite(PlaceModel place) {
    if (!sl<AuthSessionService>().hasToken) {
      final l10n = context.l10n;
      showAppNotification(
        context: context,
        title: l10n.favouritesLoginToSave,
        kind: NoticeKind.info,
        actionLabel: l10n.commonLogin,
        onAction: () => openLogin(context),
      );
      return;
    }
    _homeCubit.toggleFavourite(place.id, place.isFavourite);
  }

  void _open(PlaceModel place) => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PlaceDetailsScreen(placeId: place.id),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _homeCubit.getHomeData,
      child: BlocConsumer<HomeCubit, HomeState>(
        bloc: _homeCubit,
        listener: _onStateChanged,
        builder: (context, state) {
          final places =
              state is HomeSuccess ? state.places : const <PlaceModel>[];
          final countries = countriesOf(places);
          return CustomScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Greeting(
                  name: widget.name,
                  photoUrl: widget.photoUrl,
                  onProfileTap: widget.onProfileTap,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: PlaceSearchField(controller: _search),
                ),
              ),
              if (countries.length > 1)
                SliverToBoxAdapter(
                  child: _CountryChips(
                    countries: countries,
                    selected: _country,
                    onSelected: (country) {
                      _country = country;
                      _onFilterChanged();
                    },
                  ),
                ),
              ...switch (state) {
                HomeError(:final message) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: MessageView(
                        icon: Icons.cloud_off_rounded,
                        title: context.l10n.homeLoadFailed,
                        message: message,
                        actionLabel: context.l10n.commonTryAgain,
                        onAction: _homeCubit.getHomeData,
                      ),
                    ),
                  ],
                HomeSuccess() => _placeSlivers(context, state),
                _ => const [
                    SliverFillRemaining(
                      child: SkeletonList(itemHeight: 208, itemCount: 4),
                    ),
                  ],
              },
            ],
          );
        },
      ),
    );
  }

  List<Widget> _placeSlivers(BuildContext context, HomeSuccess state) {
    final l10n = context.l10n;
    final shown = filterPlaces(
      state.places,
      query: _search.text,
      country: _country,
      countryNames: countrySearchNames,
    );

    if (shown.isEmpty && !state.isLoadingMore) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _isFiltering
              ? MessageView(
                  icon: Icons.search_off_rounded,
                  title: l10n.homeNoMatches,
                  message: l10n.homeNoMatchesHint,
                  actionLabel: l10n.homeShowAllPlaces,
                  onAction: _clearFilter,
                )
              : MessageView(
                  icon: Icons.travel_explore_rounded,
                  title: l10n.homeNoPlaces,
                  actionLabel: l10n.commonTryAgain,
                  onAction: _homeCubit.getHomeData,
                ),
        ),
      ];
    }

    return [
      if (_isFiltering)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.homePlacesCount(shown.length),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        sliver: PlaceGrid(
          itemCount: shown.length,
          itemBuilder: (context, index) {
            final place = shown[index];
            return PlaceCard(
              key: ValueKey(place.id),
              name: place.name,
              country: place.country,
              imageUrl: place.imageUrl,
              isFavourite: place.isFavourite,
              onTap: () => _open(place),
              onFavouriteTap: () => _toggleFavourite(place),
            );
          },
        ),
      ),
      if (state.isLoadingMore)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Center(
              child: CircularProgressIndicator(
                semanticsLabel: l10n.homeLoadingMorePlaces,
              ),
            ),
          ),
        ),
    ];
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({this.name, this.photoUrl, this.onProfileTap});

  final String? name;
  final String? photoUrl;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final name = this.name?.trim() ?? '';

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty
                      ? l10n.homeWelcomeGuest
                      : l10n.homeWelcomeUser(name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.homeTitle,
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const AnisButton(),
          IconButton(
            tooltip: l10n.a11yNavProfile,
            onPressed: onProfileTap,
            icon: ProfilePicture(url: photoUrl, radius: 22),
          ),
        ],
      ),
    );
  }
}

class _CountryChips extends StatelessWidget {
  const _CountryChips({
    required this.countries,
    required this.selected,
    required this.onSelected,
  });

  final List<String> countries;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(
          children: [
            for (final country in [null, ...countries])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(
                    country == null
                        ? context.l10n.nearbyCategoryAll
                        : countryName(context, country),
                  ),
                  selected: selected == country,
                  onSelected: (_) => onSelected(country),
                ),
              ),
          ],
        ),
      );
}
