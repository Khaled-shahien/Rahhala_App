import 'package:flutter/material.dart';
import 'package:rahhala_app/core/constants/app_assets.dart';

/// The logo, with light letters on dark paper.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.width = 180});

  final double width;

  @override
  Widget build(BuildContext context) => Image.asset(
        Theme.of(context).brightness == Brightness.dark
            ? AppAssets.logoDark
            : AppAssets.logo,
        width: width,
        semanticLabel: 'Rahhala',
      );
}
