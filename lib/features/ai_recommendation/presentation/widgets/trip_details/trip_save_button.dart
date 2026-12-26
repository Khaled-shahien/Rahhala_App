import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/constants/app_colors.dart';

class TripSaveButton extends StatelessWidget {
  const TripSaveButton({
    super.key,
    required this.isSaving,
    required this.onSave,
    this.isSaved = false,
  });

  final bool isSaving;

  /// A saved trip cannot be saved again.
  final bool isSaved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final label = isSaved
        ? context.l10n.tripDetailsInAccount
        : isSaving
            ? context.l10n.tripDetailsSaving
            : context.l10n.tripDetailsSave;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Semantics(
          button: true,
          label: label,
          child: ElevatedButton.icon(
            onPressed: isSaving || isSaved ? null : onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: isDark
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.primary.withValues(alpha: 0.6),
              minimumSize: Size(double.infinity, 50.h),
              elevation: isDark ? 0 : 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: isSaving
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(
                    isSaved
                        ? Icons.bookmark_added_outlined
                        : Icons.bookmark_add_outlined,
                    color: Colors.white,
                  ),
            label: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
