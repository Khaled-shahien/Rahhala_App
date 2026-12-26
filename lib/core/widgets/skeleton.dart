import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Grey shapes in place of a list that is loading. They stand still when the
/// phone is set to less motion.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemHeight = 120,
    this.itemCount = 5,
    this.padding = const EdgeInsets.all(16),
  });

  final double itemHeight;
  final int itemCount;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shapes = ListView.separated(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: itemHeight,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
    return ExcludeSemantics(
      child: MediaQuery.disableAnimationsOf(context)
          ? shapes
          : Shimmer.fromColors(
              baseColor: colors.surfaceContainerHigh,
              highlightColor: colors.surfaceContainerLow,
              child: shapes,
            ),
    );
  }
}
