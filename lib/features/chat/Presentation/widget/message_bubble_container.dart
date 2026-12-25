import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/utils/colors.dart';
import '../../Data/models/message_model.dart';
import 'message_linkable_text.dart';
import 'message_status_badge_pill.dart';
import 'message_time_pill.dart';

class MessageBubbleContainer extends StatelessWidget {
  final MessageModel message;
  final Color bubbleColor;
  final Color textColor;
  final Color pillBackgroundColor;
  final Color borderColor;
  final bool isSelectionMode;
  final bool isOverdue;

  const MessageBubbleContainer({
    super.key,
    required this.message,
    required this.bubbleColor,
    required this.textColor,
    required this.pillBackgroundColor,
    required this.borderColor,
    this.isSelectionMode = false,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completedColor =
        isDark ? AppColors.taskCompletedDark : AppColors.taskCompletedLight;
    final overdueColor =
        isDark ? AppColors.taskOverdueDark : AppColors.taskOverdueLight;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.hasBoundedWidth
            ? (constraints.maxWidth * 0.78).clamp(160.0, 560.0)
            : 560.0;
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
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
                    MessageTimePill(dateTime: message.createdAt, textColor: textColor, backgroundColor: pillBackgroundColor),
                    if (message.isCompleted)
                      MessageStatusBadgePill(label: LocaleKeys.completed.tr(), icon: Icons.check_circle_rounded, color: completedColor)
                    else if (isOverdue)
                      MessageStatusBadgePill(label: LocaleKeys.overdue.tr(), icon: Icons.schedule_rounded, color: overdueColor),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
