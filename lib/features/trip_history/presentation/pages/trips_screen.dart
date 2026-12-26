import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/core/widgets/skeleton.dart';
import 'package:rahhala_app/core/widgets/tab_header.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/ai_recommendation_flow_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/custom_trip/presentation/pages/custom_trip_flow_screen.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_state.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_dates.dart';
import 'package:rahhala_app/features/trip_history/presentation/widgets/trip_card.dart';

/// The tab for planning a trip and for the trips that are already planned.
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key, this.isGuest = false});

  final bool isGuest;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) {
          final cubit = sl<TripHistoryCubit>();
          unawaited(cubit.loadTrips());
          return cubit;
        },
        child: _TripsView(isGuest: isGuest),
      );
}

class _TripsView extends StatelessWidget {
  const _TripsView({required this.isGuest});

  final bool isGuest;

  static void _open(BuildContext context, Widget page) =>
      unawaited(Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => page),
      ));

  Future<void> _delete(BuildContext context, Trip trip) async {
    final cubit = context.read<TripHistoryCubit>();
    showAppNotification(
      context: context,
      title: context.l10n.tripHistoryDeleted,
      message: trip.plan.destination,
      actionLabel: context.l10n.commonUndo,
      onAction: () => unawaited(cubit.undoDelete(trip)),
    );
    await cubit.delete(trip);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<TripHistoryCubit, TripHistoryState>(
      builder: (context, state) => RefreshIndicator(
        onRefresh: context.read<TripHistoryCubit>().loadTrips,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: PageWidth(
                maxWidth: 760,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TabHeader(
                      title: l10n.tripsTitle,
                      subtitle: l10n.tripsSubtitle,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Card(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Column(
                          children: [
                            _PlanTile(
                              icon: Icons.public_rounded,
                              title: l10n.tripTypeGeneral,
                              description: l10n.tripTypeGeneralDesc,
                              onTap: () => _open(
                                context,
                                const AIRecommendationFlowScreen(),
                              ),
                            ),
                            Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer
                                  .withValues(alpha: 0.15),
                            ),
                            _PlanTile(
                              icon: Icons.place_outlined,
                              title: l10n.tripTypeCustom,
                              description: l10n.tripTypeCustomDesc,
                              onTap: () => _open(
                                context,
                                const CustomTripFlowScreen(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        24,
                        20,
                        8,
                      ),
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.tripHistoryTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                    if (state.trips.isNotEmpty) _note(context, state),
                  ],
                ),
              ),
            ),
            _content(context, state),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  /// The trips on the phone stay useful without an account or a connection.
  Widget _note(BuildContext context, TripHistoryState state) {
    final l10n = context.l10n;
    if (isGuest || state.requiresLogin) {
      return _Note(
        icon: Icons.phone_android_rounded,
        text: l10n.tripsGuestNote,
        actionLabel: l10n.commonLogin,
        onAction: () => openLogin(context),
      );
    }
    if (state.error == null) return const SizedBox.shrink();
    return _Note(
      icon: Icons.cloud_off_rounded,
      text: l10n.tripHistoryOffline,
      actionLabel: l10n.commonTryAgain,
      onAction: () => unawaited(context.read<TripHistoryCubit>().loadTrips()),
    );
  }

  Widget _content(BuildContext context, TripHistoryState state) {
    final l10n = context.l10n;
    if (state.trips.isNotEmpty) {
      final today = DateTime.now();
      final trips = sortedForTraveler(state.trips, today);
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: trips.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final trip = trips[index];
            return PageWidth(
              key: ValueKey(trip.id),
              maxWidth: 728,
              child: TripCard(
                trip: trip,
                today: today,
                onTap: () => _open(context, TripDetailsScreen(trip: trip)),
                onDelete: trip.isInAccount
                    ? null
                    : () => unawaited(_delete(context, trip)),
              ),
            );
          },
        ),
      );
    }
    if (state.isLoading) {
      return const SliverToBoxAdapter(
        child: SizedBox(
          height: 260,
          child: SkeletonList(itemHeight: 112, itemCount: 2),
        ),
      );
    }
    final hasFailed = state.error != null && !isGuest && !state.requiresLogin;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: hasFailed
          ? MessageView(
              icon: Icons.cloud_off_rounded,
              title: state.error!,
              actionLabel: l10n.commonTryAgain,
              onAction: context.read<TripHistoryCubit>().loadTrips,
            )
          : MessageView(
              icon: Icons.luggage_outlined,
              title: l10n.tripHistoryNoPlans,
              message: l10n.tripHistoryNoPlansDesc,
            ),
    );
  }
}

/// One way to plan a trip.
class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    return ListTile(
      onTap: onTap,
      iconColor: ink,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Icon(icon, size: 30),
      title: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(color: ink),
      ),
      subtitle: Text(
        description,
        style: theme.textTheme.bodyMedium?.copyWith(color: ink),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 12, 8),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
            TextButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      );
}
