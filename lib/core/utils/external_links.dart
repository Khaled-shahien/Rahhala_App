import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/western_digits.dart';
import 'package:url_launcher/url_launcher.dart';

/// A search for [query] in Google Maps, which opens in the app when it is
/// installed and in the browser when it is not.
Uri mapsSearchUri(String query) =>
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query});

/// The way from where the traveller is to a point.
Uri mapsDirectionsUri(double latitude, double longitude) => Uri.https(
      'www.google.com',
      '/maps/dir/',
      {'api': '1', 'destination': '$latitude,$longitude'},
    );

/// The phone app with [number] typed in; the traveller still has to call.
Uri phoneUri(String number) => Uri(scheme: 'tel', path: dialable(number));

/// [number] without anything a phone cannot dial.
String dialable(String number) =>
    westernDigits(number).replaceAll(RegExp(r'[^0-9+*#]'), '');

/// The first phone number in [text], or null when there is none. `112 / 911`
/// and `112 - 911` are two numbers, `+20 2 1234` is one.
String? phoneNumberIn(String text) {
  final match = RegExp(r'\+?\d(?:(?:(?!\s-\s)[\d ().-])*\d)?')
      .firstMatch(westernDigits(text));
  final number = dialable(match?.group(0) ?? '');
  return number.length < 3 ? null : number;
}

/// Opens [uri] in another app and says so when that is not possible.
Future<void> openExternal(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.linkOpenFailed;
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    opened = false;
  }
  if (!opened && messenger.mounted) {
    showNoticeOn(messenger, title: failed, kind: NoticeKind.error);
  }
}
