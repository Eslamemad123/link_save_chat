import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/models/message_model.dart';
import 'message_time_pill.dart';

class MessageBubbleContainer extends StatelessWidget {
  final MessageModel message;
  final Color bubbleColor;
  final Color textColor;
  final VoidCallback? onTap;

  const MessageBubbleContainer({
    super.key,
    required this.message,
    required this.bubbleColor,
    required this.textColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 0.78.sw),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(vertical: 4.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: bubbleColor,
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
                  color: textColor,
                  fontSize: 14.sp,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 6.h),
              MessageTimePill(
                dateTime: message.createdAt,
                textColor: textColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
