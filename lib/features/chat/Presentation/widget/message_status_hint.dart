import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';
import '../../Data/models/message_send_status.dart';

class MessageStatusHint extends StatelessWidget {
  final String sendStatus;
  final bool isRetrying;

  const MessageStatusHint({
    super.key,
    required this.sendStatus,
    required this.isRetrying,
  });

  @override
  Widget build(BuildContext context) {
    if (isRetrying) return const SizedBox.shrink();
    if (sendStatus != MessageSendStatus.failed &&
        sendStatus != MessageSendStatus.noInternet) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFailed = sendStatus == MessageSendStatus.failed;
    final text = isFailed ? 'Tap to retry' : 'Internet required to upload';
    final color = isFailed
        ? (isDark ? AppColors.messageFailedRedDark : AppColors.messageFailedRedLight)
        : (isDark ? AppColors.messageStatusHintDark : AppColors.messageStatusHintLight);

    return Padding(
      padding: EdgeInsets.only(top: 2.h, bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
