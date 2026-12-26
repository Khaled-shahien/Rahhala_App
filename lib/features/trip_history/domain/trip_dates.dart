import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

enum TripPhase { noDate, upcoming, now, past }

/// Where a trip stands on a given day.
extension TripDates on Trip {
  DateTime? get startDate => companion.startDate;

  /// The day of the plan that falls on [today], counted from 0. It is
  /// negative before the start. Null without a start date.
  int? dayOn(DateTime today) {
    final start = startDate;
    // Days in UTC always have 24 hours, also when the clocks change.
    return start == null ? null : _day(today).difference(_day(start)).inDays;
  }

  TripPhase phaseOn(DateTime today) {
    final day = dayOn(today);
    if (day == null) return TripPhase.noDate;
    if (day < 0) return TripPhase.upcoming;
    return day < _length ? TripPhase.now : TripPhase.past;
  }

  /// The date of the day of the plan with this [index].
  DateTime? dateOf(int index) {
    final start = startDate;
    return start == null
        ? null
        : DateTime(start.year, start.month, start.day + index);
  }

  int get _length {
    final days = plan.days.isEmpty ? numberOfDays : plan.days.length;
    return days < 1 ? 1 : days;
  }

  static DateTime _day(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);
}

/// The trips with the next one first: what is going on, then what comes up,
/// then the plans without a date and at last what is over. [trips] come with
/// the newest plan first and keep that order inside a group.
List<Trip> sortedForTraveler(List<Trip> trips, DateTime today) {
  final groups = {for (final phase in TripPhase.values) phase: <Trip>[]};
  for (final trip in trips) {
    groups[trip.phaseOn(today)]!.add(trip);
  }
  int byStart(Trip a, Trip b) => a.startDate!.compareTo(b.startDate!);
  return [
    ...groups[TripPhase.now]!..sort(byStart),
    ...groups[TripPhase.upcoming]!..sort(byStart),
    ...groups[TripPhase.noDate]!,
    ...groups[TripPhase.past]!..sort((a, b) => byStart(b, a)),
  ];
}
