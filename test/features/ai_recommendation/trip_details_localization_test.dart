import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_details_header.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_info_sections.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_save_button.dart';
import 'package:rahhala_app/features/chatbot/presentation/widgets/chat_input_field.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

const _plan = TripPlan(
  destination: 'Luxor',
  days: [],
  totalEstimatedCost: '500 EGP',
  budgetTips: '',
  travelTips: '',
  emergencyContact: '',
);

Future<void> _pump(WidgetTester tester, String language, Widget child) async {
  tester.view.physicalSize = const Size(1125, 2436);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        // A new language rebuilds the whole app.
        key: ValueKey(language),
        theme: ThemeData(fontFamily: 'Cairo'),
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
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

  Widget header() => TripDetailsHeader(
        plan: _plan,
        isRegenerating: false,
        onBack: () {},
        onRegenerate: () {},
      );
  const sections = TripInfoSections(
    budgetTips: '',
    travelTips: '',
    emergencyContact: '122',
  );

  testWidgets('trip details follow the Arabic app language', (tester) async {
    await _pump(tester, 'ar', header());
    expect(find.text('التكلفة الإجمالية: 500 EGP'), findsOneWidget);
    expect(find.textContaining('Total cost'), findsNothing);

    await _pump(tester, 'ar', sections);
    expect(find.text('نصائح الميزانية'), findsOneWidget);
    expect(find.text('نصائح السفر'), findsOneWidget);
    expect(find.text('Budget tips'), findsNothing);

    await _pump(
        tester, 'ar', TripSaveButton(isSaving: false, onSave: () async {}));
    expect(find.text('حفظ الرحلة'), findsOneWidget);
  });

  testWidgets('trip details keep their English texts', (tester) async {
    await _pump(tester, 'en', header());
    expect(find.text('Total cost: 500 EGP'), findsOneWidget);

    await _pump(tester, 'en', sections);
    expect(find.text('Budget tips'), findsOneWidget);
    expect(find.text('Travel tips'), findsOneWidget);
  });

  testWidgets('a long destination does not overflow the header',
      (tester) async {
    await _pump(
      tester,
      'en',
      TripDetailsHeader(
        plan: const TripPlan(
          destination: 'Sharm El Sheikh, Dahab, Nuweiba and Saint Catherine',
          days: [],
          totalEstimatedCost: 'between 12,000 and 18,000 Egyptian pounds',
          budgetTips: '',
          travelTips: '',
          emergencyContact: '',
        ),
        isRegenerating: false,
        onBack: () {},
        onRegenerate: () {},
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the chat field only offers actions that work', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      'en',
      ChatInputField(controller: controller, onSend: (_) {}),
    );
    expect(find.byIcon(Icons.attach_file_outlined), findsNothing);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
  });
}
