import 'package:flutter/material.dart';
import 'package:rahhala_app/core/utils/external_links.dart';
import 'package:rahhala_app/core/widgets/app_image.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_stars.dart';
import 'package:rahhala_app/features/image_search/data/models/image_search_model.dart';

/// A place that looks like the photo. It opens in Maps.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.place});

  final PlaceResult place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => openExternal(
          context,
          mapsSearchUri(
            [
              place.name,
              if (place.address.isNotEmpty) place.address,
            ].join(', '),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 180, child: AppImage(place.photoUrl)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.name, style: theme.textTheme.titleMedium),
                        if (place.address.isNotEmpty)
                          Text(
                            place.address,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (place.rating > 0) ...[
                    const SizedBox(width: 12),
                    RatingBadge(rating: place.rating),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
