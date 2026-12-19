import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class AppFontStyles {
  static Color _adaptive(BuildContext context, Color dark, Color light) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  static TextStyle font28BoldTitle(BuildContext context) => TextStyle(
        fontSize: 28.sp,
        fontWeight: FontWeight.bold,
        color: _adaptive(context, AppColors.textPrimaryDark, AppColors.textTitleLight),
        letterSpacing: 0.5,
      );

  static TextStyle font24BoldTitle(BuildContext context) => TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
        color: _adaptive(context, AppColors.textPrimaryDark, AppColors.textTitleLight),
      );

  static TextStyle font22BoldTitle(BuildContext context) => TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.bold,
        color: _adaptive(context, AppColors.textPrimaryDark, AppColors.textTitleLight),
        height: 1.3,
      );

  static TextStyle font16BoldButton(BuildContext context) => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      );

  static TextStyle font16RegularSubtitle(BuildContext context) => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.normal,
        color: _adaptive(context, AppColors.textSecondaryDark, AppColors.textSubtitleLight),
        height: 1.5,
      );

  static TextStyle font15MediumText(BuildContext context) => TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
        color: _adaptive(context, AppColors.textPrimaryDark, AppColors.textTitleLight),
      );

  static TextStyle font14RegularSubtitle(BuildContext context) => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: _adaptive(context, AppColors.textSecondaryDark, AppColors.textSubtitleLight),
      );

  static TextStyle font14MediumSkip(BuildContext context) => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: _adaptive(context, AppColors.textSecondaryDark, AppColors.textSubtitleLight),
      );

  static TextStyle font14BoldPrimary(BuildContext context) => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      );

  static TextStyle font14RegularInput(BuildContext context) => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: _adaptive(context, AppColors.textPrimaryDark, AppColors.textPrimaryLight),
      );

  static TextStyle font14RegularHint(BuildContext context) => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: _adaptive(context, AppColors.textSecondaryDark, AppColors.textSubtitleLight),
      );

  static TextStyle font13MediumSubtitle(BuildContext context) => TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w500,
        color: _adaptive(context, AppColors.textSecondaryDark, AppColors.textSubtitleLight),
        letterSpacing: 2.0,
      );

  static TextStyle font18BoldTitle(BuildContext context) => TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: _adaptive(context, AppColors.textPrimaryDark, AppColors.textTitleLight),
      );

  static TextStyle font13MediumChip(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: color ?? Theme.of(context).colorScheme.onPrimaryContainer,
      );
}
