import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip_companion.dart';
import 'package:rahhala_app/features/trip_history/domain/packing_ideas.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_dates.dart';

import 'trip_fakes.dart';

Trip _trip(String id, {DateTime? start, TripRequest? request}) => Trip.created(
      id: id,
      plan: samplePlan,
      request: request ?? sampleRequest,
      createdAt: DateTime(2026, 12, 26),
      companion: const TripCompanion().startingOn(start),
    );

void main() {
  group('TripCompanion', () {
    final companion = const TripCompanion()
        .startingOn(DateTime(2027, 1, 5, 18, 30))
        .withStop(0, 1, isVisited: true)
        .withPacking(const [
      PackingItem('Passport', isPacked: true),
      PackingItem('شاحن'),
    ]);

    test('comes back from the phone as it was', () {
      final trip = _trip('a').copyWith(companion: companion);
      final again = Trip.fromJson(trip.toJson());
      expect(again.companion, companion);
      expect(again, trip);
      expect(companion.startDate, DateTime(2027, 1, 5));
      expect(companion.packedCount, 1);
    });

    test('a trip that an earlier version wrote still opens', () {
      final json = _trip('a').toJson()..remove('companion');
      final trip = Trip.fromJson(json);
      expect(trip, _trip('a'));
      expect(trip.companion, const TripCompanion());
    });

    test('odd values do not take the trip away', () {
      final trip = Trip.fromJson({
        ..._trip('a').toJson(),
        'companion': const {
          'startDate': 'soon',
          'visited': '0-1',
          'packing': [
            {'name': ''},
            'Passport',
            {'name': 'Hat', 'isPacked': 'true'},
          ],
        },
      });
      expect(trip.plan, samplePlan);
      expect(trip.companion.startDate, isNull);
      expect(trip.companion.packing.map((item) => item.name), ['Hat']);
    });

    test('ticks belong to a version of the plan', () {
      final next = companion.forNewPlan();
      expect(next.isVisited(0, 1), isFalse);
      expect(next.startDate, companion.startDate);
      expect(next.packing, companion.packing);
      expect(next.forPreviousPlan().isVisited(0, 1), isTrue);
    });

    test('a stop can be ticked and unticked', () {
      final undone = companion.withStop(0, 1, isVisited: false);
      expect(undone.isVisited(0, 1), isFalse);
      expect(undone.withStop(1, 0, isVisited: true).visited, {'1-0'});
    });
  });

  group('dates', () {
    final start = DateTime(2027, 1, 5);

    test('tell where a trip stands', () {
      final trip = _trip('a', start: start);
      expect(trip.phaseOn(DateTime(2027, 1, 4, 23, 59)), TripPhase.upcoming);
      expect(trip.dayOn(DateTime(2027, 1, 4, 23, 59)), -1);
      expect(trip.phaseOn(DateTime(2027, 1, 5, 23, 59)), TripPhase.now);
      expect(trip.phaseOn(DateTime(2027, 1, 6)), TripPhase.past);
      expect(_trip('b').phaseOn(start), TripPhase.noDate);
      expect(_trip('b').dayOn(start), isNull);
    });

    test('count days and not hours when the clocks change', () {
      // Clocks go forward in many countries at the end of March.
      final trip = _trip('a', start: DateTime(2027, 3, 20));
      expect(trip.dayOn(DateTime(2027, 4, 20)), 31);
      expect(trip.dateOf(14), DateTime(2027, 4, 3));
    });

    test('order the trips as a traveler needs them', () {
      final trips = [
        _trip('plan'),
        _trip('last year', start: DateTime(2026, 1, 5)),
        _trip('next month', start: DateTime(2027, 2)),
        _trip('older plan'),
        _trip('last week', start: DateTime(2026, 12, 30)),
        _trip('today', start: start),
        _trip('tomorrow', start: DateTime(2027, 1, 6)),
      ];
      expect(sortedForTraveler(trips, start).map((trip) => trip.id), [
        'today',
        'tomorrow',
        'next month',
        'plan',
        'older plan',
        'last week',
        'last year',
      ]);
    });
  });

  group('packing ideas', () {
    TripRequest abroad(String season) => TripRequest(
          place: 'Norway',
          numberOfDays: 4,
          budget: '5000',
          interests: const ['Shopping'],
          season: season,
        );

    test('fit the season', () {
      final winter = packingIdeasFor(_trip('a', request: abroad('Winter')));
      expect(winter, contains(PackingIdea.jacket));
      expect(winter, isNot(contains(PackingIdea.swimwear)));
      final summer = packingIdeasFor(_trip('a', request: abroad('Summer')));
      expect(summer, contains(PackingIdea.swimwear));
      expect(summer, isNot(contains(PackingIdea.jacket)));
    });

    test('need no plug adapter inside Egypt', () {
      final inside = packingIdeasFor(_trip('a', request: customRequest));
      expect(inside, isNot(contains(PackingIdea.plugAdapter)));
      final outside = packingIdeasFor(_trip('a', request: abroad('Winter')));
      expect(outside, contains(PackingIdea.plugAdapter));
    });

    test('take the season from the date when nobody was asked for it', () {
      final ideas = packingIdeasFor(
        _trip('a', request: customRequest, start: DateTime(2027, 1, 5)),
      );
      expect(ideas, contains(PackingIdea.jacket));
      expect(ideas, isNot(contains(PackingIdea.sunscreen)));
    });

    test('are never offered twice', () {
      for (final season in ['Winter', 'Spring', 'Summer', 'Autumn', '']) {
        final ideas = packingIdeasFor(_trip('a', request: abroad(season)));
        expect(ideas.toSet(), hasLength(ideas.length));
      }
    });
  });
}
