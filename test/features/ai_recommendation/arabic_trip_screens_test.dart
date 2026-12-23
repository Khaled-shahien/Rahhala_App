import 'dart:async';
import 'dart:io';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/expansion_tile_components.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_details_header.dart';
import 'package:rahhala_app/features/home/data/models/home_model.dart';
import 'package:rahhala_app/features/home/presentation/widgets/place_card.dart';
import 'package:rahhala_app/features/nearby/data/models/nearby_place_model.dart';
import 'package:rahhala_app/features/nearby/presentation/nearby_category_label.dart';
import 'package:rahhala_app/features/nearby/presentation/widgets/nearby_place_card.dart';
import 'package:rahhala_app/features/onboarding/data/models/onboarding_model.dart';
import 'package:rahhala_app/features/onboarding/presentation/widgets/onboarding_page_widget.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';
import 'package:rahhala_app/l10n/generated/app_localizations_ar.dart';

/// Leaves every picture loading, so a card can be tested without a network.
class _PendingHttpClient extends Fake implements HttpClient {
  @override
  set autoUncompress(bool value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) =>
      Completer<HttpClientRequest>().future;
}

Future<void> _pump(WidgetTester tester, String language, Widget child) async {
  tester.view.physicalSize = const Size(1125, 2436);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        key: ValueKey(language),
        theme: ThemeData(fontFamily: 'Cairo'),
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          CountryLocalizations.delegate,
          ...AppLocalizations.localizationsDelegates,
        ],
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() async {
    // The test font is much wider than the one the app ships with.
    final font = FontLoader('Cairo')
      ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
    await font.load();
  });

  testWidgets('the cover picture stays opposite the header text',
      (tester) async {
    final header = TripDetailsHeader(
      plan: const TripPlan(
        destination: 'Luxor',
        days: [],
        totalEstimatedCost: '500 EGP',
        budgetTips: '',
        travelTips: '',
        emergencyContact: '',
      ),
      isRegenerating: false,
      onBack: () {},
      onRegenerate: () {},
    );
    final cover = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/images/cover.png',
    );
    Positioned box() => tester.widget<Positioned>(
          find.ancestor(of: cover, matching: find.byType(Positioned)).first,
        );

    await _pump(tester, 'en', header);
    expect(box().right, isNotNull);
    expect(box().left, isNull);

    await _pump(tester, 'ar', header);
    expect(box().left, isNotNull);
    expect(box().right, isNull);
    expect(tester.widget<Image>(cover).matchTextDirection, isTrue);
  });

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

    await _pump(tester, 'ar', NearbyPlaceCard(place: place(open: true)));
    expect(find.text('مفتوح الآن'), findsOneWidget);
    expect(find.text('مقاهٍ'), findsOneWidget);
    expect(find.text(isolate('100 m')), findsOneWidget);

    await _pump(tester, 'en', NearbyPlaceCard(place: place(open: false)));
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('Cafe'), findsOneWidget);
  });

  testWidgets('a place name on two lines fits its row', (tester) async {
    await _pump(
      tester,
      'ar',
      const SizedBox(
        width: 260,
        child: TimelineWrapper(
          timelineColor: Colors.brown,
          child: CustomExpansionTile(
            iconColor: Colors.black,
            collapsedIconColor: Colors.black,
            leading: NumberCircle(
              number: 1,
              backgroundColor: Colors.brown,
              textColor: Colors.white,
            ),
            title: Text(
              'Grand Egyptian Museum and the Solar Boat hall',
              style: TextStyle(fontSize: 18),
            ),
            children: [SizedBox()],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('an onboarding page fits a short screen', (tester) async {
    await _pump(
      tester,
      'ar',
      SizedBox(
        height: 420,
        child: OnboardingPageWidget(
          page: OnboardingModel(
            title: 'اكتشف\nوجهات',
            subtitle: 'مذهلة',
            description: 'من النيل إلى الصحراء — رحلتك\nالمصرية تبدأ من هنا.',
            images: const [],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a place name starts at the reading side', (tester) async {
    debugNetworkImageHttpClientProvider = _PendingHttpClient.new;
    final card = PlaceCard(
      place: PlaceModel.fromJson(const {
        'name': 'Luxor',
        'country': 'Egypt',
      }),
      isFav: false,
      onTap: () {},
      onFavTap: () {},
    );
    await _pump(tester, 'en', card);
    expect(tester.getCenter(find.text('Luxor')).dx, lessThan(188));
    await _pump(tester, 'ar', card);
    expect(tester.getCenter(find.text('Luxor')).dx, greaterThan(188));
    debugNetworkImageHttpClientProvider = null;
  });

  test('an unknown nearby category is shown as the API sent it', () {
    expect(nearbyCategoryLabel(AppLocalizationsAr(), 'Museum'), 'Museum');
  });

  testWidgets('country names are translated for the reader', (tester) async {
    late BuildContext context;
    await _pump(
      tester,
      'ar',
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
