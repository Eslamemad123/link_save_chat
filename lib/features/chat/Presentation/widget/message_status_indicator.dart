import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';

class MessageStatusIndicator extends StatelessWidget {
  final String sendStatus;
  final bool isRetrying;
  final VoidCallback? onTap;

  const MessageStatusIndicator({
    super.key,
    required this.sendStatus,
    required this.isRetrying,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isRetrying) {
      return Padding(
        padding: EdgeInsetsDirectional.only(start: 8.w),
        child: SizedBox(
          width: 16.w,
          height: 16.w,
          child: CircularProgressIndicator(
            strokeWidth: 2.w,
            color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
          ),
        ),
      );
    }

    final iconColor = (isDark
        ? AppColors.messageWarningYellowDark
        : AppColors.messageWarningYellowLight);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: 6.w),
        child: Icon(Icons.refresh_rounded, color: iconColor, size: 20.r),
      ),
    );
  }
}
