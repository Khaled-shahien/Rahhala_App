import 'package:flutter/material.dart';
import 'package:rahhala_app/core/widgets/app_image.dart';
import 'package:rahhala_app/features/home/domain/entities/home_entities.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_stars.dart';

/// Hotels, restaurants or things to do, side by side under their title.
class HorizontalSection extends StatelessWidget {
  const HorizontalSection({
    super.key,
    required this.title,
    required this.items,
    required this.onItemTap,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String title;
  final List<SubItemModel> items;
  final ValueChanged<SubItemModel> onItemTap;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: _ItemCard(
                      item: item,
                      fallbackIcon: fallbackIcon,
                      onTap: () => onItemTap(item),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.fallbackIcon,
    required this.onTap,
  });

  final SubItemModel item;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 172,
        child: Card(
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 112,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AppImage(
                          item.imageUrl,
                          fallbackIcon: fallbackIcon,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (item.rating > 0) RatingBadge(rating: item.rating),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The title of a part of a page.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
        child: Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      );
}
