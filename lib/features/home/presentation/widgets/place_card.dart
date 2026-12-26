import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/app_image.dart';

/// A place as a picture with its name, and a heart to keep it.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.name,
    required this.country,
    required this.imageUrl,
    required this.isFavourite,
    required this.onTap,
    required this.onFavouriteTap,
    this.footer,
  });

  final String name;
  final String country;
  final String imageUrl;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onFavouriteTap;

  /// Shown under the name, on the picture.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final where = countryName(context, country);

    return Card(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 208),
        child: Stack(
          alignment: AlignmentDirectional.bottomStart,
          children: [
            Positioned.fill(child: AppImage(imageUrl)),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xD9000000)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 64, 16, 14),
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: Colors.white),
                    ),
                    if (where.isNotEmpty)
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              where,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    if (footer != null)
                      DefaultTextStyle.merge(
                        style: const TextStyle(color: Colors.white),
                        child: footer!,
                      ),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: Semantics(
                  button: true,
                  label: where.isEmpty ? name : '$name, $where',
                  child: InkWell(onTap: onTap),
                ),
              ),
            ),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: IconButton(
                onPressed: onFavouriteTap,
                isSelected: isFavourite,
                tooltip: isFavourite
                    ? l10n.placeRemoveFavourite(name)
                    : l10n.placeAddFavourite(name),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0x8A000000),
                  foregroundColor: Colors.white,
                ),
                selectedIcon:
                    const Icon(Icons.favorite, color: Color(0xFFFF8A80)),
                icon: const Icon(Icons.favorite_border),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
