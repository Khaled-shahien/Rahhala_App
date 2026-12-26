import 'package:flutter/services.dart';

/// The clock and the icons of the phone, readable on a [background] that is
/// light or dark.
SystemUiOverlayStyle statusBarOn(Brightness background) => SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarBrightness: background,
      statusBarIconBrightness:
          background == Brightness.dark ? Brightness.light : Brightness.dark,
    );
