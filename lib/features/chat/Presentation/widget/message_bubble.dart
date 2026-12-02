import 'package:flutter/material.dart';

import '../../../../core/utils/colors.dart';
import '../../Data/models/message_model.dart';
import 'message_bubble_container.dart';
import 'message_status_hint.dart';
import 'message_status_indicator.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isRetrying;
  final VoidCallback? onRetryTap;

  const MessageBubble({
    super.key,
    required this.message,
    this.isRetrying = false,
    this.onRetryTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bubbleColor = (isDark
        ? AppColors.messageBubbleDark
        : AppColors.messageBubbleLight);

    final textColor = (isDark
        ? AppColors.messageFailedTextDark
        : AppColors.messageFailedTextLight);

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: MessageBubbleContainer(
                  message: message,
                  bubbleColor: bubbleColor,
                  textColor: textColor,
                  onTap: onRetryTap,
                ),
              ),
              MessageStatusIndicator(
                sendStatus: message.sendStatus,
                isRetrying: isRetrying,
                onTap:   onRetryTap ,
              ),
            ],
          ),
          MessageStatusHint(
            sendStatus: message.sendStatus,
            isRetrying: isRetrying,
          ),
        ],
      ),
    );
  }
}
