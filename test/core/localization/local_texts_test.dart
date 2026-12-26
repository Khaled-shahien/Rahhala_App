import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/localization/distance.dart';
import 'package:rahhala_app/core/localization/duration_text.dart';
import 'package:rahhala_app/core/localization/plan_words.dart';
import 'package:rahhala_app/core/localization/relative_day.dart';
import 'package:rahhala_app/core/utils/bidi.dart';

import '../../helpers/test_app.dart';

void main() {
  final en = texts();
  final ar = texts('ar');

  Future<BuildContext> contextIn(WidgetTester tester, String language) async {
    late BuildContext context;
    await pumpPart(
      tester,
      Builder(builder: (c) {
        context = c;
        return const SizedBox();
      }),
      language: language,
    );
    return context;
  }

  test('distances use the unit that fits', () {
    expect(distanceText(en, 349.6), '350 m');
    expect(distanceText(en, 4800), '${isolate('4.8')} km');
    expect(distanceText(en, 12400), '${isolate('12')} km');
    expect(distanceText(ar, 350), '350 م');
  });

  test('a distance of the server is told in the language of the app', () {
    expect(serverDistance(ar, '4.8 km'), '${isolate('4.8')} كم');
    expect(serverDistance(ar, '1,240 m'), '${isolate('1.2')} كم');
    expect(serverDistance(ar, 'close by'), isolate('close by'));
  });

  test('times of the server are read and told again', () {
    expect(parseDuration('1 hour 5 mins'), const Duration(minutes: 65));
    expect(parseDuration('2 days 3 hours'), const Duration(hours: 51));
    expect(parseDuration('soon'), isNull);
    expect(durationText(en, const Duration(seconds: 61)), '2 min');
    expect(durationText(en, const Duration(minutes: 65)), '1 h 5 min');
    expect(durationText(ar, const Duration(minutes: 25)), '25 د');
    expect(durationText(en, Duration.zero), '1 min');
  });

  testWidgets('a day of the past is counted in calendar days', (tester) async {
    final now = DateTime(2026, 12, 26, 0, 30);
    final english = await contextIn(tester, 'en');
    // One hour ago, but yesterday.
    expect(
      pastDay(english, DateTime(2026, 12, 25, 23, 30), now: now),
      'yesterday',
    );
    expect(pastDay(english, DateTime(2026, 12, 26), now: now), 'today');
    expect(pastDay(english, DateTime(2026, 12, 20), now: now), '6 days ago');
    expect(pastDay(english, DateTime(2026, 11, 2), now: now), 'Nov 2, 2026');
    // The clock of the phone was wrong once.
    expect(pastDay(english, DateTime(2027), now: now), 'Jan 1, 2027');

    final arabic = await contextIn(tester, 'ar');
    expect(pastDay(arabic, DateTime(2026, 12, 24), now: now), 'منذ يومين');
    expect(pastDay(arabic, DateTime(2026, 12, 21), now: now), 'منذ 5 أيام');
  });

  testWidgets('countries are named and found in both languages',
      (tester) async {
    final arabic = await contextIn(tester, 'ar');
    expect(countryName(arabic, 'Egypt'), 'مصر');
    expect(countryName(arabic, 'UAE'), contains('الإمارات'));
    expect(countryName(arabic, 'Atlantis'), 'Atlantis');
    expect(countryName(arabic, ''), '');
    expect(countrySearchNames('Egypt'), containsAll(['Egypt', 'مصر']));
    expect(countrySearchNames('Atlantis'), ['Atlantis']);
  });

  test('usual words of a plan follow the language, others stay', () {
    expect(planWord(ar, 'Morning '), 'صباحًا');
    expect(planWord(en, 'morning'), 'Morning');
    expect(planWord(ar, 'Private car'), 'سيارة');
    expect(planWord(ar, '09:00 AM'), '09:00 AM');
    expect(planWord(ar, 'Horse carriage'), 'Horse carriage');
  });

  test('a cost of nothing is not shown as a zero', () {
    expect(isRealCost('0'), isFalse);
    expect(isRealCost('0 EGP'), isFalse);
    expect(isRealCost(' '), isFalse);
    expect(isRealCost('10 EGP'), isTrue);
    expect(isRealCost('Free'), isTrue);
  });
}
