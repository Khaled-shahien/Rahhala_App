import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/distance.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/utils/external_links.dart';
import 'package:rahhala_app/core/widgets/app_image.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_stars.dart';
import 'package:rahhala_app/features/nearby/domain/entities/nearby_place.dart';
import 'package:rahhala_app/features/nearby/presentation/nearby_category_icon.dart';
import 'package:rahhala_app/features/nearby/presentation/nearby_category_label.dart';

/// A place close by, with how far it is and the way to it.
class NearbyPlaceCard extends StatelessWidget {
  const NearbyPlaceCard({
    super.key,
    required this.place,
    this.isSelected = false,
    this.onTap,
  });

  final NearbyPlaceModel place;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final quiet =
        theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant);
    final distance = place.distanceMeters > 0
        ? distanceText(l10n, place.distanceMeters)
        : isolate(place.distanceText);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isSelected
            ? BorderSide(color: colors.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox.square(
                  dimension: 76,
                  child: AppImage(
                    place.photoUrl,
                    fallbackIcon: nearbyCategoryIcon(place.primaryCategory),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      nearbyCategoryLabel(l10n, place.primaryCategory),
                      style: quiet,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (distance.isNotEmpty) Text(distance, style: quiet),
                        if (place.rating case final rating? when rating > 0)
                          RatingBadge(rating: rating),
                        if (place.openNow case final isOpen?)
                          Text(
                            isOpen ? l10n.nearbyOpenNow : l10n.nearbyClosed,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: isOpen ? colors.tertiary : colors.error,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.nearbyDirectionsTo(place.name),
                onPressed: () => openExternal(
                  context,
                  mapsDirectionsUri(place.latitude, place.longitude),
                ),
                color: colors.primary,
                icon: const Icon(Icons.directions_outlined, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
