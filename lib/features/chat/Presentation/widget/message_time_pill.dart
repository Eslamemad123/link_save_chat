import 'package:easy_localization/easy_localization.dart';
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
    final timeString =
        DateFormat.jm(context.locale.languageCode).format(dateTime);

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
