import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rahhala_app/core/constants/app_assets.dart';
import 'package:rahhala_app/core/constants/app_colors.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/pages/trip_details_screen.dart';
import 'package:rahhala_app/features/auth/presentation/pages/home_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/login_page.dart';
import 'package:shimmer/shimmer.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_state.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

class TripHistoryScreen extends StatelessWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TripHistoryCubit>()..loadTrips(),
      child: const _TripHistoryView(),
    );
  }
}

class _TripHistoryView extends StatelessWidget {
  const _TripHistoryView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8F4F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: BlocBuilder<TripHistoryCubit, TripHistoryState>(
                builder: (context, state) {
                  if (state.trips.isNotEmpty) {
                    return _buildList(context, state);
                  }
                  if (state.isLoading) return _buildShimmer(isDark);
                  if (state.error != null) {
                    return _buildError(context, state, isDark);
                  }
                  return _buildEmpty(context, isDark);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsetsDirectional.only(
        top: 16.h,
        bottom: 16.h,
        start: 20.w,
        end: 20.w,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 22.sp,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.tripHistoryTitle,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              BlocBuilder<TripHistoryCubit, TripHistoryState>(
                builder: (context, state) {
                  return Text(
                    context.l10n.tripHistorySavedPlans(state.trips.length),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, Trip trip) async {
    final cubit = context.read<TripHistoryCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => TripDetailsScreen(trip: trip)),
    );
    // The trip can have been saved or changed.
    if (!cubit.isClosed) await cubit.reloadStored();
  }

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

  Widget _buildList(BuildContext context, TripHistoryState state) {
    final trips = state.trips;
    final cubit = context.read<TripHistoryCubit>();
    return RefreshIndicator(
      onRefresh: cubit.loadTrips,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (state.error != null) _buildOfflineNote(context, state),
          for (final trip in trips)
            _TripHistoryCard(
              key: ValueKey(trip.id),
              trip: trip,
              onTap: () => unawaited(_open(context, trip)),
              onDelete: trip.isInAccount
                  ? null
                  : () => unawaited(_delete(context, trip)),
            ),
        ],
      ),
    );
  }

  /// The trips on the phone stay useful when the account cannot be read.
  Widget _buildOfflineNote(BuildContext context, TripHistoryState state) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(context.l10n.tripHistoryOffline)),
          TextButton(
            onPressed: () =>
                unawaited(context.read<TripHistoryCubit>().loadTrips()),
            child: Text(context.l10n.commonTryAgain),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppAssets.noplans,
              width: 180.w,
              errorBuilder: (_, __, ___) => Icon(
                Icons.map_outlined,
                size: 80.sp,
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              context.l10n.tripHistoryNoPlans,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF3E3431),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              context.l10n.tripHistoryNoPlansDesc,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                height: 1.6,
              ),
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) =>
                        const HomePage(isGuest: false, initialIndex: 3),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightBrown,
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              label: Text(
                context.l10n.tripHistoryGenerateFirst,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    TripHistoryState state,
    bool isDark,
  ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sentiment_dissatisfied_outlined,
                size: 60.sp,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
            SizedBox(height: 16.h),
            Text(
              state.requiresLogin
                  ? context.l10n.tripHistoryLoginPrompt
                  : state.error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15.sp,
                  color: isDark ? Colors.white70 : Colors.grey.shade600),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () {
                if (!state.requiresLogin) {
                  unawaited(context.read<TripHistoryCubit>().loadTrips());
                  return;
                }
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightBrown,
                elevation: 8,
                shadowColor: isDark ? Colors.black : Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
              ),
              child: Text(
                state.requiresLogin
                    ? context.l10n.tripHistoryLoginNow
                    : context.l10n.commonTryAgain,
                style: TextStyle(color: Colors.white, fontSize: 15.sp),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer(bool isDark) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      itemCount: 4,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        highlightColor: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
        child: Container(
          margin: EdgeInsets.only(bottom: 14.h),
          height: 100.h,
          decoration: BoxDecoration(
            color: isDark ? Colors.grey.shade900 : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      ),
    );
  }
}

class _TripHistoryCard extends StatelessWidget {
  const _TripHistoryCard({
    super.key,
    required this.trip,
    required this.onTap,
    this.onDelete,
  });

  final Trip trip;
  final VoidCallback onTap;

  /// Set for a trip that is only on this phone.
  final VoidCallback? onDelete;

  String _timeAgo(BuildContext context, DateTime date) {
    final days = DateTime.now().difference(date).inDays;
    if (days >= 30) return context.l10n.tripHistoryMonthsAgo(days ~/ 30);
    if (days >= 7) return context.l10n.tripHistoryWeeksAgo(days ~/ 7);
    if (days > 0) return context.l10n.tripHistoryDaysAgo(days);
    return context.l10n.tripHistoryToday;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 14.h),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black45
                  : Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(16.r),
                bottomStart: Radius.circular(16.r),
              ),
              child: trip.plan.countryImage != null
                  ? CachedNetworkImage(
                      imageUrl: trip.plan.countryImage!,
                      width: 100.w,
                      height: 100.h,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        width: 100.w,
                        height: 100.h,
                        color: isDark
                            ? Colors.grey.shade900
                            : Colors.grey.shade200,
                      ),
                      errorWidget: (_, __, ___) => _placeholderImage(isDark),
                    )
                  : _placeholderImage(isDark),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.plan.destination,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.primaryDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 13.sp,
                            color: isDark ? Colors.grey.shade400 : Colors.grey),
                        SizedBox(width: 4.w),
                        Text(
                          trip.country,
                          style: TextStyle(
                              fontSize: 12.sp,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        _infoChip(
                          Icons.calendar_today_outlined,
                          context.l10n.tripHistoryDaysCount(trip.numberOfDays),
                          isDark
                              ? const Color(0xFF422D00)
                              : const Color(0xFFFFF3E0),
                          isDark
                              ? const Color(0xFFFFB74D)
                              : const Color(0xFFE65100),
                        ),
                        SizedBox(width: 8.w),
                        _infoChip(
                          Icons.attach_money_rounded,
                          trip.plan.totalEstimatedCost,
                          isDark
                              ? const Color(0xFF003300)
                              : const Color(0xFFE8F5E9),
                          isDark
                              ? const Color(0xFF81C784)
                              : const Color(0xFF2E7D32),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      trip.isInAccount
                          ? context.l10n.tripHistoryCreated(
                              _timeAgo(context, trip.createdAt))
                          : context.l10n.tripHistoryOnThisPhone,
                      style: TextStyle(
                          fontSize: 11.sp,
                          color: isDark
                              ? Colors.grey.shade600
                              : Colors.grey.shade400),
                    ),
                  ],
                ),
              ),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                tooltip: context.l10n.commonDelete,
                icon: const Icon(Icons.delete_outline),
              )
            else
              Padding(
                padding: EdgeInsetsDirectional.only(end: 12.w),
                child: Icon(Icons.chevron_right_rounded,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                    size: 20.sp),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage(bool isDark) {
    return Container(
      width: 100.w,
      height: 100.h,
      color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF2E7D5),
      child: Icon(Icons.landscape_outlined,
          color: isDark ? Colors.grey.shade700 : const Color(0xFF6A4D3B),
          size: 32.sp),
    );
  }

  Widget _infoChip(
      IconData icon, String label, Color bgColor, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.sp, color: textColor),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
