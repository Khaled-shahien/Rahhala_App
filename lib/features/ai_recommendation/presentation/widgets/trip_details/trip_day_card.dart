import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/plan_words.dart';
import 'package:rahhala_app/core/localization/relative_day.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/utils/external_links.dart';
import 'package:rahhala_app/core/widgets/app_image.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/day_map.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_dates.dart';

/// One day of the plan. Open, it shows the map and the stops along a line
/// that fills up while the traveler ticks them off.
class TripDayCard extends StatelessWidget {
  const TripDayCard({
    super.key,
    required this.trip,
    required this.index,
    required this.onStopChanged,
    this.isInitiallyOpen = false,
  });

  final Trip trip;

  /// Counted from 0.
  final int index;
  final bool isInitiallyOpen;
  final void Function(int stop, {required bool isVisited}) onStopChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final day = trip.plan.days[index];
    final date = trip.dateOf(index);
    final visited = [
      for (var i = 0; i < day.activities.length; i++)
        trip.companion.isVisited(index, i),
    ];
    final done = visited.where((isDone) => isDone).length;
    final facts = [
      if (done == 0)
        l10n.tripStopsCount(day.activities.length)
      else
        l10n.tripStopsVisited(done, day.activities.length),
      if (isRealCost(day.estimatedDayCost)) isolate(day.estimatedDayCost),
    ].join(' · ');

    return Card(
      child: Theme(
        // An open tile draws no lines above and below itself.
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey('day-$index'),
          initiallyExpanded: isInitiallyOpen,
          tilePadding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  l10n.tripDetailsDay(day.day),
                  if (date != null) weekdayDate(context, date),
                ].join(' · '),
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: theme.colorScheme.primary),
              ),
              if (day.title.isNotEmpty)
                Text(day.title, style: theme.textTheme.titleMedium),
            ],
          ),
          subtitle: Text(
            facts,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          children: [
            if (day.stops.isNotEmpty) ...[
              DayMap(stops: day.stops, firstTarget: _firstTarget(day, visited)),
              const SizedBox(height: 16),
            ],
            for (final (i, activity) in day.activities.indexed)
              _Stop(
                activity: activity,
                number: i + 1,
                destination: trip.plan.destination,
                isVisited: visited[i],
                isPreviousVisited: i > 0 && visited[i - 1],
                isFirst: i == 0,
                isLast: i == day.activities.length - 1,
                onChanged: (isVisited) =>
                    onStopChanged(i, isVisited: isVisited),
              ),
          ],
        ),
      ),
    );
  }

  /// The first stop on the map that is still to come.
  static int _firstTarget(DailyPlan day, List<bool> visited) {
    final next = day.stops.indexWhere((stop) => !visited[stop.number - 1]);
    return next < 0 ? 0 : next;
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.activity,
    required this.number,
    required this.destination,
    required this.isVisited,
    required this.isPreviousVisited,
    required this.isFirst,
    required this.isLast,
    required this.onChanged,
  });

  static const double _lineWidth = 48;
  static const double _nodeSize = 34;

  final Activity activity;
  final int number;
  final String destination;
  final bool isVisited;
  final bool isPreviousVisited;
  final bool isFirst;
  final bool isLast;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final quiet =
        theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant);
    final facts = [
      if (activity.time.isNotEmpty) isolate(planWord(l10n, activity.time)),
      if (isRealCost(activity.estimatedCost)) isolate(activity.estimatedCost),
    ].join(' · ');
    final point = activity.point;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final way in activity.transportation)
          if (way.method.isNotEmpty)
            _OnLine(
              isDone: isPreviousVisited && isVisited,
              hasLine: !isFirst,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        transportIcon(way.method),
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_wayText(context, way), style: quiet)),
                  ],
                ),
              ),
            ),
        Stack(
          children: [
            // Up to the middle of the node, and from there to the next stop.
            if (!isFirst)
              _line(context, top: 0, height: 16, isDone: isPreviousVisited),
            if (!isLast) _line(context, top: 16, bottom: 0, isDone: isVisited),
            PositionedDirectional(
              start: 0,
              top: 0,
              child: _Node(number: number, isVisited: isVisited),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: _lineWidth,
                bottom: isLast ? 8 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    activity.place,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (facts.isNotEmpty) Text(facts, style: quiet),
                  if (activity.image != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 150,
                        child: AppImage(activity.image),
                      ),
                    ),
                  ],
                  if (activity.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      activity.description,
                      textDirection: textDirectionOf(activity.description),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilterChip(
                        label: Text(
                          l10n.tripStopVisited,
                          semanticsLabel:
                              '${l10n.tripStopVisited}: ${activity.place}',
                        ),
                        selected: isVisited,
                        onSelected: onChanged,
                      ),
                      TextButton.icon(
                        onPressed: () => openExternal(
                          context,
                          point == null
                              ? mapsSearchUri('${activity.place}, $destination')
                              : mapsDirectionsUri(
                                  point.latitude,
                                  point.longitude,
                                ),
                        ),
                        icon: const Icon(Icons.directions_outlined, size: 20),
                        label: Text(
                          l10n.tripStopDirections,
                          semanticsLabel:
                              '${l10n.tripStopDirections}: ${activity.place}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _wayText(BuildContext context, Transportation way) {
    final l10n = context.l10n;
    final method = isolate(planWord(l10n, way.method));
    final from = isolate(way.from);
    final to = isolate(way.to);
    return [
      if (way.from.isEmpty || way.to.isEmpty)
        method
      else
        l10n.tripTransport(method, from, to),
      if (isRealCost(way.estimatedCost)) isolate(way.estimatedCost),
    ].join(' · ');
  }

  static Widget _line(
    BuildContext context, {
    required double top,
    double? height,
    double? bottom,
    required bool isDone,
  }) =>
      PositionedDirectional(
        start: _nodeSize / 2 - _LineBar.width / 2,
        top: top,
        height: height,
        bottom: bottom,
        child: _LineBar(isDone: isDone),
      );
}

/// Content between two stops, beside the line that joins them.
class _OnLine extends StatelessWidget {
  const _OnLine({
    required this.child,
    required this.isDone,
    required this.hasLine,
  });

  final Widget child;
  final bool isDone;
  final bool hasLine;

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          if (hasLine)
            PositionedDirectional(
              start: _Stop._nodeSize / 2 - _LineBar.width / 2,
              top: 0,
              bottom: 0,
              child: _LineBar(isDone: isDone),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: _Stop._lineWidth),
            child: child,
          ),
        ],
      );
}

class _LineBar extends StatelessWidget {
  const _LineBar({required this.isDone});

  static const double width = 4;

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      width: width,
      color: isDone ? colors.primary : colors.outlineVariant,
    );
  }
}

/// The number of a stop, or a tick when the traveler has been there.
class _Node extends StatelessWidget {
  const _Node({required this.number, required this.isVisited});

  final int number;
  final bool isVisited;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return CircleAvatar(
      radius: _Stop._nodeSize / 2,
      backgroundColor: colors.primary,
      child: isVisited
          ? Icon(Icons.check_rounded, size: 20, color: colors.onPrimary)
          : CircleAvatar(
              radius: _Stop._nodeSize / 2 - 2.5,
              backgroundColor: colors.surfaceContainerLow,
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  '$number',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
    );
  }
}

/// The planner names the way to travel in English or Arabic, in its own words.
IconData transportIcon(String method) {
  final text = method.toLowerCase();
  bool has(List<String> words) => words.any(text.contains);
  if (has(['walk', 'foot', 'مشي', 'سير'])) return Icons.directions_walk_rounded;
  if (has(['boat', 'ferry', 'felucca', 'cruise', 'مركب', 'فلوك', 'عبّارة'])) {
    return Icons.directions_boat_outlined;
  }
  if (has(['metro', 'subway', 'مترو'])) return Icons.subway_outlined;
  if (has(['train', 'tram', 'قطار', 'ترام'])) return Icons.train_outlined;
  if (has(['flight', 'plane', 'طيران', 'طائرة'])) return Icons.flight_outlined;
  if (has(['bus', 'أوتوبيس', 'حافلة', 'باص'])) {
    return Icons.directions_bus_outlined;
  }
  if (has(['bike', 'bicycle', 'دراج'])) return Icons.directions_bike_rounded;
  return Icons.local_taxi_outlined;
}
