import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/widgets/country_picker_sheet.dart';
import 'package:rahhala_app/core/widgets/days_field.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_state.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/question_page.dart';

/// Where to, for how long and in which season.
class TripInfoScreen extends StatelessWidget {
  const TripInfoScreen({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AiTripCubit>();
    final l10n = context.l10n;
    // The planner knows the seasons by their English names.
    final seasons = [
      ('Winter', l10n.seasonWinter, l10n.seasonWinterMonths, Icons.ac_unit),
      (
        'Spring',
        l10n.seasonSpring,
        l10n.seasonSpringMonths,
        Icons.local_florist_outlined
      ),
      (
        'Summer',
        l10n.seasonSummer,
        l10n.seasonSummerMonths,
        Icons.wb_sunny_outlined
      ),
      (
        'Autumn',
        l10n.seasonAutumn,
        l10n.seasonAutumnMonths,
        Icons.eco_outlined
      ),
    ];

    return BlocBuilder<AiTripCubit, AiTripState>(
      builder: (context, state) {
        final country = state.destination;
        return QuestionPage(
          actionLabel: l10n.commonNext,
          onAction:
              country == null || state.selectedMonth == null ? null : onNext,
          children: [
            QuestionTitle(l10n.tripInfoWhereToGo),
            ChoiceField(
              icon: Icons.public_rounded,
              hint: l10n.tripInfoSelectCountry,
              value: country == null ? null : countryName(context, country),
              onTap: () => showCountrySheet(
                context,
                onSelected: (country) => cubit.updateDestination(country.name),
              ),
            ),
            QuestionTitle(l10n.customTripHowManyDays),
            DaysField(
              days: state.totalDays,
              minDays: state.tripOptions.minDays,
              maxDays: state.tripOptions.maxDays,
              onChanged: cubit.updateDays,
            ),
            QuestionTitle(l10n.tripInfoWhenToGo),
            for (final (value, name, months, icon) in seasons)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnswerTile(
                  icon: icon,
                  label: name,
                  detail: months,
                  isSelected: state.selectedMonth == value,
                  onTap: () => cubit.selectMonth(value),
                ),
              ),
          ],
        );
      },
    );
  }
}
