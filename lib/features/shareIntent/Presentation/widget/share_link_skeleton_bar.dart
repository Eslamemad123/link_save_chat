import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class ShareLinkSkeletonBar extends StatelessWidget {
  final double? width;

  const ShareLinkSkeletonBar({
    super.key,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 12.h,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBorderDark : AppColors.dragHandleLight,
        borderRadius: BorderRadius.circular(6.r),
      ),
    );
  }
}
