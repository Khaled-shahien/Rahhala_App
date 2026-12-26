import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/relative_day.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/widgets/profile_picture.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_stars.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.review,
    this.onEdit,
    this.onDelete,
    this.isBusy = false,
  });

  final ReviewModel review;

  /// Given only for a review of the person who is signed in.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// While a change of a review is on its way.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    // Never show the address of a person who signed up with it as a name.
    final name = review.userName.split('@').first;
    final date = DateTime.tryParse(review.createdAt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: ProfilePicture(url: review.userImageUrl, radius: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleMedium),
                      Wrap(
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          RatingStars(rating: review.rating, size: 18),
                          if (date != null)
                            Text(
                              pastDay(context, date),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    tooltip: l10n.reviewEditTooltip,
                    onPressed: isBusy ? null : onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                if (onDelete != null)
                  IconButton(
                    tooltip: l10n.reviewDeleteTooltip,
                    onPressed: isBusy ? null : onDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
              ],
            ),
            if (review.comment.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                review.comment,
                textDirection: textDirectionOf(review.comment),
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
