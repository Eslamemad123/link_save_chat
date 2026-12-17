import 'package:flutter/material.dart';

import '../../../../core/utils/colors.dart';
import '../../Data/models/message_model.dart';
import 'message_bubble_container.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isSelected;
  final bool isSelectionMode;

  const MessageBubble({
    super.key,
    required this.message,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = _resolveColors(isDark);
    final borderColor = isSelected
        ? (isDark ? AppColors.primaryDark : AppColors.primaryLight)
        : AppColors.transparent;

    return MessageBubbleContainer(
      message: message,
      bubbleColor: colors.$1,
      textColor: colors.$2,
      pillBackgroundColor: colors.$3,
      borderColor: borderColor,
      isSelectionMode: isSelectionMode,
    );
  }

  (Color, Color, Color) _resolveColors(bool isDark) {
    if (message.isCompleted) {
      final textColor =
          isDark ? AppColors.taskCompletedDark : AppColors.taskCompletedLight;
      return (
        isDark ? AppColors.greenContainerDark : AppColors.greenContainerLight,
        textColor,
        textColor.withValues(alpha: 0.12),
      );
    }
    if (message.isImportant) {
      final textColor =
          isDark ? AppColors.taskImportantDark : AppColors.textTitleLight;
      return (
        isDark ? AppColors.amberContainerDark : AppColors.amberContainerLight,
        textColor,
        textColor.withValues(alpha: 0.12),
      );
    }
    return (
      isDark ? AppColors.messageBubbleDark : AppColors.messageBubbleLight,
      AppColors.white,
      AppColors.messageTimePillBackground,
    );
  }
}
