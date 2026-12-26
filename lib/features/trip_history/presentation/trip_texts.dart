import 'package:flutter/widgets.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/plan_words.dart';
import 'package:rahhala_app/core/localization/relative_day.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_dates.dart';

/// Where a trip stands today, such as "Starts in 12 days" or "Today is day 2".
/// Null for a trip without a date.
String? tripPhaseText(BuildContext context, Trip trip, DateTime today) {
  final day = trip.dayOn(today);
  if (day == null) return null;
  return switch (trip.phaseOn(today)) {
    TripPhase.noDate => null,
    TripPhase.upcoming => context.l10n.tripStartsIn(-day),
    TripPhase.now => context.l10n.tripTodayIsDay(day + 1),
    TripPhase.past => context.l10n.tripIsOver,
  };
}

/// The first and the last day, such as "Mon, 5 Jan – Wed, 7 Jan".
String? tripDatesText(BuildContext context, Trip trip) {
  final first = trip.startDate;
  if (first == null) return null;
  final days =
      trip.plan.days.isEmpty ? trip.numberOfDays : trip.plan.days.length;
  final last = trip.dateOf(days < 1 ? 0 : days - 1)!;
  return first == last
      ? weekdayDate(context, first)
      : context.l10n.tripDateRange(
          weekdayDate(context, first), weekdayDate(context, last));
}

/// The whole plan as a message to send to somebody.
String tripAsText(BuildContext context, Trip trip) {
  final l10n = context.l10n;
  final plan = trip.plan;
  final dates = tripDatesText(context, trip);
  final lines = <String>[
    l10n.tripShareTitle(plan.destination, trip.plan.days.length),
    if (dates != null) dates,
    if (isRealCost(plan.totalEstimatedCost))
      l10n.tripDetailsTotalCost(plan.totalEstimatedCost),
  ];
  for (final (index, day) in plan.days.indexed) {
    final date = trip.dateOf(index);
    lines
      ..add('')
      ..add([
        l10n.tripDetailsDay(day.day),
        if (date != null) weekdayDate(context, date),
        if (day.title.isNotEmpty) day.title,
      ].join(' · '));
    for (final (i, activity) in day.activities.indexed) {
      lines.add([
        '${i + 1}. ${activity.place}',
        if (activity.time.isNotEmpty) planWord(l10n, activity.time),
        if (isRealCost(activity.estimatedCost)) activity.estimatedCost,
      ].join(' · '));
    }
  }
  return lines.join('\n');
}
