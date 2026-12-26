import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:rahhala_app/core/constants/app_colors.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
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
        unawaited(Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => TripDetailsScreen(trip: trip),
          ),
        ));
      case TripCreationFailed(:final message):
        _creation.acknowledge();
        showAppNotification(
          context: context,
          title: context.l10n.commonError,
          message: message,
          isError: true,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color topColor = AppColors.charcoal;
    const Color bottomColor = AppColors.primary;
    final loadingMessages = [
      context.l10n.tripLoadingPreference,
      context.l10n.tripLoadingHiddenGems,
      context.l10n.tripLoadingItinerary,
      context.l10n.tripLoadingExperiences,
      context.l10n.tripLoadingAlmostReady,
    ];

    return BlocListener<TripCreationCubit, TripCreationState>(
      listener: _onState,
      child: PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _tellThatWorkGoesOn();
        },
        child: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  topColor,
                  topColor.withValues(alpha: 0.9),
                  bottomColor.withValues(alpha: 0.8),
                  bottomColor,
                ],
                stops: const [0.0, 0.4, 0.8, 1.0],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset(
                    'assets/animations/Travel is fun.json',
                    width: 280.w,
                    height: 280.w,
                    repeat: true,
                  ),
                  SizedBox(height: 30.h),
                  Text(
                    context.l10n.tripLoadingBrand,
                    style: TextStyle(
                      fontSize: 34.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    context.l10n.tripLoadingSubtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 40.h),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    transitionBuilder: (child, animation) =>
                        FadeTransition(opacity: animation, child: child),
                    child: Text(
                      loadingMessages[_messageIndex % loadingMessages.length],
                      key: ValueKey<int>(_messageIndex),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14.sp,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 60.w),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 6.h,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
