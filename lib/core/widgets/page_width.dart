import 'package:flutter/material.dart';

/// Keeps reading width on tablets: the content is centred and not wider than
/// [maxWidth].
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

/// One wide button at the bottom of a page.
class PageWidthBar extends StatelessWidget {
  const PageWidthBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      );
}
