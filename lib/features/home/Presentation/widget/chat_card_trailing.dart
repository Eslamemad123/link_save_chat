import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/date_formatter.dart';

import '../../Data/models/chat_model.dart';
import 'chat_pin_icon.dart';
import 'chat_unread_badge.dart';

class ChatCardTrailing extends StatelessWidget {
  final ChatModel chat;

  const ChatCardTrailing({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasLeadingIcon = chat.isLocked || chat.boolIsPin;
    final timestampText = chat.hasSentMessages
        ? (chat.date != null
              ? DateFormatter.formatChatTimestamp(
                  chat.date,
                  locale: context.locale.languageCode,
                )
              : (chat.time ?? ''))
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            if (chat.isLocked) ...[
              ChatPinIcon(icon: AppIcons.lock2, size: 16.r),
              if (chat.boolIsPin || chat.uncompletedCount > 0)
                SizedBox(width: 6.w),
            ],
            if (chat.boolIsPin) ...[
              const ChatPinIcon(),
              if (chat.uncompletedCount > 0) SizedBox(width: 6.w),
            ],
            if (chat.uncompletedCount > 0)
              ChatUnreadBadge(count: chat.uncompletedCount)
            else if (!hasLeadingIcon)
              SizedBox(height: 22.h),
          ],
        ),
        Gap(8.h),
        Text(
          timestampText,
          style: TextStyle(
            fontSize: 12.sp,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSubtitleLight,
          ),
        ),
      ],
    );
  }
}
