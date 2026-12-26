import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

/// Lets the traveller choose a country from the full list, with search.
void showCountrySheet(
  BuildContext context, {
  required ValueChanged<Country> onSelected,
}) {
  final theme = Theme.of(context);
  showCountryPicker(
    context: context,
    useSafeArea: true,
    countryListTheme: CountryListThemeData(
      backgroundColor: theme.colorScheme.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      textStyle: theme.textTheme.bodyLarge,
      searchTextStyle: theme.textTheme.bodyLarge,
      inputDecoration: InputDecoration(
        hintText: context.l10n.editProfileSearchCountry,
        prefixIcon: const Icon(Icons.search_rounded),
      ),
    ),
    onSelect: onSelected,
  );
}
