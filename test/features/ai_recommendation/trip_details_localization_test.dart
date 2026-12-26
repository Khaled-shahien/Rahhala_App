import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_notes.dart';
import 'package:rahhala_app/features/chatbot/presentation/widgets/chat_input_field.dart';

import '../../helpers/test_app.dart';
import '../../helpers/trip_harness.dart';
import '../trips/trip_fakes.dart';

void main() {
  late TripHarness app;

  setUpAll(TripHarness.setUpAll);

  setUp(() async {
    app = TripHarness();
    await app.setUp();
  });

  tearDown(() => app.tearDown());

  for (final language in ['ar', 'en']) {
    testWidgets('a plan speaks the language of the app ($language)',
        (tester) async {
      final l10n = texts(language);
      final other = texts(language == 'ar' ? 'en' : 'ar');
      await app.pump(
        tester,
        TripDetailsScreen(trip: draftTrip),
        language: language,
        size: const Size(390, 2600),
      );
      await letTimePass(tester);

      expect(
        find.textContaining(l10n.tripDetailsTotalCost(isolate('900 EGP'))),
        findsOneWidget,
      );
      for (final (now, before) in [
        (l10n.tripDetailsBudgetTips, other.tripDetailsBudgetTips),
        (l10n.tripDetailsTravelTips, other.tripDetailsTravelTips),
        (l10n.tripDetailsEmergencyContacts, other.tripDetailsEmergencyContacts),
        (l10n.tripDetailsSave, other.tripDetailsSave),
        (l10n.packingTitle, other.packingTitle),
      ]) {
        expect(find.text(now), findsOneWidget);
        expect(find.text(before), findsNothing);
      }
      // What the planner wrote stays as it is.
      expect(find.text('Karnak'), findsOneWidget);
    });
  }

  testWidgets('notes without a text are left out', (tester) async {
    await pumpPart(
      tester,
      const TripNotes(
        plan: TripPlan(
          destination: 'Luxor',
          days: [],
          totalEstimatedCost: '',
          budgetTips: ' ',
          travelTips: '',
          emergencyContact: '122',
        ),
      ),
    );
    final en = texts();
    expect(find.text(en.tripDetailsBudgetTips), findsNothing);
    expect(find.text(en.tripDetailsTravelTips), findsNothing);
    expect(find.text(en.tripDetailsEmergencyContacts), findsOneWidget);
  });

  testWidgets('a long destination fits a small phone with large text',
      (tester) async {
    final plan = TripPlan.fromJson({
      ...samplePlan.toJson(),
      'destination': 'Sharm El Sheikh, Dahab, Nuweiba and Saint Catherine',
      'totalEstimatedCost': 'between 12,000 and 18,000 Egyptian pounds',
    });
    await app.pump(
      tester,
      TripDetailsScreen(trip: draftTrip.withNewPlan(plan)),
      size: smallPhone,
      textScale: 2,
    );
    await letTimePass(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the chat field only offers actions that work', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final sent = <String>[];
    await pumpPart(
      tester,
      ChatInputField(controller: controller, onSend: sent.add),
    );
    expect(find.byType(IconButton), findsOneWidget);
    final send = find.byIcon(Icons.send_rounded);
    await tester.tap(send);
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextField), '  Luxor?  ');
    await tester.pump();
    await tester.tap(send);
    expect(sent, ['Luxor?']);
    expect(controller.text, isEmpty);
  });
}
