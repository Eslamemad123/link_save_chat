import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/utils/colors.dart';

class SelectionAppBarAction extends StatelessWidget {
  final String icon;
  final Color color;
  final bool isActive;
  final VoidCallback onPressed;

  const SelectionAppBarAction({
    super.key,
    required this.icon,
    required this.color,
    this.isActive = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? color.withValues(alpha: 0.16) : AppColors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: EdgeInsets.all(7.r),
          child: SvgPicture.asset(
            icon,
            width: 20.w,
            height: 20.h,
            fit: BoxFit.scaleDown,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
