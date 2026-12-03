import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';

class MessageTimePill extends StatelessWidget {
  final DateTime dateTime;
  final Color? textColor;
  final Color? backgroundColor;

  const MessageTimePill({
    super.key,
    required this.dateTime,
    this.textColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final hourInt = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final hour = hourInt.toString();
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    final timeString = '$hour:$minute $period';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.messageTimePillBackground,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        timeString,
        style: TextStyle(
          color: (textColor ?? AppColors.white).withValues(alpha: 0.85),
          fontSize: 10.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
