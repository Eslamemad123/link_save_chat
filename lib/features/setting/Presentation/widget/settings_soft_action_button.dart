import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SettingsSoftActionButton extends StatelessWidget {
  final IconData? icon;
  final String? svgIcon;
  final String? label;
  final VoidCallback onTap;
  final double? width;
  final double? height;
  final double? borderRadius;

  const SettingsSoftActionButton({
    super.key,
    this.icon,
    this.svgIcon,
    required this.onTap,
    this.label,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fgColor = colorScheme.onPrimaryContainer;
    final radius = BorderRadius.circular(borderRadius ?? 12.r);
    final iconSize = label == null ? 22.r : 18.r;
    final iconWidget = svgIcon != null
        ? SvgPicture.asset(
            svgIcon!,
            width: iconSize,
            height: iconSize,
            colorFilter: ColorFilter.mode(fgColor, BlendMode.srcIn),
          )
        : Icon(icon, size: iconSize, color: fgColor);

    return Material(
      color: colorScheme.primaryContainer,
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
              ? iconWidget
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    iconWidget,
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
