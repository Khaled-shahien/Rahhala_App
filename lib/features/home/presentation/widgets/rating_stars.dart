import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

/// The colour of a star, readable on the paper of both themes.
Color starColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFC857)
        : const Color(0xFF9A6A00);

/// A rating out of five, shown with half stars.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 18});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = starColor(context);
    return Semantics(
      label: context.l10n.ratingOutOfFive(rating.toStringAsFixed(1)),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 5; star++)
            Icon(
              rating >= star - 0.25
                  ? Icons.star_rounded
                  : rating >= star - 0.75
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded,
              color: color,
              size: size,
            ),
        ],
      ),
    );
  }
}

/// A star with the number next to it.
class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l10n.ratingOutOfFive(rating.toStringAsFixed(1)),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, size: 18, color: starColor(context)),
            const SizedBox(width: 4),
            Text(
              rating.toStringAsFixed(1),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      );
}

/// Five stars to tap. Tapping the chosen one again takes the rating back.
class RatingInput extends StatelessWidget {
  const RatingInput({super.key, required this.rating, required this.onChanged});

  final int rating;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var star = 1; star <= 5; star++)
            IconButton(
              tooltip: context.l10n.ratingGive(star),
              isSelected: star <= rating,
              color: starColor(context),
              onPressed: () => onChanged(star == rating ? 0 : star),
              iconSize: 32,
              padding: const EdgeInsets.all(8),
              icon: const Icon(Icons.star_outline_rounded),
              selectedIcon: Icon(Icons.star_rounded, color: starColor(context)),
            ),
        ],
      );
}
