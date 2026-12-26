import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_state.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_splash_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/question_page.dart';
import 'package:rahhala_app/l10n/generated/app_localizations.dart';

/// What the traveler likes. More than one answer is fine.
class TripInterestsScreen extends StatelessWidget {
  const TripInterestsScreen({super.key});

  /// The name and icon of an interest that the app knows. A new one of the
  /// server is shown as it comes.
  static (String, IconData) _look(AppLocalizations l10n, String label) =>
      switch (label) {
        'Nature' => (l10n.tripInterestNature, Icons.park_outlined),
        'Adventure' => (l10n.tripInterestAdventure, Icons.hiking_rounded),
        'Relaxation' => (l10n.tripInterestRelaxation, Icons.spa_outlined),
        'Historical sites' => (
            l10n.tripInterestHistorical,
            Icons.account_balance_outlined
          ),
        'Morning activity' => (
            l10n.tripInterestMorning,
            Icons.wb_twilight_rounded
          ),
        'Night activity' => (
            l10n.tripInterestNight,
            Icons.nights_stay_outlined
          ),
        'Shopping' => (l10n.tripInterestShopping, Icons.shopping_bag_outlined),
        'Hidden gems' => (l10n.tripInterestHiddenGems, Icons.diamond_outlined),
        _ => (label, Icons.star_outline_rounded),
      };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AiTripCubit>();
    final l10n = context.l10n;
    return BlocBuilder<AiTripCubit, AiTripState>(
      builder: (context, state) {
        final interests = cubit.availableInterests;
        return QuestionPage(
          actionLabel: l10n.tripPlanIt,
          onAction: state.selectedInterests.isEmpty
              ? null
              : () {
                  final request = cubit.toRequest();
                  if (request != null) startTripCreation(context, request);
                },
          children: [
            QuestionTitle(l10n.tripInterestsTitle),
            Text(
              l10n.tripInterestsHint,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            if (interests.isEmpty)
              const Center(child: CircularProgressIndicator()),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                for (final interest in interests)
                  _InterestChip(
                    look: _look(l10n, interest),
                    isSelected: state.selectedInterests.contains(interest),
                    onChanged: () => cubit.toggleInterest(interest),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _InterestChip extends StatelessWidget {
  const _InterestChip({
    required this.look,
    required this.isSelected,
    required this.onChanged,
  });

  final (String, IconData) look;
  final bool isSelected;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (name, icon) = look;
    return FilterChip(
      avatar: Icon(
        isSelected ? Icons.check_rounded : icon,
        color: isSelected ? colors.onPrimaryContainer : colors.primary,
      ),
      showCheckmark: false,
      label: Text(name),
      selected: isSelected,
      onSelected: (_) => onChanged(),
    );
  }
}
