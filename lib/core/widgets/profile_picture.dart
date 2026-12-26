import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The round picture of a person, or a figure when there is none.
class ProfilePicture extends StatelessWidget {
  const ProfilePicture({super.key, required this.url, required this.radius});

  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final address = url?.trim() ?? '';
    final figure = Icon(
      Icons.person_rounded,
      size: radius * 1.1,
      color: colors.onPrimaryContainer,
    );
    final size = (radius * 2 * MediaQuery.devicePixelRatioOf(context)).round();

    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primaryContainer,
      child: address.isEmpty
          ? figure
          : ClipOval(
              child: CachedNetworkImage(
                imageUrl: address,
                width: radius * 2,
                height: radius * 2,
                memCacheWidth: size,
                fit: BoxFit.cover,
                placeholder: (_, __) => figure,
                errorWidget: (_, __, ___) => figure,
              ),
            ),
    );
  }
}
