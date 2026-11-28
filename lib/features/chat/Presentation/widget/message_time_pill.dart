import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';

class MessageTimePill extends StatelessWidget {
  final DateTime dateTime;

  const MessageTimePill({super.key, required this.dateTime});

  @override
  Widget build(BuildContext context) {
    final hourInt = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final hour = hourInt.toString();
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'م' : 'ص';
    final timeString = '$hour:$minute $period';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppColors.messageTimePillBackground,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        timeString,
        style: TextStyle(
          color: AppColors.white.withValues(alpha: 0.85),
          fontSize: 10.sp,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
