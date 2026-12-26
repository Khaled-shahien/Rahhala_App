import 'package:country_picker/country_picker.dart';
import 'package:flutter/widgets.dart';

/// Names the server uses that are not the name in the country list.
const Map<String, String> _aliases = {
  'uae': 'AE',
  'usa': 'US',
  'u.s.a.': 'US',
  'united states of america': 'US',
  'uk': 'GB',
  'england': 'GB',
  'scotland': 'GB',
  'ksa': 'SA',
  'turkiye': 'TR',
  'türkiye': 'TR',
  'south korea': 'KR',
};

Country? _find(String name) {
  final key = name.trim();
  if (key.isEmpty) return null;
  return Country.tryParse(_aliases[key.toLowerCase()] ?? key);
}

/// The name of a country in the language of the app. The server sends English
/// names; one that is not in the list is shown as it came.
String countryName(BuildContext context, String name) {
  final translated = _find(name)?.getTranslatedName(context);
  return translated == null || translated.isEmpty ? name : translated;
}

/// Every name [name] can be searched by, in Arabic and in English.
List<String> countrySearchNames(String name) {
  final code = _find(name)?.countryCode;
  return [
    name,
    if (code != null)
      for (final language in const ['en', 'ar'])
        CountryLocalizations(Locale(language)).countryName(countryCode: code) ??
            '',
  ];
}
