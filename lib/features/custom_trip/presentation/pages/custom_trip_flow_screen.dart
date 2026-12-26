import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/choice_sheet.dart';
import 'package:rahhala_app/core/widgets/days_field.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_splash_screen.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/question_page.dart';
import 'package:rahhala_app/features/custom_trip/presentation/constants/egypt_governorates.dart';
import 'package:rahhala_app/features/custom_trip/presentation/cubit/custom_trip_cubit.dart';

/// The questions of a trip inside Egypt: where to and for how long.
class CustomTripFlowScreen extends StatelessWidget {
  const CustomTripFlowScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => CustomTripCubit(),
        child: const _CustomTripQuestions(),
      );
}

class _CustomTripQuestions extends StatelessWidget {
  const _CustomTripQuestions();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<CustomTripCubit>();
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    Future<void> chooseRegion(String? selected) async {
      final region = await showChoiceSheet<String>(
        context,
        title: l10n.customTripSelectGovernorate,
        selected: selected,
        choices: [
          for (final name in egyptGovernorates.keys)
            Choice(name, governorateName(name, isArabic: isArabic)),
        ],
      );
      if (region != null) cubit.updateRegion(region);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tripTypeCustom)),
      body: BlocBuilder<CustomTripCubit, CustomTripState>(
        builder: (context, state) {
          final region = state.selectedRegion;
          final request = cubit.toRequest();
          return QuestionPage(
            actionLabel: l10n.tripPlanIt,
            onAction: request == null
                ? null
                : () => startTripCreation(context, request),
            children: [
              QuestionTitle(l10n.customTripWhereToGo),
              ChoiceField(
                icon: Icons.place_outlined,
                hint: l10n.customTripSelectGovernorate,
                value: region == null
                    ? null
                    : governorateName(region, isArabic: isArabic),
                onTap: () => chooseRegion(region),
              ),
              QuestionTitle(l10n.customTripHowManyDays),
              DaysField(
                days: state.numberOfDays,
                minDays: CustomTripCubit.minDays,
                maxDays: CustomTripCubit.maxDays,
                onChanged: cubit.updateDays,
              ),
            ],
          );
        },
      ),
    );
  }
}
