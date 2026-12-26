import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/keyboard.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_budget_range_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_info_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_interests_screen.dart';

/// The questions of a trip to any country, in three steps.
class AIRecommendationFlowScreen extends StatefulWidget {
  const AIRecommendationFlowScreen({super.key});

  @override
  State<AIRecommendationFlowScreen> createState() =>
      _AIRecommendationFlowScreenState();
}

class _AIRecommendationFlowScreenState
    extends State<AIRecommendationFlowScreen> {
  static const int _steps = 3;

  final PageController _pages = PageController();
  int _step = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    closeKeyboard();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(step);
    } else {
      unawaited(_pages.animateToPage(
        step,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ));
    }
    setState(() => _step = step);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) {
        final cubit = sl<AiTripCubit>();
        unawaited(cubit.init());
        return cubit;
      },
      child: PopScope(
        // Back leads to the question before.
        canPop: _step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _goTo(_step - 1);
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.tripStepOf(_step + 1, _steps)),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(6),
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TweenAnimationBuilder(
                    tween: Tween(end: (_step + 1) / _steps),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    builder: (_, value, __) => LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: PageView(
            controller: _pages,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              TripInfoScreen(onNext: () => _goTo(1)),
              TripBudgetRangeScreen(onNext: () => _goTo(2)),
              const TripInterestsScreen(),
            ],
          ),
        ),
      ),
    );
  }
}
