import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/constants/app_colors.dart';
import 'package:rahhala_app/features/ai_recommendation/data/models/trip_plan_model.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_details_theme.dart';

class TripDetailsHeader extends StatelessWidget {
  const TripDetailsHeader({
    super.key,
    required this.plan,
    required this.isRegenerating,
    required this.onBack,
    required this.onRegenerate,
    this.showRegenerate = true,
    this.onUndo,
  });

  final TripPlan plan;
  final bool isRegenerating;
  final VoidCallback onBack;
  final VoidCallback onRegenerate;
  final bool showRegenerate;

  /// Brings back the previous version, or null when there is none.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final overlayColor = isDark ? Colors.black : const Color(0xFFF3E5D8);

    return SizedBox(
      width: double.infinity,
      height: 380.h,
      child: Stack(
        children: [
          if (plan.countryImage != null && plan.countryImage!.isNotEmpty)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35.r),
                  bottomRight: Radius.circular(35.r),
                ),
                child: CachedNetworkImage(
                  imageUrl: plan.countryImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 380.h,
                  placeholder: (context, _) {
                    return Container(
                      decoration: BoxDecoration(
                        color:
                            isDark ? Colors.grey[900] : headerBackgroundColor,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(35.r),
                          bottomRight: Radius.circular(35.r),
                        ),
                      ),
                    );
                  },
                  errorWidget: (context, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(
                        color:
                            isDark ? Colors.grey[900] : headerBackgroundColor,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(35.r),
                          bottomRight: Radius.circular(35.r),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : theme.scaffoldBackgroundColor.withValues(alpha: 0.15),
                    isDark
                        ? Colors.black.withValues(alpha: 0.5)
                        : theme.scaffoldBackgroundColor.withValues(alpha: 0.5),
                    theme.scaffoldBackgroundColor,
                  ],
                  stops: const [0.0, 0.45, 0.7, 0.85, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    isDark
                        ? Colors.black.withValues(alpha: 0.15)
                        : theme.scaffoldBackgroundColor.withValues(alpha: 0.3),
                    isDark
                        ? Colors.black.withValues(alpha: 0.3)
                        : overlayColor.withValues(alpha: 0.8),
                  ],
                  stops: const [0.0, 0.5, 0.8, 1.0],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: -20.h,
            end: -30.w,
            child: Image.asset(
              'assets/images/cover.png',
              // Mirrored in RTL, so it stays opposite the text.
              matchTextDirection: true,
              width: 400.w,
              fit: BoxFit.contain,
              color: isDark ? Colors.white.withValues(alpha: 0.8) : null,
              colorBlendMode: isDark ? BlendMode.modulate : null,
              errorBuilder: (context, error, stackTrace) => const SizedBox(),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12.h,
            left: 16.w,
            right: 16.w,
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  tooltip: context.l10n.commonBack,
                  style: IconButton.styleFrom(backgroundColor: Colors.black38),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
                const Spacer(),
                if (onUndo != null)
                  IconButton(
                    onPressed: onUndo,
                    tooltip: context.l10n.tripDetailsRestorePrevious,
                    style:
                        IconButton.styleFrom(backgroundColor: Colors.black38),
                    icon: Icon(
                      Icons.undo_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                if (showRegenerate) _buildRegenerateControl(context),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              left: 20.w,
              right: 20.w,
              top: MediaQuery.of(context).padding.top + 20.h,
              bottom: 30.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                _Title(),
                SizedBox(height: 30.h),
                _ModernPill(
                  icon: Icons.location_on_outlined,
                  text: plan.destination,
                  isDark: isDark,
                ),
                SizedBox(height: 12.h),
                _ModernPill(
                  text: context.l10n
                      .tripDetailsTotalCost(plan.totalEstimatedCost.toString()),
                  isCost: true,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegenerateControl(BuildContext context) {
    return IconButton(
      onPressed: isRegenerating ? null : onRegenerate,
      tooltip: context.l10n.tripDetailsRegenerate,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.primary,
        disabledBackgroundColor: AppColors.primary,
      ),
      icon: isRegenerating
          ? SizedBox(
              width: 20.sp,
              height: 20.sp,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Icon(
              Icons.refresh_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
    );
  }
}

class _Title extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240.w,
      child: Text(
        context.l10n.tripDetailsHeadline,
        style: TextStyle(
          color: const Color(0xFFF3E5D8),
          fontSize: 25.sp,
          fontWeight: FontWeight.w800,
          height: 1.4,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: 0.8),
              offset: const Offset(0, 2),
              blurRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModernPill extends StatelessWidget {
  const _ModernPill({
    this.icon,
    required this.text,
    this.isCost = false,
    required this.isDark,
  });

  final IconData? icon;
  final String text;
  final bool isCost;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.5)
            : const Color(0xFFF3E5D8).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFF8B6F5A),
          width: 1.4,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon,
                size: 18.sp,
                color: isDark ? Colors.white : const Color(0xFF5C4634)),
            SizedBox(width: 8.w),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF5C4634),
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
