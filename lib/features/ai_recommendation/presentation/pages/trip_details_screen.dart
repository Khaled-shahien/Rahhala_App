import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/widgets/background_decorator.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_day_section.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_details_header.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_details_theme.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_info_sections.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_save_button.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

/// A plan day by day, new or saved.
class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<TripPlanCubit>(param1: trip);
        unawaited(cubit.load());
        return cubit;
      },
      child: const TripDetailsView(),
    );
  }
}

class TripDetailsView extends StatelessWidget {
  const TripDetailsView({super.key});

  void _onNotice(BuildContext context, TripPlanState state) {
    final l10n = context.l10n;
    final notice = state.notice!;
    if (notice.kind == TripNoticeKind.failed) {
      unawaited(HapticFeedback.mediumImpact());
      showAppNotification(
        context: context,
        title: l10n.commonError,
        message: notice.message ?? l10n.commonUnknownError,
        isError: true,
      );
      return;
    }
    final regenerated = notice.kind == TripNoticeKind.regenerated;
    // The notice stays when this page is closed.
    final cubit = context.read<TripPlanCubit>();
    showAppNotification(
      context: context,
      title: l10n.commonSuccess,
      message:
          regenerated ? l10n.tripDetailsRegenerated : l10n.tripDetailsSaved,
      actionLabel: regenerated ? l10n.commonUndo : null,
      onAction: regenerated ? () => unawaited(cubit.undoRegenerate()) : null,
    );
  }

  Future<void> _confirmRegenerate(BuildContext context) async {
    final cubit = context.read<TripPlanCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.tripDetailsRegenerateTitle),
        content: Text(dialogContext.l10n.tripDetailsRegenerateBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.tripDetailsRegenerate),
          ),
        ],
      ),
    );
    if (confirmed == true && !cubit.isClosed) await cubit.regenerate();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<TripPlanCubit, TripPlanState>(
      listenWhen: (before, now) =>
          now.notice != null && now.notice != before.notice,
      listener: _onNotice,
      builder: (context, state) {
        final trip = state.trip;
        final plan = trip.plan;
        final canChange = trip.hasDays && trip.request != null;

        return Scaffold(
          backgroundColor:
              isDark ? const Color(0xFF121212) : theme.scaffoldBackgroundColor,
          extendBodyBehindAppBar: true,
          bottomNavigationBar: !trip.hasDays ||
                  (!trip.canBeSavedToAccount && !trip.isInAccount)
              ? null
              : TripSaveButton(
                  isSaving: state.isSaving,
                  isSaved: trip.isInAccount,
                  onSave: () => unawaited(context.read<TripPlanCubit>().save()),
                ),
          body: SafeArea(
            top: false,
            child: BackgroundDecorator(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TripDetailsHeader(
                    plan: plan,
                    isRegenerating: state.isRegenerating,
                    onBack: () => Navigator.pop(context),
                    onRegenerate: () => unawaited(_confirmRegenerate(context)),
                    showRegenerate: canChange,
                    onUndo: state.canUndo && !state.isRegenerating
                        ? () => unawaited(
                              context.read<TripPlanCubit>().undoRegenerate(),
                            )
                        : null,
                  ),
                  Expanded(child: _buildBody(context, state)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, TripPlanState state) {
    final plan = state.trip.plan;
    final error = state.loadError;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    unawaited(context.read<TripPlanCubit>().load()),
                child: Text(context.l10n.commonTryAgain),
              ),
            ],
          ),
        ),
      );
    }
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          SizedBox(height: 16.h),
          // Another version of the plan starts with fresh maps and routes.
          for (final (index, day) in plan.days.indexed)
            TripDaySection(key: ValueKey((index, day)), day: day),
          SizedBox(height: 16.h),
          TripInfoSections(
            budgetTips: plan.budgetTips,
            travelTips: plan.travelTips,
            emergencyContact: '',
          ),
          _buildEmergencyContactSection(
            context,
            contacts: plan.emergencyContacts,
          ),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildEmergencyContactSection(
    BuildContext context, {
    required List<EmergencyContact> contacts,
  }) {
    if (contacts.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.red.withValues(alpha: 0.1)
                        : lightBorderColor.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(Icons.emergency_outlined,
                      color: Colors.red.shade400, size: 24.sp),
                ),
                SizedBox(width: 16.w),
                Text(
                  context.l10n.tripDetailsEmergencyContacts,
                  style: TextStyle(
                    color:
                        theme.textTheme.titleMedium?.color ?? primaryTextColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: contacts.map((contact) {
                final EmergencyContact(:label, :number) = contact;
                return Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : lightBorderColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.2),
                        width: 1),
                  ),
                  child: IntrinsicWidth(
                    child: Row(
                      children: [
                        Icon(Icons.phone_outlined,
                            size: 14.sp, color: Colors.red.shade400),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: Text(
                            '$label${number.isNotEmpty ? ': $number' : ''}',
                            style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color ??
                                  primaryTextColor,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
