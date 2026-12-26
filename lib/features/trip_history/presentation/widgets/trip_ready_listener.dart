import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

/// Tells the traveler, anywhere in the app, that a plan is ready after they
/// left the waiting screen.
class TripReadyListener extends StatelessWidget {
  const TripReadyListener({
    super.key,
    required this.cubit,
    required this.navigatorKey,
    required this.child,
  });

  final TripCreationCubit cubit;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TripCreationCubit, TripCreationState>(
      bloc: cubit,
      listener: (context, state) {
        if (cubit.isWatched) return;
        switch (state) {
          case TripCreationDone(:final trip):
            cubit.acknowledge();
            showAppNotification(
              context: context,
              title: context.l10n.tripReady,
              message: trip.plan.destination,
              actionLabel: context.l10n.tripOpen,
              onAction: () => _open(trip),
            );
          case TripCreationFailed(:final message):
            cubit.acknowledge();
            showAppNotification(
              context: context,
              title: context.l10n.commonError,
              message: message,
              kind: NoticeKind.error,
            );
          case TripCreationIdle():
          case TripCreationInProgress():
            break;
        }
      },
      child: child,
    );
  }

  void _open(Trip trip) => unawaited(navigatorKey.currentState?.push(
        MaterialPageRoute<void>(builder: (_) => TripDetailsScreen(trip: trip)),
      ));
}
