import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';

class ShareLinkPreviewCard extends StatelessWidget {
  final String url;
  final bool isImportant;
  final VoidCallback onToggleImportant;

  const ShareLinkPreviewCard({
    super.key,
    required this.url,
    required this.isImportant,
    required this.onToggleImportant,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final starColor = isImportant
        ? (isDark ? AppColors.taskImportantDark : AppColors.taskImportantLight)
        : (isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight);
    final starBgColor = isImportant
        ? (isDark ? AppColors.amberContainerDark : AppColors.amberContainerLight)
        : (isDark
            ? AppColors.closeButtonBackgroundDark
            : AppColors.closeButtonBackgroundLight);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.descriptionFillDark
            : AppColors.descriptionFillLight,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight,
          width: 1.w,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              url,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.font14RegularInput(context),
            ),
          ),
          SizedBox(width: 12.w),
          InkWell(
            onTap: onToggleImportant,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: starBgColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isImportant
                      ? starColor
                      : (isDark
                          ? AppColors.cardBorderDark
                          : AppColors.cardBorderLight),
                  width: 1.w,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                isImportant ? Icons.star_rounded : Icons.star_outline_rounded,
                color: starColor,
                size: 22.r,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
