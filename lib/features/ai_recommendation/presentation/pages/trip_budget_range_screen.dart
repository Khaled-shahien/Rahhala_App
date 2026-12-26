import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_state.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/question_page.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// How much the trip may cost.
class TripBudgetRangeScreen extends StatelessWidget {
  const TripBudgetRangeScreen({super.key, required this.onNext});

  final VoidCallback onNext;

  /// The name of a range that the app knows. A new one of the server is shown
  /// as it comes.
  static String _name(AppLocalizations l10n, String label) => switch (label) {
        'Less 5000' => l10n.tripBudgetLess5000,
        'From 5000 to 10000' => l10n.tripBudgetFrom5kTo10k,
        'From 10000 to 15000' => l10n.tripBudgetFrom10kTo15k,
        'From 15000 to 20000' => l10n.tripBudgetFrom15kTo20k,
        'More than 20000' => l10n.tripBudgetMoreThan20k,
        _ => label,
      };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AiTripCubit>();
    final l10n = context.l10n;
    return BlocBuilder<AiTripCubit, AiTripState>(
      builder: (context, state) {
        final ranges = cubit.budgetRanges;
        return QuestionPage(
          actionLabel: l10n.commonNext,
          onAction: ranges.contains(state.selectedRange) ? onNext : null,
          children: [
            QuestionTitle(l10n.tripBudgetTitle),
            if (ranges.isEmpty)
              const Center(child: CircularProgressIndicator()),
            for (final range in ranges)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnswerTile(
                  label: _name(l10n, range),
                  isSelected: state.selectedRange == range,
                  onTap: () => cubit.selectRange(range),
                ),
              ),
          ],
        );
      },
    );
  }
}
