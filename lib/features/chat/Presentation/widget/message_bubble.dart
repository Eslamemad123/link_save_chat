import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';
import '../../Data/models/message_model.dart';
import 'message_time_pill.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 0.8.sw),
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 4.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.messageBubbleDark
                : AppColors.messageBubbleLight,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(4.r),
              topEnd: Radius.circular(16.r),
              bottomStart: Radius.circular(16.r),
              bottomEnd: Radius.circular(16.r),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 14.sp,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 6.h),
              MessageTimePill(dateTime: message.createdAt),
            ],
          ),
        ),
      ),
    );
  }
}
