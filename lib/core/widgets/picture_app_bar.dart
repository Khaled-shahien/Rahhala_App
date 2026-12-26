import 'package:flutter/material.dart';
import 'package:rahhala_app/core/theme/status_bar.dart';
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
          hasPicture ? FlexibleSpaceBar(background: _Picture(imageUrl)) : null,
    );
  }
}

/// The picture, dark at the top so that the status bar stays readable.
class _Picture extends StatelessWidget {
  const _Picture(this.url);

  final String? url;

  @override
  Widget build(BuildContext context) {
    final space =
        context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    final picture = Stack(
      fit: StackFit.expand,
      children: [
        AppImage(url),
        const Align(
          alignment: Alignment.topCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x00000000)],
              ),
            ),
            child: SizedBox(height: 96, width: double.infinity),
          ),
        ),
      ],
    );
    final isMostlyClosed =
        space != null && space.currentExtent < space.minExtent + 40;
    return isMostlyClosed
        ? picture
        : AnnotatedRegion(
            value: statusBarOn(Brightness.dark),
            child: picture,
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
