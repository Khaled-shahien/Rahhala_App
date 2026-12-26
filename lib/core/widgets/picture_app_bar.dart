import 'package:flutter/material.dart';
import 'package:rahhala_app/core/widgets/app_image.dart';

/// An app bar under a large picture that scrolls away. Without a picture it
/// is a normal app bar.
class PictureAppBar extends StatelessWidget {
  const PictureAppBar({
    super.key,
    required this.imageUrl,
    this.expandedHeight = 260,
    this.actions = const [],
    this.bottom,
  });

  final String? imageUrl;
  final double expandedHeight;

  /// Round buttons, see [SurfaceIconButton].
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context) {
    final hasPicture = imageUrl?.trim().isNotEmpty ?? false;
    return SliverAppBar(
      pinned: true,
      expandedHeight: hasPicture ? expandedHeight : null,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: Center(
        child: SurfaceIconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
        ),
      ),
      actions: [
        for (final action in actions) ...[action, const SizedBox(width: 8)],
      ],
      bottom: bottom,
      flexibleSpace:
          hasPicture ? FlexibleSpaceBar(background: AppImage(imageUrl)) : null,
    );
  }
}

/// A button that stays readable on any picture.
class SurfaceIconButton extends StatelessWidget {
  const SurfaceIconButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
    required this.icon,
  });

  final VoidCallback? onPressed;
  final String tooltip;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: colors.surface,
        disabledBackgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
      ),
      icon: icon,
    );
  }
}
