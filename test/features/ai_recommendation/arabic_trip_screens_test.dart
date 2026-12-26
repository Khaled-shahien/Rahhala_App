import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/features/home/presentation/widgets/place_card.dart';
import 'package:rahhala_app/features/nearby/data/models/nearby_place_model.dart';
import 'package:rahhala_app/features/nearby/presentation/nearby_category_label.dart';
import 'package:rahhala_app/features/nearby/presentation/widgets/nearby_place_card.dart';
import 'package:rahhala_app/l10n/generated/app_localizations_ar.dart';

import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadAppFont);

  testWidgets('nearby places follow the Arabic app language', (tester) async {
    NearbyPlaceModel place({required bool open}) => NearbyPlaceModel(
          id: '1',
          name: 'Place',
          primaryCategory: 'Cafe',
          categories: const ['Cafe'],
          vicinity: 'Street',
          latitude: 30,
          longitude: 31,
          distanceMeters: 100,
          distanceText: '100 m',
          openNow: open,
        );

    await pumpPart(
        tester, language: 'ar', NearbyPlaceCard(place: place(open: true)));
    expect(find.text('مفتوح الآن'), findsOneWidget);
    expect(find.text('مقاهٍ'), findsOneWidget);
    expect(find.textContaining('100 م'), findsOneWidget);

    await pumpPart(
        tester, language: 'en', NearbyPlaceCard(place: place(open: false)));
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('Cafe'), findsOneWidget);
  });

  testWidgets('a place name starts at the reading side', (tester) async {
    final card = PlaceCard(
      name: 'Luxor',
      country: 'Egypt',
      imageUrl: '',
      isFavourite: false,
      onTap: () {},
      onFavouriteTap: () {},
    );
    await pumpPart(tester, language: 'en', card);
    expect(tester.getCenter(find.text('Luxor')).dx, lessThan(195));
    await pumpPart(tester, language: 'ar', card);
    expect(tester.getCenter(find.text('Luxor')).dx, greaterThan(195));
  });

  test('an unknown nearby category is shown as the API sent it', () {
    expect(nearbyCategoryLabel(AppLocalizationsAr(), 'Museum'), 'Museum');
  });

  testWidgets('country names are translated for the reader', (tester) async {
    late BuildContext context;
    await pumpPart(
      tester,
      language: 'ar',
      Builder(builder: (c) {
        context = c;
        return const SizedBox();
      }),
    );
    final egypt = Country.tryParse('Egypt')!;
    expect(egypt.getTranslatedName(context), 'مصر');
    expect(egypt.name, 'Egypt');
  });

  test('a distance keeps its own reading order', () {
    expect(isolate('12.4 km'), '\u206812.4 km\u2069');
  });
}
