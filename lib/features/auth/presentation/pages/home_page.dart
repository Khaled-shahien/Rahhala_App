import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/token_storage.dart';
import 'package:rahhala_app/features/home/presentation/pages/favourites_screen.dart';
import 'package:rahhala_app/features/home/presentation/pages/home_screen.dart';
import 'package:rahhala_app/features/nearby/presentation/pages/nearby_screen.dart';
import 'package:rahhala_app/features/profile/presentation/pages/profile_page.dart';
import 'package:rahhala_app/features/trip_history/presentation/pages/trips_screen.dart';

/// The main tabs, in the order of the navigation bar.
enum HomeTab { places, favourites, nearby, trips, profile }

/// The frame of the app: the five main tabs with a bar below them, or beside
/// them on a wide screen.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.isGuest = false,
    this.initialTab = HomeTab.places,
  });

  final bool isGuest;
  final HomeTab initialTab;

  /// From this width on the navigation is a rail at the side.
  static const double railWidth = 720;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late HomeTab _tab = widget.initialTab;

  /// Tabs are built when they are opened for the first time and are kept
  /// after that. This avoids every tab's network calls at startup
  /// (DECISIONS D-10).
  late final Set<HomeTab> _opened = {_tab};

  void _select(HomeTab tab) {
    if (tab == _tab) return;
    setState(() {
      _tab = tab;
      _opened.add(tab);
    });
  }

  void _onTapped(int index) {
    HapticFeedback.selectionClick();
    _select(HomeTab.values[index]);
  }

  Widget _buildTab(HomeTab tab) {
    final session = sl<TokenStorage>();
    return switch (tab) {
      HomeTab.places => HomeScreen(
          name: widget.isGuest ? null : _firstName(session),
          photoUrl: widget.isGuest ? null : session.profileImageUrl,
          onProfileTap: () => _select(HomeTab.profile),
        ),
      HomeTab.favourites => FavouritesScreen(
          isGuest: widget.isGuest,
          onExplore: () => _select(HomeTab.places),
        ),
      HomeTab.nearby => NearbyScreen(isGuest: widget.isGuest),
      HomeTab.trips => TripsScreen(isGuest: widget.isGuest),
      HomeTab.profile => const ProfilePage(embedded: true),
    };
  }

  static String? _firstName(TokenStorage session) {
    final name = session.displayName.trim();
    return name.isEmpty ? null : name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.travel_explore_outlined, Icons.travel_explore, l10n.navHome),
      (
        Icons.favorite_border_rounded,
        Icons.favorite_rounded,
        l10n.navFavourites
      ),
      (Icons.near_me_outlined, Icons.near_me_rounded, l10n.navNearby),
      (Icons.luggage_outlined, Icons.luggage_rounded, l10n.navTrips),
      (Icons.person_outline_rounded, Icons.person_rounded, l10n.navProfile),
    ];
    final hasRail = MediaQuery.sizeOf(context).width >= HomePage.railWidth;
    final tabs = SafeArea(
      bottom: false,
      child: IndexedStack(
        index: _tab.index,
        children: [
          for (final tab in HomeTab.values)
            if (_opened.contains(tab))
              TickerMode(enabled: tab == _tab, child: _buildTab(tab))
            else
              const SizedBox.shrink(),
        ],
      ),
    );

    return PopScope(
      // Back leads to the first tab before it leaves the app.
      canPop: _tab == HomeTab.places,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(HomeTab.places);
      },
      child: Scaffold(
        body: hasRail
            ? Row(
                children: [
                  SafeArea(
                    right: false,
                    left: false,
                    child: NavigationRail(
                      selectedIndex: _tab.index,
                      onDestinationSelected: _onTapped,
                      labelType: NavigationRailLabelType.all,
                      groupAlignment: 0,
                      destinations: [
                        for (final (icon, selected, label) in items)
                          NavigationRailDestination(
                            icon: Icon(icon),
                            selectedIcon: Icon(selected),
                            label: Text(label),
                            padding: const EdgeInsets.symmetric(vertical: 6),
                          ),
                      ],
                    ),
                  ),
                  Expanded(child: tabs),
                ],
              )
            : tabs,
        bottomNavigationBar: hasRail
            ? null
            : MediaQuery.withClampedTextScaling(
                // Five names side by side: larger ones would break in two.
                maxScaleFactor:
                    (MediaQuery.sizeOf(context).width / 320).clamp(1, 1.3),
                child: NavigationBar(
                  selectedIndex: _tab.index,
                  onDestinationSelected: _onTapped,
                  height: 68,
                  destinations: [
                    for (final (icon, selected, label) in items)
                      NavigationDestination(
                        icon: Icon(icon),
                        selectedIcon: Icon(selected),
                        label: label,
                        tooltip: '',
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
