import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_stars.dart';

/// The average rating and how the reviews are spread over the stars.
class RatingSummaryCard extends StatelessWidget {
  const RatingSummaryCard({
    super.key,
    required this.averageRating,
    required this.totalReviews,
    required this.stats,
  });

  final double averageRating;
  final int totalReviews;

  /// The part of the reviews (0 to 1) per number of stars.
  final Map<int, double> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                ExcludeSemantics(
                  child: Text(
                    averageRating.toStringAsFixed(1),
                    style: theme.textTheme.displayMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RatingStars(rating: averageRating, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.ratingBasedOn(totalReviews),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (var stars = 5; stars >= 1; stars--)
              _StarRow(stars: stars, share: (stats[stars] ?? 0).clamp(0, 1)),
          ],
        ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.stars, required this.share});

  final int stars;
  final num share;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = '${(share * 100).round()}%';
    return Semantics(
      label: '$stars ★ $percent',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text('$stars', style: theme.textTheme.titleSmall),
            const SizedBox(width: 4),
            Icon(Icons.star_rounded, size: 16, color: starColor(context)),
            const SizedBox(width: 12),
            Expanded(
              child: LinearProgressIndicator(
                value: share.toDouble(),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: starColor(context),
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 40),
              child: Text(
                percent,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
