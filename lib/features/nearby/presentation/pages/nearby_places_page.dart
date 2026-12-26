import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/map_layers.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/tab_header.dart';
import 'package:rahhala_app/features/nearby/domain/cubit/nearby_cubit.dart';
import 'package:rahhala_app/features/nearby/domain/cubit/nearby_state.dart';
import 'package:rahhala_app/features/nearby/domain/entities/nearby_place.dart';
import 'package:rahhala_app/features/nearby/presentation/nearby_category_icon.dart';
import 'package:rahhala_app/features/nearby/presentation/nearby_category_label.dart';
import 'package:rahhala_app/features/nearby/presentation/widgets/nearby_place_card.dart';

/// The places around the traveller on a map and in a list: below each other
/// on a phone, side by side on a wide screen.
class NearbyPlacesPage extends StatefulWidget {
  const NearbyPlacesPage({super.key, required this.state});

  final NearbyPlacesLoaded state;

  @override
  State<NearbyPlacesPage> createState() => _NearbyPlacesPageState();
}

class _NearbyPlacesPageState extends State<NearbyPlacesPage> {
  final MapController _map = MapController();
  final ScrollController _list = ScrollController();
  String? _selectedId;

  LatLng get _here => LatLng(widget.state.latitude, widget.state.longitude);

  @override
  void dispose() {
    _map.dispose();
    _list.dispose();
    super.dispose();
  }

  void _clearSelection() {
    setState(() => _selectedId = null);
    _map.move(_here, 15);
  }

  void _select(NearbyPlaceModel place, {bool scrollToCard = false}) {
    if (_selectedId == place.id) {
      _clearSelection();
      return;
    }
    setState(() => _selectedId = place.id);
    _map.move(LatLng(place.latitude, place.longitude), 16.5);
    if (!scrollToCard || !_list.hasClients) return;

    // Cards differ in height, so the place in the list is an estimate from
    // the length of the whole list.
    final places = widget.state.filteredPlaces;
    final position = _list.position;
    final length = position.maxScrollExtent + position.viewportDimension;
    final target = (length * places.indexOf(place) / places.length)
        .clamp(0.0, position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      _list.jumpTo(target);
    } else {
      _list.animateTo(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _filter(String category) {
    _clearSelection();
    if (_list.hasClients) _list.jumpTo(0);
    context.read<NearbyCubit>().filterByCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final header = TabHeader(
      title: l10n.nearbyTitle,
      subtitle: l10n.nearbyPlacesFound(widget.state.filteredPlaces.length),
      trailing: IconButton(
        tooltip: l10n.nearbyRefresh,
        onPressed: context.read<NearbyCubit>().requestLocationAndLoad,
        icon: const Icon(Icons.my_location_rounded),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 720) {
          return Row(
            children: [
              SizedBox(
                width: 380,
                child: Column(
                  children: [header, _chips(), Expanded(child: _places())],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _mapCard(),
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            header,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: (constraints.maxHeight * 0.32).clamp(150.0, 280.0),
                child: _mapCard(),
              ),
            ),
            const SizedBox(height: 12),
            _chips(),
            Expanded(child: _places()),
          ],
        );
      },
    );
  }

  Widget _mapCard() {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: FlutterMap(
        mapController: _map,
        options: MapOptions(
          initialCenter: _here,
          initialZoom: 15,
          backgroundColor: colors.surfaceContainerHighest,
          onTap: (_, __) => _clearSelection(),
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          const MapTiles(),
          MarkerLayer(
            markers: [
              Marker(
                point: _here,
                width: 28,
                height: 28,
                child: Semantics(
                  label: context.l10n.nearbyYouAreHere,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF1A73E8),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [
                        BoxShadow(color: Color(0x55000000), blurRadius: 6),
                      ],
                    ),
                  ),
                ),
              ),
              for (final place in widget.state.filteredPlaces)
                Marker(
                  point: LatLng(place.latitude, place.longitude),
                  width: 48,
                  height: 48,
                  child: Semantics(
                    button: true,
                    label: place.name,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _select(place, scrollToCard: true),
                      child: Padding(
                        padding:
                            EdgeInsets.all(_selectedId == place.id ? 0 : 5),
                        child: MapPin(
                          isSelected: _selectedId == place.id,
                          color: place.primaryCategory == 'Emergency'
                              ? colors.error
                              : null,
                          onColor: place.primaryCategory == 'Emergency'
                              ? colors.onError
                              : null,
                          child: Icon(
                            nearbyCategoryIcon(place.primaryCategory),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const MapAttribution(),
        ],
      ),
    );
  }

  Widget _chips() {
    final categories = [
      'All',
      for (final MapEntry(:key, :value)
          in widget.state.response.sections.entries)
        if (value.isNotEmpty) key,
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final category in categories)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(nearbyCategoryLabel(context.l10n, category)),
                selected: category == widget.state.selectedCategory,
                onSelected: (_) => _filter(category),
              ),
            ),
        ],
      ),
    );
  }

  Widget _places() {
    final places = widget.state.filteredPlaces;
    if (places.isEmpty) {
      return MessageView(
        icon: Icons.location_searching_rounded,
        title: context.l10n.nearbyNoPlaces,
      );
    }
    return ListView.separated(
      controller: _list,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: places.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final place = places[index];
        return NearbyPlaceCard(
          place: place,
          isSelected: place.id == _selectedId,
          onTap: () => _select(place),
        );
      },
    );
  }
}
