import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class SettingsSoftActionButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;
  final double? width;
  final double? height;
  final double? borderRadius;

  const SettingsSoftActionButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.iconContainerDark : AppColors.iconContainerLight;
    final fgColor = isDark ? AppColors.primaryDark : AppColors.brandBlue;
    final radius = BorderRadius.circular(borderRadius ?? 12.r);

    return Material(
      color: bgColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: width,
          height: height ?? 44.h,
          padding: label != null
              ? EdgeInsets.symmetric(horizontal: 10.w)
              : EdgeInsets.zero,
          alignment: Alignment.center,
          child: label == null
              ? Icon(icon, size: 22.r, color: fgColor)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18.r, color: fgColor),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: fgColor,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
