import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/plan_words.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/widgets/choice_sheet.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_dates.dart';
import 'package:rahhala_app/features/trip_history/presentation/pages/packing_list_screen.dart';
import 'package:rahhala_app/features/trip_history/presentation/trip_texts.dart';

/// The top of a plan: where, how long, what it costs, when it starts and what
/// to pack.
class TripSummary extends StatelessWidget {
  const TripSummary({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final plan = trip.plan;
    final phase = tripPhaseText(context, trip, DateTime.now());
    final facts = [
      l10n.tripHistoryDaysCount(
        plan.days.isEmpty ? trip.numberOfDays : plan.days.length,
      ),
      if (isRealCost(plan.totalEstimatedCost))
        l10n.tripDetailsTotalCost(isolate(plan.totalEstimatedCost)),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(plan.destination, style: theme.textTheme.headlineMedium),
        ),
        Text(
          facts,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              trip.isInAccount
                  ? Icons.cloud_done_outlined
                  : Icons.phone_android_rounded,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                trip.isInAccount
                    ? l10n.tripDetailsInAccount
                    : l10n.tripHistoryOnThisPhone,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
        if (trip.hasDays) ...[
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(
                    tripDatesText(context, trip) ?? l10n.tripChooseStart,
                  ),
                  subtitle: Text(phase ?? l10n.tripChooseStartHint),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: () => unawaited(_changeDate(context)),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.luggage_outlined),
                  title: Text(l10n.packingTitle),
                  subtitle: trip.companion.packing.isEmpty
                      ? Text(l10n.packingEmptyHint)
                      : Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 4),
                          child: PackingProgress(companion: trip.companion),
                        ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => unawaited(PackingListScreen.open(context)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _changeDate(BuildContext context) async {
    final cubit = context.read<TripPlanCubit>();
    final l10n = context.l10n;
    final current = trip.startDate;
    if (current != null) {
      final isNewDate = await showChoiceSheet<bool>(
        context,
        title: l10n.tripStartDate,
        choices: [
          Choice(true, l10n.tripChangeDate, icon: Icons.edit_calendar_outlined),
          Choice(false, l10n.tripRemoveDate, icon: Icons.event_busy_outlined),
        ],
      );
      if (isNewDate == null) return;
      if (!isNewDate) {
        await cubit.changeCompanion((companion) => companion.startingOn(null));
        return;
      }
      if (!context.mounted) return;
    }
    final today = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(today.year - 1, today.month, today.day);
    final last = DateTime(today.year + 3, today.month, today.day);
    final isInRange =
        current != null && !current.isBefore(first) && !current.isAfter(last);
    final date = await showDatePicker(
      context: context,
      initialDate: isInRange ? current : today,
      firstDate: first,
      lastDate: last,
      helpText: l10n.tripStartDate,
    );
    if (date == null || cubit.isClosed) return;
    await cubit.changeCompanion((companion) => companion.startingOn(date));
  }
}
