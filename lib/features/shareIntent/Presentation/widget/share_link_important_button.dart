import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class ShareLinkImportantButton extends StatelessWidget {
  final bool isImportant;
  final VoidCallback onTap;

  const ShareLinkImportantButton({
    super.key,
    required this.isImportant,
    required this.onTap,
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
    final borderColor = isImportant
        ? starColor
        : (isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight);

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 38.r,
          height: 38.r,
          decoration: BoxDecoration(
            color: starBgColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: borderColor, width: 1.w),
          ),
          alignment: Alignment.center,
          child: Icon(
            isImportant ? Icons.star_rounded : Icons.star_outline_rounded,
            color: starColor,
            size: 22.r,
          ),
        ),
      ),
    );
  }
}
