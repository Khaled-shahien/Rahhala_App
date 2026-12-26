import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/plan_words.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/localization/relative_day.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/widgets/app_image.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_dates.dart';
import 'package:rahhala_app/features/trip_history/presentation/trip_texts.dart';

/// A trip in the list of the traveler.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.today,
    required this.onTap,
    this.onDelete,
  });

  static const double _pictureWidth = 104;

  final Trip trip;
  final DateTime today;
  final VoidCallback onTap;

  /// Set for a trip that can be deleted.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final quiet =
        theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant);
    final phase = trip.phaseOn(today);
    final country = countryName(context, trip.country);
    final title =
        trip.plan.destination.isEmpty ? country : trip.plan.destination;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: _pictureWidth,
              child: ExcludeSemantics(child: AppImage(trip.plan.countryImage)),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: _pictureWidth),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (tripPhaseText(context, trip, today)
                              case final text?)
                            Text(
                              text,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: phase == TripPhase.past
                                    ? colors.onSurfaceVariant
                                    : colors.primary,
                              ),
                            ),
                          Text(title, style: theme.textTheme.titleMedium),
                          Text(
                            [
                              if (country.isNotEmpty && country != title)
                                isolate(country),
                              l10n.tripHistoryDaysCount(trip.numberOfDays),
                              if (isRealCost(trip.plan.totalEstimatedCost))
                                isolate(trip.plan.totalEstimatedCost),
                            ].join(' · '),
                            style: quiet,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            trip.isInAccount
                                ? l10n.tripHistoryCreated(
                                    pastDay(context, trip.createdAt,
                                        now: today),
                                  )
                                : l10n.tripHistoryOnThisPhone,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      tooltip: l10n.tripDelete(isolate(title)),
                      icon: const Icon(Icons.delete_outline_rounded),
                    )
                  else
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 12),
                      child: Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
