import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rahhala_app/core/utils/external_links.dart';

/// The street map of OpenStreetMap, turned dark with the rest of the app.
///
/// The usage policy of the tile server allows no bulk downloads, so there is
/// no offline map.
class MapTiles extends StatelessWidget {
  const MapTiles({super.key});

  @override
  Widget build(BuildContext context) => TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.rahhala.app',
        tileBuilder: Theme.of(context).brightness == Brightness.dark
            ? darkModeTileBuilder
            : null,
      );
}

/// Names the source of the map, as its licence asks, and leads to it.
class MapAttribution extends StatelessWidget {
  const MapAttribution({
    super.key,
    this.alignment = AlignmentDirectional.bottomEnd,
  });

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open() => openExternal(
          context,
          Uri.https('www.openstreetmap.org', '/copyright'),
        );
    return Align(
      alignment: alignment,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Semantics(
                link: true,
                onTap: open,
                child: Text(
                  '© OpenStreetMap',
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelSmall,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A dot in the colours of the app for a point on a map.
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.child,
    this.isSelected = false,
    this.color,
    this.onColor,
  });

  final Widget child;
  final bool isSelected;
  final Color? color;
  final Color? onColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fill = color ?? colors.primary;
    final ink = onColor ?? colors.onPrimary;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? fill : colors.surface,
        border: Border.all(color: fill, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: isSelected ? ink : fill, size: 20),
        child: DefaultTextStyle.merge(
          style: TextStyle(
            color: isSelected ? ink : fill,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            height: 1,
          ),
          textAlign: TextAlign.center,
          child: MediaQuery.withNoTextScaling(child: child),
        ),
      ),
    );
  }
}
