import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:rahhala_app/core/theme/status_bar.dart';
import 'package:rahhala_app/core/constants/app_assets.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/theme/app_theme.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

/// Asks for a plan and shows the waiting screen on top of the questions, which
/// keep their answers.
void startTripCreation(BuildContext context, TripRequest request) {
  final cubit = sl<TripCreationCubit>();
  final state = cubit.state;
  if (state is TripCreationInProgress && state.request != request) {
    // Only one plan is made at a time, and the waiting screen would show the
    // wrong one.
    showAppNotification(
      context: context,
      title: context.l10n.tripStillPreparingTitle,
      message: context.l10n.tripAnotherPreparing,
      kind: NoticeKind.info,
    );
    return;
  }
  // The answer can come before the waiting screen is built.
  cubit.isWatched = true;
  unawaited(cubit.create(request));
  unawaited(Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const TripSplashScreen(),
      ),
    ),
  ));
}

/// The waiting screen while a plan is made. The traveler can leave it: the
/// plan is kept on the phone when it is ready.
class TripSplashScreen extends StatefulWidget {
  const TripSplashScreen({super.key});

  @override
  State<TripSplashScreen> createState() => _TripSplashScreenState();
}

class _TripSplashScreenState extends State<TripSplashScreen> {
  late Timer _textTimer;
  late final TripCreationCubit _creation;

  static const int _loadingMessageCount = 5;
  int _messageIndex = 0;

  @override
  void initState() {
    super.initState();
    _creation = context.read<TripCreationCubit>()..isWatched = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = _creation.state;
      state is TripCreationIdle
          ? Navigator.of(context).pop()
          : _onState(context, state);
    });

    _textTimer = Timer.periodic(const Duration(milliseconds: 2500), (timer) {
      if (mounted) {
        setState(() {
          _messageIndex = (_messageIndex + 1) % _loadingMessageCount;
        });
      }
    });
  }

  @override
  void dispose() {
    _textTimer.cancel();
    _creation.isWatched = false;
    super.dispose();
  }

  void _onState(BuildContext context, TripCreationState state) {
    switch (state) {
      case TripCreationDone(:final trip):
        _creation.acknowledge();
        // The questions are answered, so "Back" leads to the list of trips.
        unawaited(Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => TripDetailsScreen(trip: trip),
          ),
          (route) => route.isFirst || route.settings is Page,
        ));
      case TripCreationFailed(:final message):
        _creation.acknowledge();
        showAppNotification(
          context: context,
          title: context.l10n.commonError,
          message: message,
          kind: NoticeKind.error,
        );
        Navigator.of(context).pop();
      case TripCreationIdle():
      case TripCreationInProgress():
        break;
    }
  }

  void _tellThatWorkGoesOn() {
    // From now on the plan is announced by [TripReadyListener].
    _creation.isWatched = false;
    if (_creation.state is! TripCreationInProgress) return;
    showAppNotification(
      context: context,
      title: context.l10n.tripStillPreparingTitle,
      message: context.l10n.tripStillPreparingBody,
      kind: NoticeKind.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final isStill = MediaQuery.disableAnimationsOf(context);
    final messages = [
      l10n.tripLoadingPreference,
      l10n.tripLoadingHiddenGems,
      l10n.tripLoadingItinerary,
      l10n.tripLoadingExperiences,
      l10n.tripLoadingAlmostReady,
    ];

    return BlocListener<TripCreationCubit, TripCreationState>(
      listener: _onState,
      child: PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _tellThatWorkGoesOn();
        },
        child: Scaffold(
          backgroundColor: BrandColors.charcoal,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            systemOverlayStyle: statusBarOn(Brightness.dark),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    children: [
                      ExcludeSemantics(
                        child: Lottie.asset(
                          AppAssets.tripAnimation,
                          height: 230,
                          animate: !isStill,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.tripLoadingSubtitle,
                        textAlign: TextAlign.center,
                        style:
                            text.headlineSmall?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: isStill
                            ? Duration.zero
                            : const Duration(milliseconds: 500),
                        child: Text(
                          messages[_messageIndex],
                          key: ValueKey(_messageIndex),
                          textAlign: TextAlign.center,
                          style:
                              text.bodyLarge?.copyWith(color: BrandColors.sand),
                        ),
                      ),
                      const SizedBox(height: 28),
                      LinearProgressIndicator(
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                        color: BrandColors.sand,
                        backgroundColor: Colors.white24,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        l10n.tripLoadingLeaveHint,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
