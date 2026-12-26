import 'package:flutter/material.dart';

/// Cards below each other on a phone and in columns on a wider screen. Rows
/// are as high as their highest card, so large text is never cut.
class PlaceGrid extends StatelessWidget {
  const PlaceGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.minCardWidth = 330,
    this.spacing = 14,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double minCardWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns =
              (constraints.crossAxisExtent / minCardWidth).floor().clamp(1, 4);
          return SliverList.separated(
            itemCount: (itemCount / columns).ceil(),
            separatorBuilder: (_, __) => SizedBox(height: spacing),
            itemBuilder: (context, row) {
              if (columns == 1) return itemBuilder(context, row);
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) SizedBox(width: spacing),
                      Expanded(
                        child: row * columns + column < itemCount
                            ? itemBuilder(context, row * columns + column)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      );
}
