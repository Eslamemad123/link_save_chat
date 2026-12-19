import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:link_savw_chat/components/inputs/password_visibility_toggle.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';

BoxDecoration buildMainInputBoxDecoration(
  BuildContext context, {
  required BorderRadius borderRadius,
  Color? colorFill,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: colorFill ?? (isDark ? AppColors.inputFillDark : AppColors.inputFillLight),
    borderRadius: borderRadius,
    boxShadow: isDark
        ? null
        : [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 12.r,
              offset: Offset(0, 4.h),
            ),
          ],
  );
}

InputDecoration buildMainInputDecoration(
  BuildContext context, {
  required BorderRadius borderRadius,
  String? hint,
  String? label,
  String? prefixIcon,
  Widget? prefixWidget,
  String? sufixIcon,
  Widget? sufixWidget,
  required bool isPassword,
  required bool isObscure,
  required VoidCallback onToggleObscure,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final primary = Theme.of(context).colorScheme.primary;
  final defaultBorder = isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;

  final prefix = prefixWidget ??
      (prefixIcon != null
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: SvgPicture.asset(
                prefixIcon,
                width: 20.w,
                height: 20.h,
                fit: BoxFit.scaleDown,
                colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
              ),
            )
          : null);

  final suffix = isPassword
      ? PasswordVisibilityToggle(isObscure: isObscure, onPressed: onToggleObscure)
      : sufixWidget ??
          (sufixIcon != null
              ? Padding(
                  padding: EdgeInsets.all(12.r),
                  child: SvgPicture.asset(sufixIcon, width: 20.w, height: 20.h),
                )
              : null);

  return InputDecoration(
    hintText: hint,
    hintStyle: AppFontStyles.font14RegularHint(context),
    labelText: label,
    labelStyle: AppFontStyles.font14RegularHint(context),
    prefixIcon: prefix,
    suffixIcon: suffix,
    filled: true,
    fillColor: AppColors.transparent,
    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
    enabledBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: defaultBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
  );
}
