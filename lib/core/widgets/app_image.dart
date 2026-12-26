import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A picture from the network that is decoded at the size it is shown in. A
/// quiet surface stands in while it loads, and an icon when it fails.
class AppImage extends StatelessWidget {
  const AppImage(
    this.url, {
    super.key,
    this.fallbackIcon = Icons.landscape_outlined,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final IconData fallbackIcon;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: const SizedBox.expand(),
    );
    final fallback = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(fallbackIcon, color: colors.onSurfaceVariant, size: 32),
      ),
    );
    final address = url?.trim() ?? '';
    if (address.isEmpty) return fallback;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth * MediaQuery.devicePixelRatioOf(context)
            : null;
        return CachedNetworkImage(
          imageUrl: address,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          memCacheWidth: width?.round(),
          fadeInDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          placeholder: (_, __) => placeholder,
          errorWidget: (_, __, ___) => fallback,
        );
      },
    );
  }
}
