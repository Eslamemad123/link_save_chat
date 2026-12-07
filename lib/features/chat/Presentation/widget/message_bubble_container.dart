import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/models/message_model.dart';
import 'message_completed_pill.dart';
import 'message_linkable_text.dart';
import 'message_time_pill.dart';

class MessageBubbleContainer extends StatelessWidget {
  final MessageModel message;
  final Color bubbleColor;
  final Color textColor;
  final Color pillBackgroundColor;
  final Color borderColor;
  final bool isSelectionMode;

  const MessageBubbleContainer({
    super.key,
    required this.message,
    required this.bubbleColor,
    required this.textColor,
    required this.pillBackgroundColor,
    required this.borderColor,
    this.isSelectionMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 0.78.sw),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: bubbleColor,
          border: Border.all(color: borderColor, width: 2.w),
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
            MessageLinkableText(
              text: message.text,
              isSelectionMode: isSelectionMode,
              style: TextStyle(
                color: textColor,
                fontSize: 14.sp,
                height: 1.35,
                decoration: message.isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: textColor,
              ),
            ),
            SizedBox(height: 6.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 4.h,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                MessageTimePill(
                  dateTime: message.createdAt,
                  textColor: textColor,
                  backgroundColor: pillBackgroundColor,
                ),
                if (message.isCompleted)
                  MessageCompletedPill(completedAt: message.completedAt),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
